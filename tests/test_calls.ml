open Ocaml2vec
open Arithmetic_support
let () =
  let phrases = Cmm_extract.from_file ~source_file:"example.ml" ~output_prefix:"dumps/compiled/extracted/example" in
  require (Format.asprintf "%a" Cmm_extract.print_phrases phrases = read_file "dumps/cmm/raw/example.txt") "stock Cmm mismatch";
  let functions = List.filter_map (function Cmm.Cfunction f when f.fun_args <> [] -> Some f | _ -> None) phrases in
  let supported = List.filter (fun f -> not (String.starts_with ~prefix:"camlExample__discarded_" f.Cmm.fun_name)) functions in
  let irs = List.map (fun f -> let ir = Cmm_to_ssa.lower f in Ssa_validate.check ir; ir) supported in
  List.iter (fun ir ->
    let ch = open_out ("dumps/ssa/" ^ ir.Ssa.symbol ^ ".ssa") in
    output_string ch (Format.asprintf "%a" Ssa_printer.func ir); close_out ch) irs;
  let boundary = List.find (fun f -> String.starts_with ~prefix:"camlExample__discarded_" f.Cmm.fun_name) functions in
  let discarded_ir=Cmm_to_ssa.lower boundary in Ssa_validate.check discarded_ir;
  let dbg = Debuginfo.none in
  let fixture = List.hd supported in
  let bad label expr = reject label (fun () -> ignore (Cmm_to_ssa.lower {fixture with Cmm.fun_body=expr})) in
  bad "void call in value position" (Cmm.Cop(Capply Cmm.typ_void,[Cconst_symbol("f",dbg)],dbg));
  bad "indirect target" (Cmm.Cop (Capply Cmm.typ_val, [Cconst_int (1,dbg)],dbg));
  bad "float call result" (Cmm.Cop (Capply Cmm.typ_float, [Cconst_symbol ("f",dbg)],dbg));
  bad "symbol as value" (Cmm.Cconst_symbol ("f",dbg));
  let trace_cmm = ref [] and trace_ssa = ref [] in
  let rec cmm name args = cmm_eval ~call:cmm ~on_operation:(fun path -> trace_cmm := (name,path):: !trace_cmm) (List.find (fun f -> f.Cmm.fun_name=name) supported) args in
  let rec ssa name args = ssa_eval ~call:ssa ~on_operation:(fun path -> trace_ssa := (name,path):: !trace_ssa) (List.find (fun f -> f.Ssa.symbol=name) irs) args in
  List.iter(fun x -> let args=[tag x;tag 2] in
    require(cmm_eval ~call:cmm boundary args=ssa_eval ~call:ssa discarded_ir args)
      "discarded call mismatch") [min_int;-1;0;1;max_int];
  let names = ["add";"direct";"nested";"bound";"branches";"operands";"constants"] in
  let rng = Random.State.make [|4142;5|] in
  let boundary = [0;1;-1;2;3;5;min_int;min_int+1;max_int-1;max_int] in
  let pairs = List.concat_map (fun x -> List.map (fun y -> x,y) boundary) boundary @
    List.init 1000 (fun _ -> Random.State.full_int rng max_int, -(Random.State.full_int rng max_int)) in
  let input = open_out "dumps/validation/inputs.txt" in
  List.iter (fun (x,y) -> Printf.fprintf input "%d %d\n" x y) pairs; close_out input;
  require (Sys.command "./dumps/compiled/native < dumps/validation/inputs.txt > dumps/validation/native.txt"=0) "native failure";
  let native = open_in "dumps/validation/native.txt" in
  List.iter (fun (x,y) -> List.iter (fun name ->
    let f = List.find (fun f -> String.starts_with ~prefix:("camlExample__"^name^"_") f.Cmm.fun_name) supported in
    trace_cmm := []; trace_ssa := [];
    let expected = tag (int_of_string (input_line native)) in
    require (cmm f.fun_name [tag x;tag y]=expected && ssa f.fun_name [tag x;tag y]=expected) ("call mismatch "^name);
    require (!trace_cmm = !trace_ssa) "call operation execution trace mismatch") names) pairs;
  close_in native;
  let operands = List.find (fun f -> String.starts_with ~prefix:"camlExample__operands_" f.Ssa.symbol) irs in
  let calls = ref [] in
  ignore (ssa_eval ~call:(fun name args -> calls := (name,args):: !calls; ssa name args) operands [tag 2;tag 3]);
  require (List.map snd (List.rev !calls) = [[tag 3];[tag 2];[tag 4;tag 9]])
    "right-to-left call argument order changed";
  Printf.printf "PASS: 7700 native/Cmm/SSA comparisons; stock Cmm equality; all emitted SSA validated; execution traces and right-to-left nested call order; four unsupported forms rejected.\n"
