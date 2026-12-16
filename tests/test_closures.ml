open Ocaml2vec
open Arithmetic_support
let () =
  require(Array.length Sys.argv=2) "expected closure case ID";
  let case=Sys.argv.(1) in
  let phrases=Cmm_extract.from_file ~source_file:"example.ml" ~output_prefix:"dumps/compiled/extracted/example" in
  require(Format.asprintf "%a" Cmm_extract.print_phrases phrases=read_file "dumps/cmm/raw/example.txt") "stock Cmm mismatch";
  let higher=String.starts_with ~prefix:"hof_" case in
  let poly=String.starts_with ~prefix:"poly_" case in
  let structural=List.exists (fun prefix -> String.starts_with ~prefix case)
    ["abstract_";"array_";"loop_"] in
  let include_helpers=structural || higher || poly || String.starts_with ~prefix:"partial_" case in
  let helpers=Cmm_extract.application_helpers () in
  let phrases=phrases @ helpers in
  if include_helpers then begin
    let out=open_out "dumps/cmm/raw/helpers.txt" in
    output_string out (Format.asprintf "%a" Cmm_extract.print_phrases helpers);close_out out
  end;
  let functions=List.filter_map(function Cmm.Cfunction f when f.fun_args<>[] && (include_helpers || not(String.starts_with ~prefix:"caml_" f.fun_name))->Some f|_->None) phrases in
  let statics=List.filter(fun (s:Cmm_closure.static)->include_helpers || s.direct=None)(Cmm_closure.statics phrases) in
  let irs=List.map (Cmm_to_ssa.lower ~code_symbols:(Cmm_closure.code_symbols phrases)
    ~data_symbols:(Cmm_extract.exception_data_symbols() @ Cmm_closure.data_symbols phrases)) functions in
  let targets=List.concat_map(fun(s:Cmm_closure.static)->s.code::Option.to_list s.direct)statics @
    List.concat_map(fun ir->List.concat_map(fun(b:Ssa.block)->List.concat_map(fun(i:Ssa.instruction)->
      match i.opcode,i.operands with
      | Cmm.Calloc,_::Ssa.Symbol(code,_)::_::Symbol(direct,_)::_->[code;direct]
      | Cmm.Calloc,_::Ssa.Symbol(name,_)::_->[name]
      | _->[])b.instructions)(Ssa.all_blocks ir))irs in
  Ssa_program.check_closed ~statics ~indirect_targets:targets irs;
  if case="hof_main" then begin
    let missing={ (List.hd statics) with code="missing_callback" } in
    reject "unresolved static callback" (fun () ->
      Ssa_program.check_closed ~statics:[missing] ~indirect_targets:targets irs)
  end;
  let ch=open_out "dumps/ssa/static_closures.txt" in
  List.iter(fun s->output_string ch (Format.asprintf "%a" Cmm_closure.print_static s))statics;close_out ch;
  let entry_name="compute" in
  let entry=List.find(fun f->String.starts_with ~prefix:("camlExample__"^entry_name^"_") f.Ssa.symbol) irs in
  List.iter2(fun f ir ->
    let nodes=Hashtbl.create 32 in
    let rec visit path = function
      | Cmm.Cop(op,args,dbg)->Hashtbl.add nodes path (op,args,dbg);List.iteri(fun n e->visit(path@[n]) e) args
      | Ctrywith(a,_,b,_) | Clet(_,a,b)|Csequence(a,b)->visit(path@[0]) a;visit(path@[1]) b
      | Cifthenelse(a,_,b,_,c,_)->visit(path@[0]) a;visit(path@[1]) b;visit(path@[2]) c
      | Cswitch(e,_,cases,_) -> visit(path@[0]) e; Array.iteri(fun n (e,_)->visit(path@[n+1]) e) cases
      | Ccatch(_,[( _,_,handler,_)],body)->visit(path@[0]) body;visit(path@[1]) handler
      | Cexit(_,args)->List.iteri(fun n e->visit(path@[n]) e) args
      | Clet_mut(_,_,a,b)->visit(path@[0]) a;visit(path@[1]) b
      | Cassign(_,rhs)->visit(path@[0]) rhs
      | Ctuple [] -> ()
      | Cvar _|Cconst_int _|Cconst_natint _|Cconst_symbol _->()
      | _->failwith "unexpected closure Cmm" in
    visit [] f.Cmm.fun_body;
    let instructions=List.concat_map(fun(b:Ssa.block)->b.instructions @
      (match b.terminator with
       | Invoke {call;_}->[call]
       | Raise {opcode;exception_value;debug;cmm_path;_}->
           [Ssa.{result=None;opcode;operands=[exception_value];machine_type=Cmm.typ_void;debug;cmm_path}]
       | _->[]))(Ssa.all_blocks ir) in
    require(List.length instructions=Hashtbl.length nodes) "missing/duplicate operation";
    List.iter(fun(i:Ssa.instruction)->
      let op,args,dbg=Hashtbl.find nodes i.cmm_path in
      require(op=i.opcode && dbg=i.debug) "operation/attribute/debug mismatch";
      List.iter2(fun expr operand->match expr with
        | Cmm.Cconst_int(n,d)->require(operand=Ssa.Constant(n,d)) "int literal changed"
        | Cconst_natint(n,d)->require(operand=Ssa.Native_constant(n,d)) "header literal changed"
        | Cconst_symbol(name,dbg)->require(operand=Ssa.Symbol(name,dbg) || operand=Ssa.Data_symbol(name,dbg)) "symbol changed"
        | _->()) args i.operands;
      Hashtbl.remove nodes i.cmm_path) instructions;
    let text=Format.asprintf "%a" Ssa_printer.func ir in
    let write path=let out=open_out path in output_string out text;close_out out in
    write("dumps/ssa/"^ir.Ssa.symbol^".ssa");if ir.symbol=entry.symbol then write "dumps/ssa/example.ssa") functions irs;
  let bounds=[0;1;-1;2;3;4;min_int;min_int+1;max_int-1;max_int] in
  let rng=Random.State.make [|4142;15|] in
  let random()=let n=Random.State.full_int rng max_int in if Random.State.bool rng then n else -n in
  let pairs=List.concat_map(fun x->List.map(fun y->x,y)bounds)bounds @ List.init 1000(fun n->
    let x=random() in
    (* Full-width random indices almost always fail the first check. *)
    let y=if String.starts_with ~prefix:"array_" case && n<500 then n mod 3 else random() in
    x,y) in
  let out=open_out "dumps/validation/inputs.txt" in
  List.iter(fun(x,y)->Printf.fprintf out "%d %d\n" x y) pairs;close_out out;
  require(Sys.command "./dumps/compiled/native < dumps/validation/inputs.txt > dumps/validation/native.txt"=0) "native failure";
  let native=open_in "dumps/validation/native.txt" in
  let callback_count=ref 0 in
  let executed=Hashtbl.create 16 in
  List.iter(fun(x,y)->
    let expected=input_line native in
    let hc,sc,mc,dc,oc,ac=Closure_runtime.create phrases and hs,ss,ms,ds,os,ass=Closure_runtime.create phrases in
    let tc=ref [] and ts=ref [] in
    let op trace name path=trace:=(name,path,None):: !trace in
    let branch trace name path taken=trace:=(name,path,Some taken):: !trace in
    let callbacks=ref 0 in
    let id_inputs=ref [] in
    let rec cmm name args=cmm_eval ~symbol:sc ~memory:mc ~call:cmm ~indirect:(dc cmm)
      ~on_operation:(op tc name) ~on_branch:(branch tc name)
      (List.find(fun f->f.Cmm.fun_name=name)functions)args in
    let rec ssa name args=Hashtbl.replace executed name ();
      let result=ssa_eval ~symbol:ss ~memory:ms ~call:ssa ~indirect:(fun target args -> incr callbacks; ds ssa target args)
      ~on_operation:(op ts name) ~on_branch:(branch ts name)
      (List.find(fun f->f.Ssa.symbol=name)irs)args in
      if case="poly_main" && String.starts_with ~prefix:"camlExample__id_" name then begin
        require(args=[result]) "identity changed the original word";
        id_inputs:=result:: !id_inputs
      end;
      result in
    let vc=oc(fun()->cmm entry.symbol [tag x;tag y]) and vs=os(fun()->ssa entry.symbol [tag x;tag y]) in
    require(vc=expected && vs=expected) (Printf.sprintf "closure native mismatch %s x=%d y=%d native=%s cmm=%s ssa=%s" case x y expected vc vs);
    if case="poly_main" then begin
      match !id_inputs with
      | [pair;word] ->
          require(word=tag x && Hashtbl.find hs.sizes pair=2 &&
            Hashtbl.find hs.words pair=tag x && Hashtbl.find hs.words (Int64.add pair 8L)=tag y)
            "identity must preserve the integer and the original pair"
      | _ -> failwith "expected two calls to the shared identity body"
    end;
    if case="array_main" then begin
      (* Static closures also have sizes. Select the tag-zero three-word block. *)
      let arrays=Hashtbl.to_seq hs.sizes |> Seq.filter (fun (base,_)->
        Hashtbl.find hs.words (Int64.sub base 8L)=3072L) |> List.of_seq in
      require (List.length arrays=1) "expected one array";
      List.iter (fun (base,size) ->
        require (size=3) "expected three slots";
        for slot=0 to size-1 do
          let address=Int64.add base (Int64.of_int (8*slot)) in
          let delta=if y=slot then 10 else 0 in
          require (Hashtbl.find hs.words address=tag (x+slot+delta))
            "wrong slot updated or failed check modified array"
        done) arrays
    end;
    callback_count:= !callback_count + !callbacks;
    if higher then begin
      let count=match case with
        | "hof_main" | "hof_04_multiple" | "hof_09_fold_left"
        | "hof_10_tuple" | "hof_12_list" | "hof_13_partial_map" | "hof_14_mutation" -> 2
        | "hof_07_map" -> if x<0 then 0 else 3
        | "hof_08_filter" | "hof_02_composition" -> 3
        | _ -> 1 in
      require(!callbacks=count)(Printf.sprintf "%s expected %d indirect calls, saw %d" case count !callbacks)
    end;
    require(!tc= !ts) "closure operation/branch trace mismatch";
    let expected_allocations=match case with
      | "09_static" | "partial_13_apply_three" -> 0
      | "partial_11_argument_raise" when x < 0 -> 0
      | "02_two_instances" | "08_nested" | "partial_04_staged" | "partial_14_underapply_two" -> 2
      | _ -> 1 in
    require(!ac= !ass && (structural || higher || poly || !ac=expected_allocations)) "unexpected dynamic closure allocation count";
    require(Hashtbl.length hc.words=Hashtbl.length hs.words) "heap size mismatch";
    Hashtbl.iter(fun address word->require(Hashtbl.find hs.words address=word) "heap contents mismatch") hc.words) pairs;
  require(try ignore(input_line native);false with End_of_file->true) "extra native output";close_in native;
  if include_helpers then begin
    if case="poly_main" then print_endline "Identity preserved 1100 tagged integers and 1100 original pair pointers.";
    if higher || poly then Printf.printf "Indirect calls executed in SSA: %d\n" !callback_count;
    let ran=Hashtbl.fold(fun name () names->name::names)executed [] |> List.sort compare in
    Printf.printf "Executed functions: %s\n" (String.concat ", " ran);
    List.iter(fun name->require(Hashtbl.mem executed name)("helper not exercised: "^name))
      (match case with
       | "partial_03_unknown" -> ["caml_curry2";"caml_curry2_1"]
       | "partial_04_staged" -> ["caml_curry3";"caml_curry3_1";"caml_curry3_2"]
       | "partial_05_shortcut" -> ["caml_apply2";"caml_curry3_1_app"]
       | "partial_06_fallback" -> ["caml_apply2"]
       | "partial_13_apply_three" -> ["caml_apply3"]
       | "partial_14_underapply_two" -> ["caml_apply2";"caml_curry3_2"]
       | _ -> [])
  end;
  if case="main" then Closure_rules.check (List.hd functions);
  Printf.printf "PASS %s: 1100 native/Cmm/SSA outcomes (normal or raised); exact operation/attribute/literal/debug paths; execution traces and heap contents; %sallocation counts, dominance and phis.\n" case
    (if structural then "" else "validated closure layouts, code/environment dispatch, ")
