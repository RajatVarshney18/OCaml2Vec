open Ocaml2vec
open Arithmetic_support
let () =
  let phrases = Cmm_extract.from_file ~source_file:"example.ml" ~output_prefix:"dumps/compiled/extracted/example" in
  require (Format.asprintf "%a" Cmm_extract.print_phrases phrases = read_file "dumps/cmm/raw/example.txt") "stock Cmm mismatch";
  let functions = List.filter_map (function Cmm.Cfunction f when f.fun_args<>[] -> Some f | _ -> None) phrases in
  let irs = List.map (fun f -> let ir=Cmm_to_ssa.lower f in Ssa_validate.check ir; ir) functions in
  require (List.length irs=11) "fixture count changed";
  List.iter2 (fun f ir ->
    let nodes=Hashtbl.create 32 in
    let rec visit path = function
      | Cmm.Cop(op,args,dbg) -> Hashtbl.add nodes path (op,dbg); List.iteri (fun i e -> visit (path@[i]) e) args
      | Clet(_,a,b) | Csequence(a,b) -> visit (path@[0]) a; visit (path@[1]) b
      | Cifthenelse(a,_,b,_,c,_) -> visit (path@[0]) a; visit (path@[1]) b; visit (path@[2]) c
      | Cvar _ | Cconst_int _ | Cconst_natint _ | Cconst_symbol _ -> ()
      | _ -> failwith "unexpected tuple Cmm" in
    visit [] f.Cmm.fun_body;
    let instructions=List.concat_map (fun (b:Ssa.block)->b.instructions) (Ssa.all_blocks ir) in
    require (List.length instructions=Hashtbl.length nodes) "operation count changed";
    List.iter (fun (i:Ssa.instruction)->require (Hashtbl.find nodes i.cmm_path=(i.opcode,i.debug)) "operation payload/debug mismatch";Hashtbl.remove nodes i.cmm_path) instructions;
    let out=open_out ("dumps/ssa/"^ir.Ssa.symbol^".ssa") in
    output_string out (Format.asprintf "%a" Ssa_printer.func ir);close_out out) functions irs;
  let names=["pair";"first";"second";"sum";"triple";"nested";"mixed";"swap";"bound";"choose";"eliminated"] in
  let find name=List.find (fun f->String.starts_with ~prefix:("camlExample__"^name^"_") f.Cmm.fun_name) functions in
  let rng=Random.State.make [|4142;7|] in
  let random ()=let n=Random.State.full_int rng max_int in if Random.State.bool rng then n else -n in
  let boundary=[0;1;-1;2;3;5;min_int;min_int+1;max_int-1;max_int] in
  let pairs=List.concat_map (fun x->List.map (fun y->x,y) boundary) boundary @ List.init 1000 (fun _->let x=random() in x,random()) in
  let out=open_out "dumps/validation/inputs.txt" in
  List.iter(fun(x,y)->Printf.fprintf out "%d %d\n" x y) pairs;close_out out;
  require (Sys.command "./dumps/compiled/native < dumps/validation/inputs.txt > dumps/validation/native.txt"=0) "native failure";
  let native=open_in "dumps/validation/native.txt" in
  List.iter(fun(x,y)->List.iter(fun name->
    let expected=input_line native in
    let hc=Tuple_heap.create() and hs=Tuple_heap.create() in
    let tc=ref [] and ts=ref [] in
    let rec cmm name args = cmm_eval ~memory:(Tuple_heap.operation hc) ~call:cmm
      ~on_operation:(fun path->tc:=(name,path):: !tc)
      (List.find(fun f->f.Cmm.fun_name=name) functions) args in
    let rec ssa name args = ssa_eval ~memory:(Tuple_heap.operation hs) ~call:ssa
      ~on_operation:(fun path->ts:=(name,path):: !ts)
      (List.find(fun f->f.Ssa.symbol=name) irs) args in
    let args heap = if name="first" || name="second" then [Tuple_heap.pair heap (tag x) (tag y)] else [tag x;tag y] in
    let symbol=(find name).fun_name in
    let c=Tuple_heap.render hc (cmm symbol (args hc)) in
    let s=Tuple_heap.render hs (ssa symbol (args hs)) in
    require (c=expected && s=expected) ("tuple mismatch: "^name);
    require (!tc= !ts) "tuple operation order mismatch";
    require (Hashtbl.length hc.sizes=Hashtbl.length hs.sizes) "allocation count mismatch") names) pairs;
  close_in native;
  let f=find "pair" and d=Debuginfo.none in
  let c n=Cmm.Cconst_int(n,d) in
  let bad name body=reject name(fun()->ignore(Cmm_to_ssa.lower {f with fun_body=body})) in
  bad "header size" (Cop(Calloc,[c 3072;c 1;c 3],d));
  bad "reserved runtime tag" (Cop(Calloc,[c 2294;c 1;c 3],d));
  bad "static tuple symbol" (Cconst_symbol("constant_tuple",d));
  bad "misaligned offset" (Cop(Cadda,[c 1;c 3],d));
  bad "unsupported load chunk" (Cop(Cload(Byte_signed,Mutable),[c 1],d));
  let ir=List.find(fun f->String.starts_with ~prefix:"camlExample__second_" f.Ssa.symbol) irs in
  let address=List.hd ir.entry.instructions in
  reject "derived address in arithmetic" (fun()->Ssa_validate.check {ir with entry={ir.entry with instructions=ir.entry.instructions @
    [Ssa.{result=Some 999;opcode=Caddi;operands=[Value(Temporary (Option.get address.result));Constant(1,d)];machine_type=Cmm.typ_int;debug=d;cmm_path=[]}]}});
  Printf.printf "PASS: 12100 native/Cmm/SSA structural-value comparisons; full operation/debug paths and execution order; allocation counts; 6 rejection checks.\n"
