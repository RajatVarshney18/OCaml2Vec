open Ocaml2vec
open Arithmetic_support
let () =
  require(Array.length Sys.argv=2) "expected local reference case ID";
  let case=Sys.argv.(1) in
  let phrases=Cmm_extract.from_file ~source_file:"example.ml" ~output_prefix:"dumps/compiled/extracted/example" in
  require(Format.asprintf "%a" Cmm_extract.print_phrases phrases=read_file "dumps/cmm/raw/example.txt") "stock Cmm mismatch";
  let functions=List.filter_map(function Cmm.Cfunction f when f.fun_args<>[]->Some f|_->None) phrases in
  let irs=List.map Cmm_to_ssa.lower functions in
  Ssa_program.check_closed irs;
  let entry_name="compute" in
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
      | Clet_mut(_,_,a,b)->visit(path@[0]) a;visit(path@[1]) b
      | Cassign(_,rhs)->visit(path@[0]) rhs
      | Ctuple [] -> ()
      | Cvar _|Cconst_int _|Cconst_natint _|Cconst_symbol _->()
      | _->failwith "unexpected local reference Cmm" in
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
  let bounds=[0;1;-1;2;3;4;min_int;min_int+1;max_int-1;max_int] in
  let rng=Random.State.make [|4142;13|] in
  let random()=let n=Random.State.full_int rng max_int in if Random.State.bool rng then n else -n in
  let pairs=List.concat_map(fun x->List.map(fun y->x,y)bounds)bounds @ List.init 1000(fun _->let x=random() in x,random()) in
  let out=open_out "dumps/validation/inputs.txt" in
  List.iter(fun(x,y)->Printf.fprintf out "%d %d\n" x y) pairs;close_out out;
  require(Sys.command "./dumps/compiled/native < dumps/validation/inputs.txt > dumps/validation/native.txt"=0) "native failure";
  let native=open_in "dumps/validation/native.txt" in
  List.iter(fun(x,y)->
    let expected=int_of_string(input_line native) in
    let hc=Tuple_heap.create() and hs=Tuple_heap.create() in
    let tc=ref [] and ts=ref [] in
    let op trace name path=trace:=(name,path,None):: !trace in
    let branch trace name path taken=trace:=(name,path,Some taken):: !trace in
    let rec cmm name args=cmm_eval ~memory:(Ref_heap.operation hc) ~call:cmm
      ~on_operation:(op tc name) ~on_branch:(branch tc name)
      (List.find(fun f->f.Cmm.fun_name=name)functions)args in
    let rec ssa name args=ssa_eval ~memory:(Ref_heap.operation hs) ~call:ssa
      ~on_operation:(op ts name) ~on_branch:(branch ts name)
      (List.find(fun f->f.Ssa.symbol=name)irs)args in
    let vc=cmm entry.symbol [tag x;tag y] and vs=ssa entry.symbol [tag x;tag y] in
    require(vc=tag expected && vs=tag expected) ("local reference native mismatch "^case);
    require(!tc= !ts) "local reference operation/branch trace mismatch";
    let allocations=if case="16_mixed_heap" then 1 else 0 in
    require(Hashtbl.length hc.sizes=allocations && Hashtbl.length hs.sizes=allocations) "local/heap allocation count";
    require(Hashtbl.length hc.words=Hashtbl.length hs.words) "heap size mismatch";
    Hashtbl.iter(fun address word->require(Hashtbl.find hs.words address=word) "heap contents mismatch") hc.words) pairs;
  require(try ignore(input_line native);false with End_of_file->true) "extra native output";close_in native;
  (* These source fixtures should be promoted: no heap operations may remain. *)
  if case<>"16_mixed_heap" then List.iter(fun ir ->List.iter(fun(b:Ssa.block)->List.iter(fun(i:Ssa.instruction)->
    match i.opcode with Cmm.Calloc|Cload _|Cstore _ ->failwith "unexpected heap operation after promotion"
    | _ ->())b.instructions)(Ssa.all_blocks ir))irs;
  if case="main" then Local_ref_rules.check (List.hd functions);
  Printf.printf "PASS %s: 1100 native/Cmm/SSA comparisons; exact operation/attribute/literal/debug paths and execution traces; validated dominance/phis; allocation/heap checks; no heap operations in fully promoted fixtures.\n" case
