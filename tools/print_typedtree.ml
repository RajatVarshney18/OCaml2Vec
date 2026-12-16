(* Human inspection of .cmt only. No mapping of source types onto SSA. *)
let rec expression indent (e : Typedtree.expression) =
  let pad = String.make indent ' ' in
  let line name = Format.printf "%s%s : %a@." pad name Printtyp.type_expr e.exp_type in
  match e.exp_desc with
  | Texp_ident (path, _, _) -> line ("Texp_ident " ^ Path.name path)
  | Texp_constant (Asttypes.Const_int n) -> line (Printf.sprintf "Texp_constant %d" n)
  | Texp_let (flag, bindings, body) ->
      line (match flag with Asttypes.Nonrecursive -> "Texp_let Nonrecursive" | Recursive -> "Texp_let Recursive");
      List.iter (fun (b : Typedtree.value_binding) ->
        pattern (indent + 2) b.vb_pat;
        expression (indent + 4) b.vb_expr) bindings;
      Format.printf "%s  body:@." pad;
      expression (indent + 4) body
  | Texp_function { param; cases; _ } ->
      line ("Texp_function parameter " ^ Ident.unique_name param);
      List.iter (fun (c : Typedtree.value Typedtree.case) ->
        pattern (indent + 2) c.c_lhs;
        Option.iter (expression (indent + 2)) c.c_guard;
        expression (indent + 2) c.c_rhs) cases
  | Texp_match (scrutinee, cases, _) ->
      line "Texp_match";
      expression (indent+2) scrutinee;
      List.iter (fun (c:Typedtree.computation Typedtree.case) ->
        computation_pattern (indent+2) c.c_lhs;
        Option.iter (expression (indent+2)) c.c_guard;
        expression (indent+2) c.c_rhs) cases
  | Texp_try (body,cases) ->
      line "Texp_try"; expression (indent+2) body;
      List.iter(fun (c:Typedtree.value Typedtree.case)->pattern (indent+2) c.c_lhs;
        Option.iter(expression (indent+2)) c.c_guard;expression (indent+2) c.c_rhs) cases
  | Texp_sequence (first, second) ->
      line "Texp_sequence"; expression (indent+2) first; expression (indent+2) second
  | Texp_ifthenelse (condition, ifso, ifnot) ->
      line "Texp_ifthenelse";
      expression (indent + 2) condition;
      expression (indent + 2) ifso;
      Option.iter (expression (indent + 2)) ifnot
  | Texp_construct (_, constructor, args) ->
      line ("Texp_construct " ^ constructor.Types.cstr_name);
      List.iter (expression (indent+2)) args
  | Texp_record {fields; extended_expression; _} ->
      line "Texp_record";
      Option.iter (expression (indent+2)) extended_expression;
      Array.iter (fun (label,definition) ->
        Format.printf "%s  field %s (position %d):@." pad label.Types.lbl_name label.lbl_pos;
        match definition with
        | Typedtree.Kept _ -> Format.printf "%s    Kept@." pad
        | Overridden (_,e) -> expression (indent+4) e) fields
  | Texp_field (record,_,label) ->
      line ("Texp_field " ^ label.Types.lbl_name);
      expression (indent+2) record
  | Texp_while (condition,body) ->
      line "Texp_while"; expression (indent+2) condition; expression (indent+2) body
  | Texp_for (id,_,lo,hi,direction,body) ->
      line ("Texp_for " ^ Ident.unique_name id ^
        (match direction with Upto -> " to" | Downto -> " downto"));
      List.iter (expression (indent+2)) [lo;hi;body]
  | Texp_array fields -> line "Texp_array"; List.iter (expression (indent+2)) fields
  | Texp_tuple fields -> line "Texp_tuple"; List.iter (expression (indent + 2)) fields
  | Texp_apply (fn, args) ->
      line "Texp_apply";
      expression (indent + 2) fn;
      List.iter (fun (_, arg) -> Option.iter (expression (indent + 2)) arg) args
  | _ -> failwith "Typedtree inspector: expression outside the supported arithmetic subset"
and computation_pattern indent (p : Typedtree.computation Typedtree.general_pattern) =
  match p.pat_desc with
  | Tpat_value p -> pattern indent (p :> Typedtree.pattern)
  | Tpat_or (left,right,_) ->
      Format.printf "%sTpat_or@." (String.make indent ' ');
      computation_pattern (indent+2) left; computation_pattern (indent+2) right
  | Tpat_exception _ -> failwith "Typedtree inspector: exception pattern unsupported"
and pattern indent (p : Typedtree.pattern) =
  match p.pat_desc with
  | Tpat_construct (_, constructor, args, _) ->
      Format.printf "%sTpat_construct %s@." (String.make indent ' ') constructor.Types.cstr_name;
      List.iter (pattern (indent+2)) args
  | Tpat_record (fields,_) ->
      Format.printf "%sTpat_record@." (String.make indent ' ');
      List.iter (fun (_,label,p) ->
        Format.printf "%s  field %s:@." (String.make indent ' ') label.Types.lbl_name;
        pattern (indent+4) p) fields
  | Tpat_tuple fields -> Format.printf "%sTpat_tuple@." (String.make indent ' '); List.iter (pattern (indent + 2)) fields
  | Tpat_constant (Asttypes.Const_int n) -> Format.printf "%sTpat_constant %d@." (String.make indent ' ') n
  | Tpat_or (left,right,_) ->
      Format.printf "%sTpat_or@." (String.make indent ' ');
      pattern (indent+2) left; pattern (indent+2) right
  | Tpat_any -> Format.printf "%sTpat_any : %a@."
      (String.make indent ' ') Printtyp.type_expr p.pat_type
  | Tpat_alias (inner, id, _) ->
      Format.printf "%sTpat_alias %s : %a@."
        (String.make indent ' ') (Ident.unique_name id) Printtyp.type_expr p.pat_type;
      pattern (indent + 2) inner
  | Tpat_var (id, _) -> Format.printf "%sTpat_var %s : %a@."
      (String.make indent ' ') (Ident.unique_name id) Printtyp.type_expr p.pat_type
  | _ -> failwith "Typedtree inspector: pattern outside the supported arithmetic subset"

let rec inspect_module (m:Typedtree.module_expr) =
  match m.mod_desc with
  | Tmod_constraint (inner, signature, _, _) ->
      Format.printf "  public %a@." Printtyp.modtype signature;
      inspect_module inner
  | Tmod_structure body -> inspect_structure body
  | _ -> failwith "Unsupported module expression"
and inspect_structure (structure:Typedtree.structure) =
  List.iter (fun (item:Typedtree.structure_item) ->
    match item.str_desc with
    | Tstr_module binding ->
        Format.printf "Tstr_module %s@." (Option.value ~default:"_" binding.mb_name.txt);
        inspect_module binding.mb_expr;
        Format.printf "End module@."
    | Tstr_type (_,decls) -> List.iter (fun (d:Typedtree.type_declaration) ->
        Format.printf "Tstr_type %a@." (Printtyp.type_declaration d.typ_id) d.typ_type) decls
    | Tstr_exception e -> Format.printf "Tstr_exception %s@." e.tyexn_constructor.ext_name.txt
    | Tstr_value (flag,bindings) ->
        Format.printf "Tstr_value %s@." (match flag with Asttypes.Nonrecursive -> "Nonrecursive" | Recursive -> "Recursive");
        List.iter (fun (b:Typedtree.value_binding) -> pattern 2 b.vb_pat; expression 4 b.vb_expr) bindings
    | _ -> failwith "Typedtree inspector: unsupported structure item") structure.str_items

let () =
  if Array.length Sys.argv <> 2 then begin
    prerr_endline "Usage: print_typedtree FILE.cmt"; exit 2
  end;
  try
    let cmt = Cmt_format.read_cmt Sys.argv.(1) in
    Format.printf "Typedtree module %s (inspection only)@." cmt.cmt_modname;
    match cmt.cmt_annots with
    | Implementation structure -> inspect_structure structure
    | _ -> failwith "Typedtree inspector requires an implementation .cmt"
  with exn -> Location.report_exception Format.err_formatter exn; exit 1
