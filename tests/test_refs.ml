open Ocaml2vec
open Arithmetic_support
let () =
  require(Array.length Sys.argv=2) "expected reference case ID";
  let case=Sys.argv.(1) in
  let phrases=Cmm_extract.from_file ~source_file:"example.ml" ~output_prefix:"dumps/compiled/extracted/example" in
  require(Format.asprintf "%a" Cmm_extract.print_phrases phrases=read_file "dumps/cmm/raw/example.txt") "stock Cmm mismatch";
  let functions=List.filter_map(function Cmm.Cfunction f when f.fun_args<>[]->Some f|_->None) phrases in
  let irs=List.map Cmm_to_ssa.lower functions in
  Ssa_program.check_closed irs;
  let entry_name=if case="main" then "update" else "compute" in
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
      | Ctuple [] -> ()
      | Cvar _|Cconst_int _|Cconst_natint _|Cconst_symbol _->()
      | _->failwith "unexpected reference Cmm" in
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
  let scalar_input=List.mem case ["01_create";"09_fresh_escape"] in
  let unit_result=List.mem case ["03_unit_result";"10_swap"] in
  let bounds=[0;1;-1;2;-2;5;min_int;min_int+1;max_int-1;max_int] in
  let rng=Random.State.make [|4142;12|] in
  let random()=let n=Random.State.full_int rng max_int in if Random.State.bool rng then n else -n in
  let pairs=List.concat_map(fun x->List.map(fun y->x,y)bounds)bounds @ List.init 1000(fun _->let x=random() in x,random()) in
  let fixtures=List.mapi(fun i (x,y)->x,y,i mod 2) pairs in
  let out=open_out "dumps/validation/inputs.txt" in
  List.iter(fun(x,y,alias)->Printf.fprintf out "%d %d %d\n" x y alias) fixtures;close_out out;
  require(Sys.command "./dumps/compiled/native < dumps/validation/inputs.txt > dumps/validation/native.txt"=0) "native failure";
  let native=open_in "dumps/validation/native.txt" in
  List.iter(fun(x,y,alias)->
    let expected=input_line native in
    let hc=Tuple_heap.create() and hs=Tuple_heap.create() in
    let setup h = if scalar_input then [tag x;tag y],[] else
      let r=Ref_heap.create_cell h (tag x) in
      if case="10_swap" then
        let s=if alias=1 then r else Ref_heap.create_cell h (tag y) in [r;s],[r;s]
      else [r;tag y],[r] in
    let ac,pc=setup hc and ass,ps=setup hs in
    let initial=Hashtbl.length hc.sizes in
    let tc=ref [] and ts=ref [] and writes_c=ref [] and writes_s=ref [] in
    let memory h writes op args =
      (match op,args with Cmm.Cstore _,[address;value] -> writes:=(address,Ref_heap.read h address,value):: !writes | _->());
      Ref_heap.operation h op args in
    let op trace name path=trace:=(name,path,None):: !trace in
    let branch trace name path taken=trace:=(name,path,Some taken):: !trace in
    let rec cmm name args=cmm_eval ~memory:(memory hc writes_c) ~call:cmm
      ~on_operation:(op tc name) ~on_branch:(branch tc name)
      (List.find(fun f->f.Cmm.fun_name=name)functions)args in
    let rec ssa name args=ssa_eval ~memory:(memory hs writes_s) ~call:ssa
      ~on_operation:(op ts name) ~on_branch:(branch ts name)
      (List.find(fun f->f.Ssa.symbol=name)irs)args in
    let vc=cmm entry.symbol ac and vs=ssa entry.symbol ass in
    let render h pointers value =
      if unit_result then require(value=1L) "source unit is not tagged zero";
      let result=if scalar_input then Ref_heap.read h value else value in
      let state=if pointers=[] then "-" else String.concat "," (List.map(fun p->string_of_int(untag(Ref_heap.read h p))) pointers) in
      Printf.sprintf "%d|%s" (untag result) state in
    require(render hc pc vc=expected && render hs ps vs=expected) ("reference native mismatch "^case);
    require(!tc= !ts && !writes_c= !writes_s) "reference operation/branch/write trace mismatch";
    require(Hashtbl.length hc.words=Hashtbl.length hs.words) "heap size mismatch";
    Hashtbl.iter(fun addr word->require(Hashtbl.find hs.words addr=word) "heap mismatch") hc.words;
    let allocations=if scalar_input || (case="11_selected_ref" && y<=0) then 1 else 0 in
    require(Hashtbl.length hc.sizes=initial+allocations && Hashtbl.length hs.sizes=initial+allocations) "allocation count mismatch";
    let stores=match case with
      | "01_create"|"02_read"->0 | "05_sequence"|"07_operand_effects"|"10_swap"->2
      | "06_branch"->if y>0 then 1 else 0 | _->1 in
    require(List.length !writes_c=stores) "store count mismatch") fixtures;
  require(try ignore(input_line native);false with End_of_file->true) "extra native output";close_in native;
  (* Void instructions have no SSA definition; source unit is a separate constant. *)
  List.iter(fun ir ->List.iter(fun(b:Ssa.block)->List.iter(fun(i:Ssa.instruction)->
    match i.opcode with Cmm.Cstore _ ->require(i.result=None && i.machine_type=Cmm.typ_void) "store fabricated a result"
    | Capply ty when ty=Cmm.typ_void ->require(i.result=None) "void call fabricated a result"
    | _ ->require(i.result<>None) "value operation lost its result")b.instructions)(Ssa.all_blocks ir))irs;
  if case="main" then begin
    let f=List.hd functions in
    let dbg=Debuginfo.none in
    let var=Backend_var.With_provenance.var(fst(List.hd f.fun_args)) in
    let store=Cmm.Cop(Cstore(Word_val,Assignment),[Cvar var;Cconst_int(1,dbg)],dbg) in
    reject "store in value position" (fun()->ignore(Cmm_to_ssa.lower {f with fun_body=store}));
    let ir=entry in
    let change transform={ir with entry={ir.entry with instructions=List.map transform ir.entry.instructions}} in
    reject "void definition" (fun()->Ssa_validate.check(change(fun i->if i.Ssa.result=None then {i with result=Some 999} else i)));
    reject "missing scalar definition" (fun()->Ssa_validate.check(change(fun i->if i.Ssa.result<>None then {i with result=None} else i)));
    reject "store arity" (fun()->Ssa_validate.check(change(fun i->if i.Ssa.result=None then {i with operands=[]} else i)));
    reject "store address type" (fun()->Ssa_validate.check(change(fun i->if i.Ssa.result=None then {i with operands=[Ssa.Constant(1,dbg);Ssa.Constant(1,dbg)]} else i)))
  end;
  Printf.printf "PASS %s: 1100 native/Cmm/SSA results and final cell states; operation/branch/write traces; allocation/store counts; exact opcode attributes and paths; void stores have no result.\n" case
