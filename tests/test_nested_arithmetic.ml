open Ocaml2vec
open Arithmetic_support

let () =
  Cmm_extract.check_environment ();
  let phrases = Cmm_extract.from_file ~source_file:Sys.argv.(1)
      ~output_prefix:Sys.argv.(2) in
  require (Format.asprintf "%a" Cmm_extract.print_phrases phrases = read_file Sys.argv.(4))
    "structured extraction differs from stock ocamlopt -dcmm";
  let f = Cmm_extract.find_function ~symbol:"camlExample__product_of_sums_267" phrases in
  let ssa = Cmm_to_ssa.lower f in
  Ssa_validate.check ssa;
  require (Format.asprintf "%a" Ssa_printer.func ssa =
           Format.asprintf "%a" Ssa_printer.func (Cmm_to_ssa.lower f))
    "lowering is nondeterministic";
  require (ssa.symbol = f.fun_name && ssa.result_type = Cmm.typ_int
           && ssa.debug = f.fun_dbg
           && List.map (fun (p : Ssa.parameter) -> p.binding, p.machine_type)
                ssa.parameters = f.fun_args) "function metadata mismatch";

  (* These paths pin right-before-left traversal across two nontrivial
     sibling subtrees. Arithmetic equality alone cannot check this order. *)
  let expected = Cmm.[
    Caddi, [0;1;0;0]; Caddi, [0;1;0]; Casr, [0;1];
    Caddi, [0;0;0]; Caddi, [0;0]; Cmuli, [0]; Caddi, []] in
  require (List.map (fun (i : Ssa.instruction) -> i.opcode, i.cmm_path)
             ssa.entry.instructions = expected) "opcode/order/tree-path mismatch";
  List.iteri (fun n (i : Ssa.instruction) ->
    require (i.result = Some n && i.machine_type = Cmm.typ_int)
      "temporary numbering or machine type mismatch") ssa.entry.instructions;

  (* Rebuild the expression represented by the SSA def/use graph, including
     constants, operand order, identities and debug info. It must be exactly
     the compiler's tree, not merely arithmetically equivalent. *)
  let definitions = Hashtbl.create 8 in
  let expand = function
    | Ssa.Native_constant (n,dbg) -> Cmm.Cconst_natint(n,dbg)
    | Ssa.Symbol _ | Ssa.Data_symbol _ -> failwith "unexpected symbol"
    | Ssa.Constant (n, dbg) -> Cmm.Cconst_int (n, dbg)
    | Value (Parameter v) -> Cmm.Cvar v
    | Value (Temporary id) -> Hashtbl.find definitions id in
  List.iter (fun (i : Ssa.instruction) ->
    Hashtbl.add definitions (Option.get i.result)
      (Cmm.Cop (i.opcode, List.map expand i.operands, i.debug))) ssa.entry.instructions;
  let result = match ssa.entry.terminator with Ssa.Ret op -> op | _ -> failwith "expected ret" in
  require (expand result = f.fun_body) "SSA does not reconstruct the original Cmm tree";

  let d = Debuginfo.none in
  let x = Backend_var.With_provenance.var (fst (List.hd f.fun_args)) in
  let bad opcode args () =
    ignore (Cmm_to_ssa.lower {f with fun_body = Cmm.Cop (opcode, args, d)}) in
  reject "Cmuli arity" (bad Cmuli [Cvar x]);
  reject "Casr arity" (bad Casr [Cvar x]);
  reject "negative shift" (bad Casr [Cvar x; Cconst_int (-1,d)]);
  reject "oversized shift" (bad Casr [Cvar x; Cconst_int (64,d)]);
  reject "dynamic shift" (bad Casr [Cvar x; Cvar x]);
  reject "division remains unsupported" (bad Cdivi [Cvar x; Cconst_int (1,d)]);
  let check_bad_shift count =
    Ssa_validate.check {ssa with entry = {ssa.entry with instructions =
      List.map (fun (i : Ssa.instruction) ->
        if i.opcode = Cmm.Casr then
          {i with operands = [List.hd i.operands; count]} else i)
        ssa.entry.instructions}} in
  reject "SSA negative shift" (fun () -> check_bad_shift (Constant (-1,d)));
  reject "SSA oversized shift" (fun () -> check_bad_shift (Constant (64,d)));
  reject "SSA dynamic shift" (fun () -> check_bad_shift (Value (Parameter x)));

  (* Tagged multiplication can mask an arithmetic-vs-logical shift mistake:
     its other factor is even. Check signed shift behavior separately. *)
  List.iter (fun (word, count, expected) ->
    let shift = {f with fun_args = [];
      fun_body = Cop (Casr, [Cconst_int (word,d); Cconst_int (count,d)], d)} in
    let lowered = Cmm_to_ssa.lower shift in
    Ssa_validate.check lowered;
    require (cmm_eval shift [] = expected && ssa_eval lowered [] = expected)
      "arithmetic shift sign extension/boundary mismatch")
    [-3, 1, -2L; -3, 63, -1L; 3, 63, 0L; -3, 0, -3L];

  let boundary = [0; 1; -1; 2; 3; 4; min_int; min_int + 1; max_int - 1; max_int] in
  let cases = List.concat_map (fun x -> List.concat_map (fun y ->
    List.map (fun z -> x,y,z) boundary) boundary) boundary in
  let rng = Random.State.make [|4142; 2|] in
  let random_int () =
    let high = Random.State.bits rng and low = Random.State.bits rng in
    let n = Int64.logor (Int64.shift_left (Int64.of_int high) 34)
        (Int64.logor (Int64.shift_left (Int64.of_int low) 4)
           (Int64.of_int (Random.State.int rng 16))) in
    Int64.to_int n in
  let cases = cases @ List.init 1000 (fun _ ->
    let x = random_int () in let y = random_int () in x,y,random_int ()) in
  let input = open_out "inputs.txt" in
  List.iter (fun (x,y,z) -> Printf.fprintf input "%d %d %d\n" x y z) cases;
  close_out input;
  require (Sys.command (Filename.quote Sys.argv.(3) ^
    " < inputs.txt > native-results.txt") = 0) "native harness failed";
  let native = open_in "native-results.txt" in
  List.iter (fun (x,y,z) ->
    let expected = int_of_string (input_line native) in
    let values = [tag x; tag y; tag z] in
    let actual = ssa_eval ssa values in
    require (actual = cmm_eval f values && actual = tag expected && untag actual = expected)
      (Printf.sprintf "arithmetic mismatch for (%d + %d) * (%d + %d)" x y y z);
    if (x,y,z) = (2,3,4) || (x,y,z) = (max_int,1,1) || (x,y,z) = (-1,0,2) then
      Printf.printf "native (%d + %d) * (%d + %d) = %d; Cmm = SSA = tagged word %Ld\n"
        x y y z expected actual) cases;
  require (try ignore (input_line native); false with End_of_file -> true)
    "unexpected extra native result";
  close_in native;
  Printf.printf "PASS: stock Cmm equality; deterministic SSA; exact tree reconstruction; right-to-left paths; 9 rejection checks; 4 signed-shift checks; %d tagged Cmm/SSA/native comparisons (1000 boundary triples + 1000 seeded random triples).\n"
    (List.length cases)
