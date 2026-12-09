open Ocaml2vec
open Arithmetic_support
let () =
  require(Array.length Sys.argv=2) "expected list case ID";
  let case=Sys.argv.(1) in
  let phrases=Cmm_extract.from_file ~source_file:"example.ml" ~output_prefix:"dumps/compiled/extracted/example" in
  require(Format.asprintf "%a" Cmm_extract.print_phrases phrases=read_file "dumps/cmm/raw/example.txt") "stock Cmm mismatch";
  let functions=List.filter_map(function Cmm.Cfunction f when f.fun_args<>[]->Some f|_->None) phrases in
  let irs=List.map Cmm_to_ssa.lower functions in
  Ssa_program.check_closed irs;
  let entry_name=if case="main" then "make" else "compute" in
  let entry=List.find(fun f->String.starts_with ~prefix:("camlExample__"^entry_name^"_") f.Ssa.symbol) irs in
  List.iter2(fun f ir ->
    let nodes=Hashtbl.create 32 in
    let rec visit path = function
      | Cmm.Cop(op,args,dbg)->Hashtbl.add nodes path (op,args,dbg);List.iteri(fun n e->visit(path@[n]) e) args
      | Clet(_,a,b)|Csequence(a,b)->visit(path@[0]) a;visit(path@[1]) b
      | Cifthenelse(a,_,b,_,c,_)->visit(path@[0]) a;visit(path@[1]) b;visit(path@[2]) c
      | Cswitch(e,_,cases,_) -> visit(path@[0]) e; Array.iteri(fun n (e,_)->visit(path@[n+1]) e) cases
      | Ccatch(Nonrecursive,[( _,_,handler,_)],body)->visit(path@[0]) body;visit(path@[1]) handler
      | Cexit(_,args)->List.iteri(fun n e->visit(path@[n]) e) args
      | Cvar _|Cconst_int _|Cconst_natint _|Cconst_symbol _->()
      | _->failwith "unexpected list Cmm" in
    visit [] f.Cmm.fun_body;
    let instructions=List.concat_map(fun(b:Ssa.block)->b.instructions)(Ssa.all_blocks ir) in
    require(List.length instructions=Hashtbl.length nodes) "missing/duplicate operation";
    List.iter(fun(i:Ssa.instruction)->
      let op,args,dbg=Hashtbl.find nodes i.cmm_path in
      require(op=i.opcode && dbg=i.debug) "operation/attribute/debug mismatch";
      List.iter2(fun expr operand->match expr with
        | Cmm.Cconst_int(n,d)->require(operand=Ssa.Constant(n,d)) "int literal changed"
        | Cconst_natint(n,d)->require(operand=Ssa.Native_constant(n,d)) "header literal changed"
        | _->()) args i.operands;
      Hashtbl.remove nodes i.cmm_path) instructions;
    let text=Format.asprintf "%a" Ssa_printer.func ir in
    let write path=let out=open_out path in output_string out text;close_out out in
    write("dumps/ssa/"^ir.Ssa.symbol^".ssa");if ir.symbol=entry.symbol then write "dumps/ssa/example.ssa") functions irs;
  let list_result=List.mem case ["main";"01_list_literal";"03_tail";"06_map";"07_reverse";"08_append";"09_filter"] in
  let bounds=[0;1;-1;2;-2;5;min_int;min_int+1;max_int-1;max_int] in
  let rng=Random.State.make [|4142;11|] in
  let random()=let n=Random.State.full_int rng max_int in if Random.State.bool rng then n else -n in
  let fixtures=List.concat_map(fun x -> List.init 10(fun n ->
    x,List.init n (fun i -> List.nth bounds i))) bounds @
    List.init 1000(fun i ->
      let n=if i<10 then 128 else Random.State.int rng 33 in
      let xs=List.init n (fun _->random()) in
      (* Deliberately include head and deeper successful searches as well as misses. *)
      let x=if i mod 3=0 && xs<>[] then List.hd xs
        else if i mod 3=1 && xs<>[] then List.nth xs (List.length xs-1) else random() in
      x,xs) in
  let out=open_out "dumps/validation/inputs.txt" in
  List.iter(fun(x,xs)->output_string out (String.concat " " (List.map string_of_int (x::xs)) ^ "\n")) fixtures;close_out out;
  require(Sys.command "./dumps/compiled/native < dumps/validation/inputs.txt > dumps/validation/native.txt"=0) "native failure";
  let native=open_in "dumps/validation/native.txt" in
  List.iter(fun(x,xs)->
    let expected=input_line native in
    let hc=Tuple_heap.create() and hs=Tuple_heap.create() in
    let pc=List_heap.of_list hc xs and ps=List_heap.of_list hs xs in
    let before=Hashtbl.copy hc.words in
    let tc=ref [] and ts=ref [] in
    let calls_c=ref [] and calls_s=ref [] in
    let op trace name path=trace:=(name,path,None):: !trace in
    let branch trace name path taken=trace:=(name,path,Some taken):: !trace in
    let rec cmm name args=
      calls_c:=name:: !calls_c;
      cmm_eval ~memory:(Tuple_heap.operation hc) ~call:cmm
        ~on_operation:(op tc name) ~on_branch:(branch tc name)
        (List.find(fun f->f.Cmm.fun_name=name) functions) args in
    let rec ssa name args=
      calls_s:=name:: !calls_s;
      ssa_eval ~memory:(Tuple_heap.operation hs) ~call:ssa
        ~on_operation:(op ts name) ~on_branch:(branch ts name)
        (List.find(fun f->f.Ssa.symbol=name) irs) args in
    let vc=cmm entry.symbol [tag x;pc] and vs=ssa entry.symbol [tag x;ps] in
    let render h value=if list_result then List_heap.render (List_heap.to_list h value)
      else (require(Int64.logand value 1L=1L) "untagged scalar result";string_of_int(untag value)) in
    require(render hc vc=expected && render hs vs=expected) ("list result mismatch: "^case);
    require(!tc= !ts && !calls_c= !calls_s) "list execution/call trace mismatch";
    require(Hashtbl.length hc.words=Hashtbl.length hs.words) "heap size mismatch";
    Hashtbl.iter(fun address word -> require(Hashtbl.find hs.words address=word) "heap contents mismatch") hc.words;
    Hashtbl.iter(fun address word -> require(Hashtbl.find hc.words address=word && Hashtbl.find hs.words address=word) "input list mutated") before;
    let allocations=match case with
      | "main" -> 1 | "01_list_literal" -> 2
      | "06_map"|"07_reverse"|"08_append" -> List.length xs
      | "09_filter" -> List.length (List.filter (fun n->n>0) xs)
      | _ -> 0 in
    require(Hashtbl.length hc.sizes=List.length xs+allocations &&
      Hashtbl.length hs.sizes=List.length xs+allocations) "unexpected list allocation count";
    (* Rebuilding must produce fresh spine cells, even when contents happen
       to equal the input (e.g. mapping +0 or reversing a palindrome). *)
    if List.mem case ["06_map";"07_reverse";"08_append";"09_filter"] then
      List.iter (fun (h,value) ->
        let rec fresh n pointer = if n>0 then begin
          require(not(Hashtbl.mem before pointer)) "rebuilt spine reused an input cell";
          fresh (n-1) (List_heap.field h pointer 1)
        end in fresh allocations value) [hc,vc;hs,vs];
    List.iter(fun(h,p,v) -> match case with
      | "main" -> require(List_heap.field h v 1=p) "prepend did not share input tail"
      | "03_tail" -> require(v=(if p=List_heap.nil then p else List_heap.field h p 1)) "tail copied its result"
      | "08_append" -> require(List_heap.drop h (List.length xs) v=p) "append did not share right suffix"
      | _ -> ()) [hc,pc,vc;hs,ps,vs];
    if case="11_exists" then begin
      let rec inspected = function
        | [] -> 1
        | head::tail -> if head=x then 1 else 1+inspected tail in
      let count=List.length(List.filter(String.starts_with ~prefix:"camlExample__contains_") !calls_c) in
      require(count=inspected xs) "search did not short-circuit at first match"
    end) fixtures;
  require(try ignore(input_line native);false with End_of_file->true) "extra native output";close_in native;
  Printf.printf "PASS %s: 1100 native/Cmm/SSA comparisons; empty/singleton/boundary/random lists through length 128; opcode/attribute/literal/debug paths; execution/call traces; heap contents, allocation counts, input immutability and applicable sharing/short-circuit checks.\n" case
