open Ocaml2vec
open Arithmetic_support
let () =
  require (Array.length Sys.argv=2) "expected case ID";
  let case=Sys.argv.(1) in
  let phrases=Cmm_extract.from_file ~source_file:"example.ml" ~output_prefix:"dumps/compiled/extracted/example" in
  require (Format.asprintf "%a" Cmm_extract.print_phrases phrases=read_file "dumps/cmm/raw/example.txt") "stock Cmm mismatch";
  let functions=List.filter_map (function Cmm.Cfunction f when f.fun_args<>[] -> Some f | _ -> None) phrases in
  let irs=List.map Cmm_to_ssa.lower functions in
  Ssa_program.check_closed irs;
  let source_name=if case="main" then "factorial" else "compute" in
  let entry=List.find (fun f->String.starts_with ~prefix:("camlExample__"^source_name^"_") f.Ssa.symbol) irs in
  let switches=ref 0 in
  List.iter2 (fun f ir ->
    let nodes=Hashtbl.create 32 and switch_nodes=Hashtbl.create 4 in
    let rec visit path = function
      | Cmm.Cop(op,args,dbg) -> Hashtbl.add nodes path (op,dbg);
          List.iteri(fun i e->visit(path@[i]) e) args
      | Clet(_,a,b) | Csequence(a,b) -> visit(path@[0]) a;visit(path@[1]) b
      | Cifthenelse(a,_,b,_,c,_) -> visit(path@[0]) a;visit(path@[1]) b;visit(path@[2]) c
      | Cswitch(sel,index,cases,dbg) -> incr switches;Hashtbl.add switch_nodes path (index,cases,dbg);
          visit(path@[0]) sel; Array.iteri(fun i (e,_)->visit(path@[i+1]) e) cases
      | Ccatch(Nonrecursive,[(_,[],handler,_)],body)->visit(path@[0]) body;visit(path@[1]) handler
      | Cvar _ | Cconst_int _ | Cconst_natint _ | Cconst_symbol _ | Cexit(_,[]) -> ()
      | _ -> failwith "unexpected matching Cmm" in
    visit [] f.Cmm.fun_body;
    let instructions=List.concat_map(fun(b:Ssa.block)->b.instructions)(Ssa.all_blocks ir) in
    require(List.length instructions=Hashtbl.length nodes) "missing/duplicated computation";
    List.iter(fun(i:Ssa.instruction)->require(Hashtbl.find nodes i.cmm_path=(i.opcode,i.debug)) "opcode/debug/path mismatch";Hashtbl.remove nodes i.cmm_path) instructions;
    List.iter(fun(b:Ssa.block)->match b.terminator with
      | Switch {targets;debug;cmm_path;_}->
          let index,cases,dbg=Hashtbl.find switch_nodes cmm_path in
          require(debug=dbg && Array.length targets=Array.length index) "switch trace mismatch";
          Array.iteri(fun n target->
            let block=List.find(fun(b:Ssa.block)->b.label=target)(Ssa.all_blocks ir) in
            require(block.debug=snd cases.(index.(n))) "case debug mismatch";
            Array.iteri(fun m other->require ((target=other)=(index.(n)=index.(m))) "switch sharing mismatch") targets) targets
      | _ ->()) (Ssa.all_blocks ir);
    let text=Format.asprintf "%a" Ssa_printer.func ir in
    let ch=open_out("dumps/ssa/"^ir.Ssa.symbol^".ssa") in output_string ch text;close_out ch;
    if ir.symbol=entry.symbol then (let ch=open_out "dumps/ssa/example.ssa" in output_string ch text;close_out ch)) functions irs;
  if case="06_dense_switch" || case="10_shared_switch" then require(!switches>0) "expected actual Cswitch";
  if case="10_shared_switch" then require(List.exists(fun(b:Ssa.block)->match b.terminator with
    | Switch{targets;_}->List.length(List.sort_uniq compare(Array.to_list targets))<Array.length targets
    | _ -> false)(Ssa.all_blocks entry)) "expected shared switch destination";
  let rng=Random.State.make [|4142;8|] in
  let random ()=let n=Random.State.full_int rng max_int in if Random.State.bool rng then n else -n in
  let inputs=match case with
    | "main"->List.init 26 Fun.id
    | "01_tail_recursive" | "03_mutual_recursion" ->List.init 101 Fun.id @ [1000]
    | "02_negative_guard" ->[min_int;min_int+1;-100;-1] @ List.init 101 Fun.id
    | "04_multiple_recursive_calls" ->List.init 19 Fun.id
    | _ -> [min_int;min_int+1;max_int-1;max_int;-100;-10;-1;0;1;2;3;4;5;6;7;9;10;11;42;100] @ List.init 1000(fun _->random()) in
  let out=open_out "dumps/validation/inputs.txt" in List.iter(Printf.fprintf out "%d\n") inputs;close_out out;
  require(Sys.command "./dumps/compiled/native < dumps/validation/inputs.txt > dumps/validation/native.txt"=0) "native harness failure";
  let native=open_in "dumps/validation/native.txt" in
  let tc=ref [] and ts=ref [] and budget_c=ref 0 and budget_s=ref 0 in
  let tick budget = incr budget; require(!budget<=100000) "test recursion budget exhausted" in
  let rec cmm name args = tick budget_c;
    cmm_eval ~call:cmm ~on_operation:(fun path->tc:=(name,path):: !tc)
      (List.find(fun f->f.Cmm.fun_name=name) functions) args in
  let rec ssa name args = tick budget_s;
    ssa_eval ~call:ssa ~on_operation:(fun path->ts:=(name,path):: !ts)
      (List.find(fun f->f.Ssa.symbol=name) irs) args in
  let calls=ref 0 in
  List.iter(fun n->let expected=tag(int_of_string(input_line native)) in
    tc:=[];ts:=[];budget_c:=0;budget_s:=0;
    require(cmm entry.symbol [tag n]=expected && ssa entry.symbol [tag n]=expected) (Printf.sprintf "%s mismatch at %d" case n);
    require(!tc= !ts && !budget_c= !budget_s) "recursive execution trace mismatch";
    calls:= !calls + !budget_s) inputs;
  require(try ignore(input_line native);false with End_of_file->true) "extra native output";close_in native;
  if case="main" || case="03_mutual_recursion" || case="04_multiple_recursive_calls" then
    require(!calls>List.length inputs) "recursion was not exercised";
  reject "duplicate symbol" (fun()->Ssa_program.check_closed (entry::irs));
  if case="main" then begin
    let alter replacement = List.map(fun (f:Ssa.func)-> {f with
      blocks=List.map(fun(b:Ssa.block)->{b with instructions=List.map(fun(i:Ssa.instruction)->match i.opcode with
        | Cmm.Capply _ -> {i with operands=replacement i.operands} | _ ->i) b.instructions}) f.blocks}) irs in
    reject "unresolved recursive target" (fun()->Ssa_program.check_closed (alter(function Ssa.Symbol(_,d)::args->Ssa.Symbol("missing",d)::args | x->x)));
    reject "recursive arity" (fun()->Ssa_program.check_closed (alter(function target::_->[target] | x->x)))
  end;
  if case="06_dense_switch" then begin
    let f=List.find(fun f->f.Cmm.fun_name=entry.symbol) functions in
    let d=Debuginfo.none in
    let c n=Cmm.Cconst_int(n,d) in
    let bad body=reject "malformed Cswitch" (fun()->ignore(Cmm_to_ssa.lower {f with fun_body=body})) in
    bad (Cswitch(c 0,[||],[||],d));
    bad (Cswitch(c 0,[|-1|],[|c 1,d|],d));
    bad (Cswitch(c 0,[|1|],[|c 1,d|],d));
    bad (Cswitch(c 0,[|0|],[|c 1,d;c 3,d|],d));
    let replace term = {entry with blocks=List.map(fun(b:Ssa.block)->match b.terminator with Switch _->{b with terminator=term b.terminator}|_->b) entry.blocks} in
    reject "empty switch" (fun()->Ssa_validate.check(replace(function Switch s->Switch{s with targets=[||]}|x->x)));
    reject "missing switch target" (fun()->Ssa_validate.check(replace(function Switch s->Switch{s with targets=[|999|]}|x->x)));
    reject "val selector" (fun()->Ssa_validate.check(replace(function Switch s->Switch{s with selector=Value(Parameter(Backend_var.With_provenance.var(List.hd entry.parameters).binding))}|x->x)))
  end;
  Printf.printf "PASS %s: %d native/Cmm/SSA comparisons; %d evaluated SSA frames; %d Cswitch; stock Cmm, complete opcode/debug paths, switch table/sharing, recursive traces and closed-call validation.\n" case (List.length inputs) !calls !switches
