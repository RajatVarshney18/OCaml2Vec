open Ocaml2vec
open Arithmetic_support
let () =
  require(Array.length Sys.argv=2) "expected ADT case ID";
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
      | _->failwith "unexpected ADT Cmm" in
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
  (* Include constructor tags in output: tag 0 and tag 1 with identical payloads
     must not compare equal. Native harnesses use source pattern matching. *)
  let rec render h word =
    if Int64.logand word 1L = 1L then string_of_int (untag word)
    else let n=Hashtbl.find h.Tuple_heap.sizes word in
      let header=Hashtbl.find h.words (Int64.sub word 8L) in
      Int64.to_string (Int64.logand header 255L) ^ "(" ^
      String.concat "," (List.init n (fun i -> render h
        (Hashtbl.find h.words (Int64.add word (Int64.of_int (8*i)))))) ^ ")" in
  let bounds=[0;1;-1;2;3;5;min_int;min_int+1;max_int-1;max_int] in
  let rng=Random.State.make [|4142;9|] in
  let random()=let n=Random.State.full_int rng max_int in if Random.State.bool rng then n else -n in
  let pairs=List.concat_map(fun x->List.map(fun y->x,y)bounds)bounds @ List.init 1000(fun _->let x=random() in x,random()) in
  let out=open_out "dumps/validation/inputs.txt" in List.iter(fun(x,y)->Printf.fprintf out "%d %d\n" x y)pairs;close_out out;
  require(Sys.command "./dumps/compiled/native < dumps/validation/inputs.txt > dumps/validation/native.txt"=0) "native failure";
  let native=open_in "dumps/validation/native.txt" in
  List.iter(fun(x,y)->
    let expected=input_line native in
    let hc=Tuple_heap.create() and hs=Tuple_heap.create() in
    let tc=ref [] and ts=ref [] in
    let op trace name path=trace:=(name,path,None):: !trace in
    let branch trace name path taken=trace:=(name,path,Some taken):: !trace in
    let rec cmm name args=cmm_eval ~memory:(Tuple_heap.operation hc) ~call:cmm
      ~on_operation:(op tc name) ~on_branch:(branch tc name)
      (List.find(fun f->f.Cmm.fun_name=name)functions)args in
    let rec ssa name args=ssa_eval ~memory:(Tuple_heap.operation hs) ~call:ssa
      ~on_operation:(op ts name) ~on_branch:(branch ts name)
      (List.find(fun f->f.Ssa.symbol=name)irs)args in
    let args=[tag x;tag y] in
    let vc=cmm entry.symbol args and vs=ssa entry.symbol args in
    require(render hc vc=expected && render hs vs=expected) ("ADT mismatch "^case);
    require(!tc= !ts) "ADT execution trace mismatch";
    require(Hashtbl.length hc.words=Hashtbl.length hs.words) "heap size mismatch";
    Hashtbl.iter(fun address word -> require(Hashtbl.find hs.words address=word) "heap contents mismatch") hc.words) pairs;
  require(try ignore(input_line native);false with End_of_file->true) "extra native output";close_in native;
  let f=List.hd functions and dbg=Debuginfo.none in
  let c n=Cmm.Cconst_natint(Nativeint.of_int n,dbg) in
  let bad header fields=reject "invalid block header" (fun()->ignore(Cmm_to_ssa.lower {f with fun_body=Cop(Calloc,c header::fields,dbg)})) in
  bad 0 []; bad 1270 [c 1]; bad 2048 [c 1]; bad 1024 [c 1;c 3];
  (* Reserved runtime tags and color bits are not ordinary constructor layouts. *)
  bad 1280 [c 1]; bad (-1) [c 1];
  if case="main" then begin
    let v=Backend_var.create_local "payload" in
    let binding=Backend_var.With_provenance.create v in
    let input=Backend_var.With_provenance.var (fst (List.hd f.fun_args)) in
    let exit n=Cmm.Cexit(901,[Cop(Caddi,[c n;c 2],dbg)]) in
    let body=Cmm.Cifthenelse(Cop(Ccmpi Clt,[Cvar input;c 1],dbg),dbg,exit 3,dbg,exit 5,dbg) in
    let catch body params=Cmm.Ccatch(Nonrecursive,[(901,params,Cvar v,dbg)],body) in
    let fixture={f with fun_body=catch body [binding,Cmm.typ_val]} in
    let ir=Cmm_to_ssa.lower fixture in Ssa_validate.check ir;
    List.iter(fun x ->
      let values=List.map(fun _->tag x) f.fun_args in
      require(cmm_eval fixture values=ssa_eval ir values) "parameterized static exit mismatch") [-1;0;1];
    let invalid body params=reject "invalid static arguments" (fun()->ignore(Cmm_to_ssa.lower {f with fun_body=catch body params})) in
    invalid (Cexit(901,[])) [binding,Cmm.typ_val];
    invalid (Cexit(901,[c 1])) [binding,Cmm.typ_float];
    invalid (Cexit(901,[Cvar input])) [binding,Cmm.typ_int];
    (* Byte loads zero-extend the low header byte, independently of size bits. *)
    let heap=Tuple_heap.create() in
    let ptr=Tuple_heap.allocate heap 1269L [1L] in
    require(Tuple_heap.operation heap (Cload(Byte_unsigned,Mutable)) [Int64.sub ptr 8L]=245L) "header byte not zero-extended";
    reject "unsupported signed byte" (fun()->ignore(Cmm_to_ssa.lower
      {f with fun_body=Cop(Cload(Byte_signed,Mutable),[Cvar input],dbg)}))
  end;
  Printf.printf "PASS %s: 1100 native/Cmm/SSA tag-sensitive results, heap contents and execution traces; complete opcode/attribute/literal/debug paths; 6 malformed-header rejections.\n" case
