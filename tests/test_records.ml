open Ocaml2vec
open Arithmetic_support
let () =
  require(Array.length Sys.argv=2) "expected record case ID";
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
      | Cvar _|Cconst_int _|Cconst_natint _|Cconst_symbol _->()
      | _->failwith "unexpected record Cmm" in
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
  let input_record=List.mem case ["01_field_access";"02_record_pattern";"03_functional_update"] in
  let expected_allocations=match case with
    | "04_nested_record"|"08_polymorphic_record"|"03_functional_update"->2
    | "11_unboxed_record"->0 | _->1 in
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
    let args h=if input_record then [Tuple_heap.pair h (tag x)(tag y)] else [tag x;tag y] in
    let ac=args hc and ass=args hs in
    let vc=cmm entry.symbol ac and vs=ssa entry.symbol ass in
    require(Tuple_heap.render hc vc=expected && Tuple_heap.render hs vs=expected) ("record mismatch "^case);
    require(!tc= !ts) "record execution trace mismatch";
    require(Hashtbl.length hc.sizes=expected_allocations && Hashtbl.length hs.sizes=expected_allocations) "unexpected allocation count";
    if input_record then begin
      let original=Printf.sprintf "(%d,%d)" x y in
      require(Tuple_heap.render hc (List.hd ac)=original && Tuple_heap.render hs (List.hd ass)=original) "input record changed";
      if case="03_functional_update" then require(vc<>List.hd ac && vs<>List.hd ass) "update did not allocate a fresh record"
    end) pairs;
  require(try ignore(input_line native);false with End_of_file->true) "extra native output";close_in native;
  let f=List.hd functions and dbg=Debuginfo.none in
  let c n=Cmm.Cconst_natint(Nativeint.of_int n,dbg) in
  let bad header fields=reject "invalid block header" (fun()->ignore(Cmm_to_ssa.lower {f with fun_body=Cop(Calloc,c header::fields,dbg)})) in
  bad 0 []; bad 1270 [c 1]; bad 2048 [c 1]; bad 1024 [c 1;c 3];
  Printf.printf "PASS %s: 1100 native/Cmm/SSA structural results and execution traces; complete opcode/attribute/literal/debug paths; %d total allocations per run including input; immutable input/fresh update checks; 4 malformed-header rejections.\n" case expected_allocations
