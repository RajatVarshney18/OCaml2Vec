open Ocaml2vec
open Arithmetic_support

let () =
  Cmm_extract.check_environment ();
  let phrases = Cmm_extract.from_file ~source_file:Sys.argv.(1)
      ~output_prefix:Sys.argv.(2) in
  require (Format.asprintf "%a" Cmm_extract.print_phrases phrases = read_file Sys.argv.(4))
    "structured extraction differs from stock ocamlopt -dcmm";
  let f = Cmm_extract.find_function ~symbol:"camlExample__square_sum_267" phrases in
  let ssa = Cmm_to_ssa.lower f in
  Ssa_validate.check ssa;
  let actual = Format.asprintf "%a" Ssa_printer.func ssa in
  require (actual = Format.asprintf "%a" Ssa_printer.func (Cmm_to_ssa.lower f))
    "lowering is nondeterministic";
  let expected = {|define @camlExample__square_sum_267(%x_269 {mach_type: val}, %y_270 {mach_type: val}) -> {mach_type: int} {
entry:
    %t0 {mach_type: int} = Caddi %x_269, %y_270
    %t1 {mach_type: int} = Caddi %t0, -1
    %t2 {mach_type: int} = Casr %t1, 1
    %t3 {mach_type: int} = Caddi %t1, -1
    %t4 {mach_type: int} = Cmuli %t3, %t2
    %t5 {mach_type: int} = Caddi %t4, 1
    ret %t5
}
|} in
  require (actual = expected) "SSA changed: expected one sum calculation and two uses of %t1";
  let binding, definition, body = match f.fun_body with
    | Cmm.Clet (v, rhs, body) -> v, rhs, body
    | _ -> failwith "the source let did not survive into Cmm" in
  require (Backend_var.With_provenance.name binding = "sum") "unexpected local binding";
  require (ssa.symbol = f.fun_name && ssa.debug = f.fun_dbg
           && List.map (fun (p : Ssa.parameter) -> p.binding, p.machine_type)
                ssa.parameters = f.fun_args) "function metadata mismatch";
  let paths = [[0;0]; [0]; [1;0;1]; [1;0;0]; [1;0]; [1]] in
  require (List.map (fun (i : Ssa.instruction) -> i.cmm_path) ssa.entry.instructions = paths)
    "definition/body traversal paths changed";
  (* Check each instruction against the exact original node at its path. *)
  let rec at expr = function
    | [] -> expr
    | index :: rest ->
        let child = match expr with
          | Cmm.Clet (_, rhs, body) when index = 0 || index = 1 ->
              if index = 0 then rhs else body
          | Cop (_, args, _) -> List.nth args index
          | _ -> failwith "invalid trace path" in
        at child rest in
  List.iter (fun (i : Ssa.instruction) ->
    match at f.fun_body i.cmm_path with
    | Cop (op, _, dbg) -> require (i.opcode = op && i.debug = dbg) "opcode/debug trace mismatch"
    | _ -> failwith "an expression constructor became an opcode") ssa.entry.instructions;

  (* Direct Cmm fixtures exercise lexical cases the compiler might otherwise
     simplify away. Expected raw word results are explicit, not tagged inputs. *)
  let d = Debuginfo.none in
  let fresh name = Backend_var.With_provenance.create (Backend_var.create_local name) in
  let var binding = Cmm.Cvar (Backend_var.With_provenance.var binding) in
  let c n = Cmm.Cconst_int (n, d) in
  let add a b = Cmm.Cop (Caddi, [a;b], d) in
  let mul a b = Cmm.Cop (Cmuli, [a;b], d) in
  let a = fresh "local" and b = fresh "local" in
  let x = fst (List.hd f.fun_args) in
  let x_shadow = fresh (Backend_var.With_provenance.name x) in
  let positive_checks = ref 0 in
  let check label expr expected count ty =
    let f = {f with fun_body = expr} in
    let lowered = Cmm_to_ssa.lower f in
    Ssa_validate.check lowered;
    require (ssa_eval lowered [11L;21L] = expected
             && cmm_eval f [11L;21L] = expected
             && List.length lowered.entry.instructions = count
             && lowered.result_type = ty) label;
    incr positive_checks in
  check "constant binding emits no instruction" (Clet (a,c 7,var a)) 7L 0 Cmm.typ_int;
  check "parameter alias preserves Val" (Clet (a,var x,var a)) 11L 0 Cmm.typ_val;
  check "alias chain" (Clet (a,c 3,Clet (b,var a,var b))) 3L 0 Cmm.typ_int;
  check "dependent nested bindings" (Clet (a,c 2,Clet (b,add (var a) (c 3),mul (var a) (var b))))
    10L 2 Cmm.typ_int;
  check "same spelling, distinct local identities" (Clet (a,c 2,Clet (b,c 7,add (var a) (var b))))
    9L 1 Cmm.typ_int;
  check "inner RHS sees outer binding" (Clet (a,c 2,Clet (b,add (var a) (c 3),var b)))
    5L 1 Cmm.typ_int;
  check "inner scope restores outer binding" (Clet (a,c 2,add (var a) (Clet (b,c 7,var b))))
    9L 1 Cmm.typ_int;
  check "shadowed parameter remains distinct" (Clet (x_shadow,c 7,add (var x) (var x_shadow)))
    18L 1 Cmm.typ_int;
  check "parameter shadow initializer uses outer identity" (Clet (x_shadow,add (var x) (c 2),var x_shadow))
    13L 1 Cmm.typ_int;
  check "RHS computed once and reused" (Clet (a,add (var x) (c 1),mul (var a) (var a)))
    144L 2 Cmm.typ_int;
  check "unused RHS still evaluated" (Clet (a,add (var x) (c 1),c 9))
    9L 1 Cmm.typ_int;

  let rejected = ref 0 in
  let bad label expr =
    reject label (fun () -> ignore (Cmm_to_ssa.lower {f with fun_body = expr}));
    incr rejected in
  bad "nonrecursive self-reference" (Clet (a,var a,var a));
  bad "binding does not escape to sibling" (add (var a) (Clet (a,c 1,var a)));
  bad "RHS inner binding does not escape into body" (Clet (a,Clet (b,c 1,var b),var b));
  bad "duplicate active local identity" (Clet (a,c 1,Clet (a,c 2,var a)));
  bad "duplicate parameter identity" (Clet (x,c 1,var x));
  bad "float mutable let remains unsupported" (Clet_mut (a,Cmm.typ_float,c 1,var a));
  bad "assignment to immutable parameter" (Cassign (Backend_var.With_provenance.var x,c 1));
  bad "unsupported unused RHS cannot disappear" (Clet (a,Cop (Cdivi,[c 3;c 1],d),c 9));
  bad "unsupported let body" (Clet (a,c 1,Cop (Cdivi,[var a;c 1],d)));
  (* Check the self-reference diagnostic includes a function, child path and identity. *)
  (try
     ignore (Cmm_to_ssa.lower {f with fun_body = Clet (a,var a,var a)});
     failwith "missing self-reference diagnostic"
   with Cmm_to_ssa.Error message ->
     require (message = f.fun_name ^ ": body.arg0: unbound Cvar " ^
       Backend_var.unique_name (Backend_var.With_provenance.var a)) "incomplete diagnostic");

  (* This relation confirms the local is used twice in Cmm as well as in SSA. *)
  let local_id = Backend_var.With_provenance.var binding in
  let rec count_uses = function
    | Cmm.Cvar v when Backend_var.same v local_id -> 1
    | Cop (_, args, _) -> List.fold_left (fun n e -> n + count_uses e) 0 args
    | _ -> 0 in
  require (count_uses definition = 0 && count_uses body = 2) "unexpected Cmm binding uses";

  let boundary = [0;1;-1;2;3;5;min_int;min_int+1;max_int-1;max_int] in
  let cases = List.concat_map (fun x -> List.map (fun y -> x,y) boundary) boundary in
  let rng = Random.State.make [|4142;3|] in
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
      (Printf.sprintf "square_sum mismatch for %d, %d" x y);
    if (x,y) = (2,3) || (x,y) = (-1,3) || (x,y) = (max_int,1) || (x,y) = (max_int,0) then
      Printf.printf "native square_sum %d %d = %d; Cmm = SSA = tagged word %Ld\n"
        x y expected actual) cases;
  require (try ignore (input_line native); false with End_of_file -> true) "extra native result";
  close_in native;
  Printf.printf "PASS: stock Cmm equality; deterministic SSA; six original operations with shared local result; identity/debug/path checks; %d lexical checks; %d rejection checks; %d tagged Cmm/SSA/native comparisons (100 boundary pairs + 1000 seeded random pairs).\n"
    !positive_checks !rejected (List.length cases)
