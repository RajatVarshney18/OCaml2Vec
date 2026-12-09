open Ocaml2vec
open Arithmetic_support

(* Frozen observations from the stock 4.14.2 Cmm, plus independently worked
   source results for compute 2 3. Counts include unused computations. *)
let profiles = [
  "01_constant_binding", (0,0,0,2,12);
  "02_parameter_alias", (0,0,0,0,2);
  "03_alias_chain", (1,0,0,6,25);
  "04_chained_bindings", (2,0,0,8,30);
  "05_parameter_shadowing", (1,0,0,6,25);
  "06_local_shadowing", (2,0,0,10,628);
  "07_nested_rhs", (2,0,0,8,50);
  "08_scope_restoration", (3,0,0,12,230);
  "09_simultaneous_bindings", (2,0,0,14,61);
  "10_simultaneous_shadowing", (1,0,0,6,10);
  "11_unused_binding", (1,0,0,6,5);
  "12_wildcard_binding", (0,2,1,6,5);
  "13_type_annotation", (1,0,0,6,25);
  "14_alias_pattern", (1,0,0,6,25);
]

let () =
  require (Array.length Sys.argv = 6) "expected source, prefix, harness, stock dump, case ID";
  let case = Sys.argv.(5) in
  let expected_lets, expected_sequences, expected_voids, expected_ops, sample =
    List.assoc case profiles in
  let phrases = Cmm_extract.from_file ~source_file:Sys.argv.(1) ~output_prefix:Sys.argv.(2) in
  require (Format.asprintf "%a" Cmm_extract.print_phrases phrases = read_file Sys.argv.(4))
    "structured Cmm differs from stock compiler";
  let f = Cmm_extract.find_function ~symbol:"camlExample__compute_267" phrases in
  let ssa = Cmm_to_ssa.lower f in
  Ssa_validate.check ssa;
  require (Format.asprintf "%a" Ssa_printer.func ssa =
           Format.asprintf "%a" Ssa_printer.func (Cmm_to_ssa.lower f)) "nondeterministic SSA";
  let lets = ref 0 and sequences = ref 0 and voids = ref 0 in
  let nodes = Hashtbl.create 32 in
  let rec visit path expr =
    Hashtbl.add nodes path expr;
    match expr with
    | Cmm.Clet (_, definition, body) ->
        incr lets; visit (path @ [0]) definition; visit (path @ [1]) body
    | Csequence (first, second) ->
        incr sequences; visit (path @ [0]) first; visit (path @ [1]) second
    | Ctuple [] -> incr voids
    | Cop (_, args, _) -> List.iteri (fun i e -> visit (path @ [i]) e) args
    | Cvar _ | Cconst_int _ -> ()
    | e -> failwith ("unexpected source Cmm: " ^ Cmm_names.expression e) in
  visit [] f.fun_body;
  require ((!lets,!sequences,!voids) = (expected_lets,expected_sequences,expected_voids))
    "stock Cmm binding/sequence/void profile changed";
  require (List.length ssa.entry.instructions = expected_ops) "missing or duplicated computation";
  let seen = Hashtbl.create 16 in
  List.iteri (fun n (i : Ssa.instruction) ->
    require (i.result = Some n && not (Hashtbl.mem seen i.cmm_path)) "duplicate/noncanonical definition";
    Hashtbl.add seen i.cmm_path ();
    match Hashtbl.find nodes i.cmm_path with
    | Cmm.Cop (op, args, dbg) ->
        require (op = i.opcode && dbg = i.debug) "opcode/debug trace mismatch";
        List.iter2 (fun source operand -> match source with
          | Cmm.Cconst_int (value, debug) ->
              require (operand = Ssa.Constant (value,debug)) "literal/debug mismatch"
          | _ -> ()) args i.operands
    | _ -> failwith "instruction does not correspond to a Cop") ssa.entry.instructions;
  Hashtbl.iter (fun path expr -> match expr with
    | Cmm.Cop _ -> require (Hashtbl.mem seen path) "a Cmm computation disappeared"
    | _ -> ()) nodes;
  require (ssa_eval ssa [tag 2;tag 3] = tag sample) "worked source example mismatch";
  if case = "02_parameter_alias" then begin
    require (ssa.result_type = Cmm.typ_val) "parameter alias lost its machine type";
    match ssa.entry.terminator with
    | Ret (Value (Parameter v)) ->
        require (Backend_var.same v (Backend_var.With_provenance.var (fst (List.hd f.fun_args))))
          "wrong parameter returned"
    | _ -> failwith "alias should return its original parameter"
  end;
  if case = "11_unused_binding" || case = "12_wildcard_binding" then
    require (List.map (fun (i : Ssa.instruction) -> i.opcode) ssa.entry.instructions =
             Cmm.[Casr; Caddi; Cmuli; Caddi; Caddi; Caddi])
      "discarded product must precede the returned sum";

  let boundary = [0;1;-1;2;3;5;min_int;min_int+1;max_int-1;max_int] in
  let cases = List.concat_map (fun x -> List.map (fun y -> x,y) boundary) boundary in
  let rng = Random.State.make [|4142; int_of_string (String.sub case 0 2); 3|] in
  let random_int () =
    let high = Random.State.bits rng and low = Random.State.bits rng in
    Int64.to_int (Int64.logor (Int64.shift_left (Int64.of_int high) 34)
      (Int64.logor (Int64.shift_left (Int64.of_int low) 4)
         (Int64.of_int (Random.State.int rng 16)))) in
  let cases = cases @ List.init 1000 (fun _ -> let x = random_int () in x,random_int ()) in
  let input = open_out "inputs.txt" in
  List.iter (fun (x,y) -> Printf.fprintf input "%d %d\n" x y) cases;
  close_out input;
  require (Sys.command (Filename.quote Sys.argv.(3) ^ " < inputs.txt > native-results.txt") = 0)
    "native harness failed";
  let native = open_in "native-results.txt" in
  List.iter (fun (x,y) ->
    let expected = int_of_string (input_line native) in
    let values = [tag x;tag y] in
    let actual = ssa_eval ssa values in
    require (actual = cmm_eval f values && actual = tag expected && untag actual = expected)
      (Printf.sprintf "%s mismatch at %d, %d" case x y);
    if (x,y) = (2,3) then
      Printf.printf "%s: native compute 2 3 = %d; tagged Cmm = SSA = %Ld\n" case expected actual) cases;
  require (try ignore (input_line native); false with End_of_file -> true) "extra native result";
  close_in native;
  Printf.printf "PASS %s: %d Clet, %d Csequence, %d discarded void, %d SSA instructions; stock Cmm equality, deterministic SSA, complete operation trace; %d native/Cmm/SSA comparisons.\n"
    case !lets !sequences !voids expected_ops (List.length cases)
