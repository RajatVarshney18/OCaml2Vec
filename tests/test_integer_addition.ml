open Ocaml2vec
open Arithmetic_support

let () =
  Cmm_extract.check_environment ();
  let phrases = Cmm_extract.from_file ~source_file:Sys.argv.(1)
      ~output_prefix:Sys.argv.(2) in
  require (Format.asprintf "%a" Cmm_extract.print_phrases phrases = read_file Sys.argv.(4))
    "structured extraction differs from stock ocamlopt -dcmm";
  let f = Cmm_extract.find_function ~symbol:"camlExample__add_267" phrases in
  let ssa = Cmm_to_ssa.lower f in
  Ssa_validate.check ssa;
  let rendered = Format.asprintf "%a" Ssa_printer.func ssa in
  require (rendered = Format.asprintf "%a" Ssa_printer.func (Cmm_to_ssa.lower f))
    "lowering is nondeterministic";
  let i0, i1 = match ssa.entry.instructions with
    | [a; b] -> a, b | _ -> failwith "expected exactly two instructions" in
  require (i0.opcode = Cmm.Caddi && i1.opcode = Cmm.Caddi
           && i0.cmm_path = [0] && i1.cmm_path = []
           && i0.result = Some 0 && i1.result = Some 1)
    "opcode, tree path or deterministic ID mismatch";
  let x, y = match f.fun_args with
    | [(x, _); (y, _)] -> Backend_var.With_provenance.var x, Backend_var.With_provenance.var y
    | _ -> failwith "expected two parameters" in
  require (match i0.operands, i1.operands, ssa.entry.terminator with
    | [Value (Parameter a); Value (Parameter b)],
      [Value (Temporary 0); Constant (-1, _)], Ret (Value (Temporary 1)) ->
        Backend_var.same a x && Backend_var.same b y
    | _ -> false) "operand identities, constant or return mismatch";

  let bad_body body = ignore (Cmm_to_ssa.lower {f with fun_body = body}) in
  let d = Debuginfo.none in
  reject "duplicate Clet identity" (fun () -> bad_body (Clet (fst (List.hd f.fun_args), Cconst_int (0,d), f.fun_body)));
  reject "Cdivi" (fun () -> bad_body (Cop (Cdivi, [Cvar x; Cvar y], d)));
  reject "Capply payload" (fun () -> bad_body (Cop (Capply Cmm.typ_val, [], d)));
  reject "Caddi arity" (fun () -> bad_body (Cop (Caddi, [Cvar x], d)));
  reject "unbound Cvar" (fun () -> bad_body (Cvar (Backend_var.create_local "x")));
  reject "float constant" (fun () -> bad_body (Cconst_float (0., d)));
  let validate instructions terminator =
    Ssa_validate.check {ssa with entry = { ssa.entry with instructions; terminator }} in
  reject "duplicate definition" (fun () -> validate [i0; i0; i1] ssa.entry.terminator);
  reject "forward reference" (fun () -> validate [i1; i0] ssa.entry.terminator);
  reject "unknown return" (fun () -> validate [i0; i1] (Ret (Value (Temporary 99))));
  reject "wrong result type" (fun () -> validate [{i0 with machine_type = Cmm.typ_val}; i1] ssa.entry.terminator);
  reject "wrong return type" (fun () -> Ssa_validate.check {ssa with result_type = Cmm.typ_val});
  reject "wrong arity" (fun () -> validate [{i0 with operands = []}; i1] ssa.entry.terminator);
  reject "unsupported SSA opcode" (fun () -> validate [{i0 with opcode = Cmm.Cdivi}; i1] ssa.entry.terminator);
  reject "duplicate parameter" (fun () -> Ssa_validate.check {ssa with parameters = List.hd ssa.parameters :: ssa.parameters});
  reject "unknown parameter" (fun () -> validate
    [{i0 with operands = [Value (Parameter (Backend_var.create_local "x")); Constant (1,d)]}; i1]
    ssa.entry.terminator);

  (* Same spelling, distinct compiler identities: never key the environment by name. *)
  let a = Backend_var.create_local "same" and b = Backend_var.create_local "same" in
  let identity_case = {f with fun_args =
    [Backend_var.With_provenance.create a, Cmm.typ_val;
     Backend_var.With_provenance.create b, Cmm.typ_val]; fun_body = Cvar b} in
  require (ssa_eval (Cmm_to_ssa.lower identity_case) [11L; 21L] = 21L)
    "parameter identities collapsed by spelling";

  let boundary = [0; 1; -1; 5; 10; -5; min_int; min_int + 1; max_int - 1; max_int] in
  let cases = List.concat_map (fun x -> List.map (fun y -> x,y) boundary) boundary in
  let rng = Random.State.make [|4142; 1|] in
  let random_int () =
    let n = Int64.logor (Int64.shift_left (Int64.of_int (Random.State.bits rng)) 34)
        (Int64.logor (Int64.shift_left (Int64.of_int (Random.State.bits rng)) 4)
           (Int64.of_int (Random.State.int rng 16))) in
    Int64.to_int n in
  let cases = cases @ List.init 1000 (fun _ -> let x = random_int () in x, random_int ()) in
  let input = open_out "inputs.txt" in
  List.iter (fun (x,y) -> Printf.fprintf input "%d %d\n" x y) cases;
  close_out input;
  let command = Filename.quote Sys.argv.(3) ^ " < inputs.txt > native-results.txt" in
  require (Sys.command command = 0) "native harness failed";
  let native = open_in "native-results.txt" in
  List.iter (fun (x,y) ->
    let expected = int_of_string (input_line native) in
    let values = [tag x; tag y] in
    let cmm = cmm_eval f values and actual = ssa_eval ssa values in
    require (actual = cmm && actual = tag expected && untag actual = expected)
      (Printf.sprintf "arithmetic mismatch for %d + %d" x y);
    if (x = 5 && y = 10) || (x = max_int && y = 1) || (x = min_int && y = -1) then
      Printf.printf "native %d + %d = %d; Cmm = SSA = tagged word %Ld\n"
        x y expected actual) cases;
  require (try ignore (input_line native); false with End_of_file -> true)
    "unexpected extra native result";
  close_in native;
  require (ssa_eval ssa [11L;21L] = 31L) "5 + 10 tagging example failed";
  Printf.printf "PASS: stock Cmm equality; deterministic SSA; identities/opcodes/trace; 15 rejection checks; %d tagged Cmm/SSA/native comparisons (100 boundary pairs + 1000 seeded random pairs).\n" (List.length cases)
