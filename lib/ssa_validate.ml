exception Error of string
let fail message = raise (Error message)
module Labels = Set.Make (Int)

let check (f : Ssa.func) =
  let scalar ty = ty = Cmm.typ_int || ty = Cmm.typ_val in
  let parameters = List.fold_left (fun env (p : Ssa.parameter) ->
    let v = Backend_var.With_provenance.var p.binding in
    if Backend_var.Map.mem v env then fail "duplicate parameter identity";
    if not (scalar p.machine_type) then fail "unsupported parameter machine type";
    Backend_var.Map.add v p.machine_type env) Backend_var.Map.empty f.parameters in
  let blocks = Ssa.all_blocks f in
  let table = Hashtbl.create 16 and predecessors = Hashtbl.create 16 in
  if f.entry.label <> 0 then fail "entry must have label 0";
  List.iter (fun (b : Ssa.block) ->
    if b.label < 0 || Hashtbl.mem table b.label then fail "invalid or duplicate block label";
    Hashtbl.add table b.label b;
    Hashtbl.add predecessors b.label Labels.empty) blocks;
  List.iter (fun (b : Ssa.block) -> List.iter (fun target ->
    if not (Hashtbl.mem table target) then fail "unknown branch target";
    Hashtbl.replace predecessors target
      (Labels.add b.label (Hashtbl.find predecessors target)))
      (Ssa.successors b.terminator)) blocks;
  if not (Labels.is_empty (Hashtbl.find predecessors 0)) then fail "entry has a predecessor";
  let rec reachable seen label =
    if Labels.mem label seen then seen else
    List.fold_left reachable (Labels.add label seen)
      (Ssa.successors (Hashtbl.find table label).terminator) in
  let all = reachable Labels.empty 0 in
  if Labels.cardinal all <> List.length blocks then fail "unreachable block";
  (* Validation needs dominance, but lowering needs no dominance-frontier SSA
     reconstruction: each structured Cifthenelse supplies its own merge. *)
  let dom = Hashtbl.create 16 in
  List.iter (fun (b : Ssa.block) ->
    Hashtbl.add dom b.label (if b.label = 0 then Labels.singleton 0 else all)) blocks;
  let changed = ref true in
  while !changed do
    changed := false;
    List.iter (fun (b : Ssa.block) -> if b.label <> 0 then begin
      let common = Labels.fold (fun pred acc -> Labels.inter acc (Hashtbl.find dom pred))
          (Hashtbl.find predecessors b.label) all in
      let next = Labels.add b.label common in
      if not (Labels.equal next (Hashtbl.find dom b.label)) then begin
        changed := true; Hashtbl.replace dom b.label next
      end
    end) blocks
  done;
  (* Definitions carry a block and an instruction position. Phi definitions
     are at block entry (-1); incoming uses occur at predecessor exit. Call
     outcomes are at their private successor entry (-2), never at the call's
     own block: this makes use on the wrong outcome fail dominance. *)
  let definitions = Hashtbl.create 32 in
  let define label position result ty =
    if result < 0 || Hashtbl.mem definitions result then
      fail "invalid or duplicate temporary definition";
    if not (scalar ty || ty = Cmm.typ_addr) then fail "unsupported temporary machine type";
    Hashtbl.add definitions result (label, position, ty) in
  List.iter (fun (b : Ssa.block) ->
    List.iter (fun (p : Ssa.phi) -> define b.label (-1) p.result p.machine_type) b.phis;
    List.iteri (fun n (i : Ssa.instruction) -> match i.result with
      | Some result -> define b.label n result i.machine_type
      | None -> if i.machine_type <> Cmm.typ_void then fail "missing result on value instruction")
      b.instructions;
    match b.terminator with
    | Invoke {call;normal;exceptional;exception_result} ->
        if normal=exceptional then fail "call outcomes require distinct blocks";
        List.iter (fun target -> if not(Labels.equal (Hashtbl.find predecessors target) (Labels.singleton b.label)) then
          fail "call outcome block must have a private predecessor") [normal;exceptional];
        Option.iter (fun result -> define normal (-2) result call.machine_type) call.result;
        define exceptional (-2) exception_result Cmm.typ_val
    | _ -> ()) blocks;
  let operand_type label position = function
    | Ssa.Symbol _ -> fail "symbol used as a scalar value"
    | Ssa.Data_symbol _ -> Cmm.typ_int
    | Ssa.Native_constant _ -> Cmm.typ_int
    | Ssa.Constant _ -> Cmm.typ_int
    | Value (Parameter v) -> (match Backend_var.Map.find_opt v parameters with
        | Some ty -> ty | None -> fail "unknown parameter")
    | Value (Temporary id) ->
        match Hashtbl.find_opt definitions id with
        | None -> fail "unknown temporary"
        | Some (block, index, ty) ->
            if block = label then begin
              if index >= position then fail "temporary used before definition"
            end else if not (Labels.mem block (Hashtbl.find dom label)) then
              fail "temporary definition does not dominate use";
            ty in
  List.iter (fun (b : Ssa.block) ->
    List.iter (fun (p : Ssa.phi) ->
      let labels = List.map fst p.incoming in
      let actual = Labels.of_list labels in
      if labels = [] || Labels.cardinal actual <> List.length labels ||
         not (Labels.equal actual (Hashtbl.find predecessors b.label)) then
        fail "phi must have one incoming value per predecessor";
      let types = List.map (fun (pred, op) -> operand_type pred max_int op) p.incoming in
      let joined = List.fold_left (fun acc ty -> match Cmm_subset.join acc ty with
        | Ok joined -> joined | Error message -> fail message) (List.hd types) (List.tl types) in
      if p.machine_type <> joined then fail "phi machine type is not the incoming join") b.phis;
    let check_instruction n (i : Ssa.instruction) =
      let expected = match Cmm_subset.check_operands i.opcode i.operands with
        | Ok ty -> ty | Error message -> fail message in
      let values = match i.opcode, i.operands with
        | Cmm.Capply _, Ssa.Symbol _ :: args -> args
        | Cmm.Calloc, fields -> List.filter (function Ssa.Symbol _ -> false | _ -> true) fields
        | _ -> i.operands in
      let types = List.map (operand_type b.label n) values in
      let data_address = match i.operands with Ssa.Data_symbol _ :: _ -> true | _ -> false in
      let valid = match i.opcode, types with
        | Cmm.Cload ((Word_val | Word_int | Byte_unsigned),_), [address] -> address = Cmm.typ_val || address = Cmm.typ_addr || data_address
        | Cstore ((Word_val | Word_int), _), [address; value] ->
            (address = Cmm.typ_val || address = Cmm.typ_addr || data_address) && scalar value
        | Cadda, [base; offset] -> (base = Cmm.typ_val || base = Cmm.typ_addr || data_address) && offset = Cmm.typ_int
        | _ -> List.for_all scalar types in
      if not valid then fail "operation operand machine type mismatch";
      if i.machine_type <> expected then fail "operation result machine type mismatch";
      if Option.is_some i.result = (expected=Cmm.typ_void) then fail "operation result presence mismatch" in
    List.iteri check_instruction b.instructions;
    match b.terminator with
    | Ret op -> if operand_type b.label max_int op <> f.result_type then
        fail "return machine type mismatch"
    | Raise {opcode;exception_value;_} ->
        (match opcode with Cmm.Craise _ -> () | _ -> fail "raise terminator requires Craise");
        if not(scalar(operand_type b.label max_int exception_value)) then fail "invalid exception value"
    | Invoke {call;_} ->
        (match call.opcode with Cmm.Capply _ | Ccheckbound -> () | _ -> fail "expected protected Capply or Ccheckbound");
        check_instruction max_int call
    | Br _ -> ()
    | Switch {selector; targets; _} ->
        if Array.length targets = 0 then fail "empty switch target table";
        if operand_type b.label max_int selector <> Cmm.typ_int then
          fail "switch selector requires machine int"
    | Condbr {condition; _} ->
        if operand_type b.label max_int condition <> Cmm.typ_int then
          fail "condition requires machine type int") blocks
