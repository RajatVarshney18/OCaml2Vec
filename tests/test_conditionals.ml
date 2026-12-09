open Ocaml2vec
open Arithmetic_support

(* Stock-Cmm observations, value-producing joins, and worked compute 2 3. *)
let profiles = [
  "main", (1,1,5);
  "01_parameter_branches", (1,1,2);
  "02_constant_branches", (1,1,11);
  "03_mixed_machine_types", (1,1,2);
  "04_else_if", (2,2,9);
  "05_nested_both_branches", (3,3,6);
  "06_branch_local_bindings", (1,1,225);
  "07_bound_conditional", (1,1,25);
  "08_conditional_operands", (2,2,8);
  "09_discarded_conditional", (1,0,5);
  "10_constant_condition", (0,0,5);
  "11_conditional_condition", (2,2,3);
  "12_identical_branches", (1,1,5);
  "13_without_else", (1,0,5);
]

let negative_checks f ssa =
  let count = ref 0 in
  let bad name fn = reject name fn; incr count in
  let check name f = bad name (fun () -> Ssa_validate.check f) in
  let block n = List.find (fun (b : Ssa.block) -> b.label = n) (Ssa.all_blocks ssa) in
  let replace (b : Ssa.block) =
    if b.label = 0 then {ssa with entry = b}
    else {ssa with blocks = List.map (fun (old : Ssa.block) ->
      if old.label = b.label then b else old) ssa.blocks} in
  let merge = block 3 in
  let p = List.hd merge.phis in
  let phi p = replace {merge with phis = [p]} in
  check "missing target" {ssa with entry = {ssa.entry with terminator = Br 900}};
  check "duplicate label" {ssa with blocks = ssa.entry :: ssa.blocks};
  check "unreachable block" {ssa with blocks = ssa.blocks @ [{merge with label = 99}]};
  check "entry predecessor" (replace {(block 1) with terminator = Br 0});
  check "missing phi incoming" (phi {p with incoming = [List.hd p.incoming]});
  check "duplicate phi incoming" (phi {p with incoming = p.incoming @ [List.hd p.incoming]});
  check "wrong phi predecessor" (phi {p with incoming = (0, snd (List.hd p.incoming)) :: List.tl p.incoming});
  check "wrong phi type" (phi {p with machine_type = Cmm.typ_val});
  check "branch definition leaks into opposite edge"
    (phi {p with incoming = List.map (fun (pred, _) -> pred, snd (List.hd p.incoming)) p.incoming});
  check "branch definition does not dominate merge"
    (replace {merge with terminator = Ret (snd (List.hd p.incoming))});
  check "unknown return" (replace {merge with terminator = Ret (Value (Temporary 999))});
  check "duplicate temporary across blocks"
    (replace {(block 2) with instructions = (List.hd (block 1).instructions) :: (block 2).instructions});
  let i = List.hd ssa.entry.instructions in
  check "forward self reference" {ssa with entry = {ssa.entry with
    instructions = [{i with operands = [Value (Temporary (Option.get i.result)); Constant (1,Debuginfo.none)]}]}};
  let parameter = Ssa.Value (Parameter (Backend_var.With_provenance.var (List.hd ssa.parameters).binding)) in
  check "val condition" {ssa with entry = {ssa.entry with terminator =
    Condbr {condition = parameter; ifso = 1; ifnot = 2; debug = Debuginfo.none; cmm_path = []}}};
  let dbg = Debuginfo.none in
  let const n = Cmm.Cconst_int (n, dbg) in
  let unsupported = Cmm.Cop (Cdivi, [const 3; const 1], dbg) in
  List.iter (fun expr -> bad "unsupported branch, even with constant condition" (fun () ->
    ignore (Cmm_to_ssa.lower {f with Cmm.fun_body = expr}))) [
      Cmm.Cifthenelse (const 1, dbg, const 3, dbg, unsupported, dbg);
      Cmm.Cifthenelse (const 0, dbg, unsupported, dbg, const 3, dbg)];
  (* Cmm conditions are untagged truth values: every nonzero word is true.
     This catches accidental comparison with 1 or a tagged boolean test. *)
  List.iter (fun n ->
    let f = {f with Cmm.fun_body = Cifthenelse (const n,dbg,const 7,dbg,const 9,dbg)} in
    let ir = Cmm_to_ssa.lower f in
    Ssa_validate.check ir;
    require (ssa_eval ir [tag 2;tag 3] = Int64.of_int (if n = 0 then 9 else 7))
      "nonzero Cmm truth test failed") [0;1;2;-1];
  Printf.printf "PASS %d CFG rejection checks and 4 raw-condition checks.\n" !count

let () =
  require (Array.length Sys.argv = 6) "expected source, prefix, harness, stock dump, case ID";
  let case = Sys.argv.(5) in
  let expected_ifs, expected_phis, sample = List.assoc case profiles in
  let phrases = Cmm_extract.from_file ~source_file:Sys.argv.(1) ~output_prefix:Sys.argv.(2) in
  require (Format.asprintf "%a" Cmm_extract.print_phrases phrases = read_file Sys.argv.(4))
    "structured Cmm differs from stock compiler";
  let symbol = if case = "main" then "camlExample__choose_267" else "camlExample__compute_267" in
  let f = Cmm_extract.find_function ~symbol phrases in
  let ssa = Cmm_to_ssa.lower f in
  Ssa_validate.check ssa;
  require (Format.asprintf "%a" Ssa_printer.func ssa =
           Format.asprintf "%a" Ssa_printer.func (Cmm_to_ssa.lower f)) "nondeterministic SSA";
  let nodes = Hashtbl.create 64 and ifs = ref 0 and ops = ref 0 in
  let rec visit path expr =
    Hashtbl.add nodes path expr;
    match expr with
    | Cmm.Clet (_, a, b) | Csequence (a, b) -> visit (path @ [0]) a; visit (path @ [1]) b
    | Cifthenelse (condition, _, ifso, _, ifnot, _) ->
        incr ifs; visit (path @ [0]) condition; visit (path @ [1]) ifso; visit (path @ [2]) ifnot
    | Cop (_, args, _) -> incr ops; List.iteri (fun i e -> visit (path @ [i]) e) args
    | Cvar _ | Cconst_int _ | Ctuple [] -> ()
    | e -> failwith ("unexpected Cmm " ^ Cmm_names.expression e) in
  visit [] f.fun_body;
  let blocks = Ssa.all_blocks ssa in
  let phis = List.concat_map (fun (b : Ssa.block) -> b.phis) blocks in
  let instructions = List.concat_map (fun (b : Ssa.block) -> b.instructions) blocks in
  require (!ifs = expected_ifs && List.length phis = expected_phis) "conditional/phi profile changed";
  require (List.length blocks = 1 + 3 * expected_ifs) "incorrect CFG block count";
  require (List.length instructions = !ops) "lost or duplicated Cmm computation";
  let seen = Hashtbl.create 32 in
  List.iter (fun (i : Ssa.instruction) ->
    require (not (Hashtbl.mem seen i.cmm_path)) "duplicated source operation";
    Hashtbl.add seen i.cmm_path ();
    match Hashtbl.find nodes i.cmm_path with
    | Cmm.Cop (op, args, debug) ->
        require (op = i.opcode && debug = i.debug) "operation/predicate/debug mismatch";
        List.iter2 (fun expr operand -> match expr with
          | Cmm.Cconst_int (n,dbg) -> require (operand = Ssa.Constant (n,dbg)) "literal/debug mismatch"
          | _ -> ()) args i.operands
    | _ -> failwith "instruction path does not point to Cop") instructions;
  let branch_paths = ref [] in
  List.iter (fun (b : Ssa.block) -> match b.terminator with
    | Condbr {ifso; ifnot; debug; cmm_path; _} ->
        branch_paths := cmm_path :: !branch_paths;
        (match Hashtbl.find nodes cmm_path with
         | Cmm.Cifthenelse (_, then_dbg, _, else_dbg, _, dbg) ->
             let block label = List.find (fun (b : Ssa.block) -> b.label = label) blocks in
             require (debug = dbg && (block ifso).debug = then_dbg && (block ifnot).debug = else_dbg)
               "conditional debug trace mismatch"
         | _ -> failwith "branch path does not point to Cifthenelse")
    | _ -> ()) blocks;
  require (List.length !branch_paths = !ifs &&
    List.length (List.sort_uniq compare !branch_paths) = !ifs) "missing/duplicate branch";
  List.iter (fun (p : Ssa.phi) -> match Hashtbl.find nodes p.cmm_path with
    | Cmm.Cifthenelse (_,_,_,_,_,dbg) -> require (p.debug = dbg) "phi debug mismatch"
    | _ -> failwith "phi path does not point to Cifthenelse") phis;
  if case = "03_mixed_machine_types" then
    require (ssa.result_type = Cmm.typ_val && (List.hd phis).machine_type = Cmm.typ_val)
      "mixed Int/Val join must be Val";
  require (ssa_eval ssa [tag 2;tag 3] = tag sample) "worked source example mismatch";
  if case = "main" then negative_checks f ssa;
  let boundary = [0;1;-1;2;3;5;min_int;min_int+1;max_int-1;max_int] in
  let pairs = List.concat_map (fun x -> List.map (fun y -> x,y) boundary) boundary in
  let rng = Random.State.make [|4142;4|] in
  let random_int () =
    let high = Random.State.bits rng and low = Random.State.bits rng in
    Int64.to_int (Int64.logor (Int64.shift_left (Int64.of_int high) 34)
      (Int64.logor (Int64.shift_left (Int64.of_int low) 4)
         (Int64.of_int (Random.State.int rng 16)))) in
  let pairs = pairs @ List.init 1000 (fun _ -> let x = random_int () in x,random_int ()) in
  let input = open_out "inputs.txt" in
  List.iter (fun (x,y) -> Printf.fprintf input "%d %d\n" x y) pairs; close_out input;
  require (Sys.command (Filename.quote Sys.argv.(3) ^ " < inputs.txt > native-results.txt") = 0)
    "native harness failed";
  let native = open_in "native-results.txt" and edges = Hashtbl.create 16 in
  List.iter (fun (x,y) ->
    let expected = int_of_string (input_line native) and values = [tag x;tag y] in
    let cmm_trace = ref [] and ssa_trace = ref [] in
    let callbacks trace =
      (fun path -> trace := (path,None) :: !trace),
      (fun path taken -> trace := (path,Some taken) :: !trace) in
    let on_operation, on_branch = callbacks cmm_trace in
    let cmm = cmm_eval ~on_operation ~on_branch f values in
    let on_operation, branch = callbacks ssa_trace in
    let on_branch path taken = Hashtbl.replace edges (path,taken) (); branch path taken in
    let actual = ssa_eval ~on_operation ~on_branch ssa values in
    require (actual = cmm && actual = tag expected && untag actual = expected)
      (Printf.sprintf "%s result mismatch at %d, %d" case x y);
    require (!cmm_trace = !ssa_trace) "executed computation/branch order mismatch";
    if (x,y) = (2,3) then
      Printf.printf "%s: native result (2,3) = %d; tagged Cmm = SSA = %Ld\n" case expected actual) pairs;
  require (try ignore (input_line native); false with End_of_file -> true) "extra native result";
  close_in native;
  List.iter (fun path -> List.iter (fun taken ->
    require (Hashtbl.mem edges (path,taken)) "a conditional edge was never exercised") [false;true]) !branch_paths;
  Printf.printf "PASS %s: %d Cifthenelse, %d blocks, %d phi, %d operations; stock Cmm equality, deterministic SSA, complete operation/predicate/debug trace, both edges of every branch; %d native/Cmm/SSA results and execution traces.\n"
    case !ifs (List.length blocks) (List.length phis) !ops (List.length pairs)
