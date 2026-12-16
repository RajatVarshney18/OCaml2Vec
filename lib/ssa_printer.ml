let value ppf = function
  | Ssa.Parameter v -> Format.fprintf ppf "%%%s" (Backend_var.unique_name v)
  | Temporary n -> Format.fprintf ppf "%%t%d" n
let operand ppf = function
  | Ssa.Value v -> value ppf v
  | Native_constant (n,_) -> Format.pp_print_string ppf (Nativeint.to_string n)
  | Constant (n, _) -> Format.pp_print_int ppf n
  | Data_symbol (name, _) -> Format.fprintf ppf "&%s" name
  | Symbol (name, _) -> Format.fprintf ppf "@%s" name
(* Explicit machine metadata keeps this notation distinct from future semantic
   annotations. Print the existing compiler machtype; do not infer a new type. *)
let machine_type ppf ty = if ty=Cmm.typ_void then Format.fprintf ppf "{mach_type: void}" else Format.fprintf ppf "{mach_type: %a}" Printcmm.machtype ty
let label ppf n = if n = 0 then Format.fprintf ppf "entry" else Format.fprintf ppf "b%d" n
let block ppf (b : Ssa.block) =
  Format.fprintf ppf "%a:\n" label b.label;
  List.iter (fun (p : Ssa.phi) ->
    Format.fprintf ppf "    %%t%d %a = phi " p.result machine_type p.machine_type;
    List.iteri (fun n (pred, op) ->
      if n > 0 then Format.fprintf ppf ", ";
      Format.fprintf ppf "[%a: %a]" label pred operand op) p.incoming;
    Format.fprintf ppf "\n") b.phis;
  List.iter (fun (i : Ssa.instruction) ->
    (* Capply's result payload is already displayed on the definition and
       checked by validation. Keep other attributes, such as predicates. *)
    let opcode = match i.opcode with
      | Cmm.Capply _ -> Cmm_names.operation i.opcode
      | _ -> Cmm_names.operation_with_attributes i.opcode in
    (match i.result with
     | Some result -> Format.fprintf ppf "    %%t%d %a = %s " result machine_type i.machine_type opcode
     | None -> Format.fprintf ppf "    %s " opcode);
    List.iteri (fun n op ->
      if n > 0 then Format.fprintf ppf ", "; operand ppf op) i.operands;
    Format.fprintf ppf "\n") b.instructions;
  match b.terminator with
  | Raise {opcode;exception_value;target;_} ->
      Format.fprintf ppf "    %s %a" (Cmm_names.operation_with_attributes opcode) operand exception_value;
      (match target with None->Format.fprintf ppf " propagate\n" | Some n->Format.fprintf ppf " handler %a\n" label n)
  | Invoke {call;normal;exceptional;exception_result} ->
      (match call.result with None->Format.fprintf ppf "    " | Some id->Format.fprintf ppf "    %%t%d %a = " id machine_type call.machine_type);
      Format.fprintf ppf "%s %a normal %a exception %%t%d {mach_type: val} %a\n" (Cmm_names.operation call.opcode)
        (Format.pp_print_list ~pp_sep:(fun ppf ()->Format.fprintf ppf ", ") operand) call.operands
        label normal exception_result label exceptional
  | Ret op -> Format.fprintf ppf "    ret %a\n" operand op
  | Br target -> Format.fprintf ppf "    br %a\n" label target
  | Switch {selector; targets; _} ->
      Format.fprintf ppf "    switch %a [" operand selector;
      Array.iteri (fun n target ->
        if n > 0 then Format.fprintf ppf ", ";
        Format.fprintf ppf "%d: %a" n label target) targets;
      Format.fprintf ppf "]\n"
  | Condbr {condition; ifso; ifnot; _} ->
      Format.fprintf ppf "    condbr %a, %a, %a\n" operand condition label ifso label ifnot
let func ppf (f : Ssa.func) =
  Ssa_validate.check f;
  Format.fprintf ppf "define @%s(" f.symbol;
  List.iteri (fun index (p : Ssa.parameter) ->
    if index > 0 then Format.fprintf ppf ", ";
    Format.fprintf ppf "%a %a" value
      (Ssa.Parameter (Backend_var.With_provenance.var p.binding))
      machine_type p.machine_type) f.parameters;
  Format.fprintf ppf ") -> %a {\n" machine_type f.result_type;
  List.iter (block ppf) (Ssa.all_blocks f);
  Format.fprintf ppf "}\n"
