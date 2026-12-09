(* Inspection only: display constructor names and original identities directly
   from structured Cmm. Nonselected phrases remain visible in compiler syntax. *)
open Ocaml2vec
let rec expression indent path expr =
  let line fmt = Format.printf ("%s%s: " ^^ fmt ^^ "@.")
      (String.make indent ' ') (Cmm_names.path path) in
  match expr with
  | Cmm.Cvar v -> line "Cvar %a" Backend_var.print v
  | Cconst_natint (n,_) -> line "Cconst_natint %sn" (Nativeint.to_string n)
  | Cconst_int (n, _) -> line "Cconst_int %d" n
  | Ctuple [] -> line "Ctuple [] (void)"
  | Csequence (first, second) ->
      line "Csequence (arg0 = discarded first, arg1 = second)";
      expression (indent + 2) (path @ [0]) first;
      expression (indent + 2) (path @ [1]) second
  | Clet_mut(binding,ty,definition,body) ->
      line "Clet_mut %a: %a" Backend_var.With_provenance.print binding Printcmm.machtype ty;
      expression (indent+2) (path@[0]) definition; expression (indent+2) (path@[1]) body
  | Cassign(v,rhs) -> line "Cassign %a" Backend_var.print v; expression (indent+2) (path@[0]) rhs
  | Clet (binding, definition, body) ->
      line "Clet %a (arg0 = definition, arg1 = body)"
        Backend_var.With_provenance.print binding;
      expression (indent + 2) (path @ [0]) definition;
      expression (indent + 2) (path @ [1]) body
  | Ccatch (Nonrecursive, [(id, params, handler, _)], body) ->
      line "Ccatch Nonrecursive handler %d (arg0 = body, arg1 = handler)" id;
      List.iter (fun (v,ty) -> line "handler parameter %a: %a" Backend_var.With_provenance.print v Printcmm.machtype ty) params;
      expression (indent + 2) (path @ [0]) body;
      expression (indent + 2) (path @ [1]) handler
  | Cexit (id, args) -> line "Cexit %d" id;
      List.iteri (fun n e -> expression (indent+2) (path@[n]) e) args
  | Cswitch (selector,index,cases,_) ->
      line "Cswitch index=[%s] (arg0 = selector, argN+1 = case N)"
        (String.concat "; " (List.map string_of_int (Array.to_list index)));
      expression (indent+2) (path@[0]) selector;
      Array.iteri (fun n (body,_) -> expression (indent+2) (path@[n+1]) body) cases
  | Cifthenelse (condition, _, ifso, _, ifnot, dbg) ->
      line "Cifthenelse (arg0 = condition, arg1 = then, arg2 = else) %a"
        Debuginfo.print_compact dbg;
      expression (indent + 2) (path @ [0]) condition;
      expression (indent + 2) (path @ [1]) ifso;
      expression (indent + 2) (path @ [2]) ifnot
  | Cop (op, args, dbg) ->
      line "Cop %s %a" (Cmm_names.operation_with_attributes op) Debuginfo.print_compact dbg;
      List.iteri (fun i e -> expression (indent + 2) (path @ [i]) e) args
  | e -> line "%s (outside the supported arithmetic subset): %a"
      (Cmm_names.expression e) Printcmm.expression e

let () =
  if Array.length Sys.argv <> 4 then begin
    prerr_endline "Usage: print_cmm SOURCE.ml OUTPUT_PREFIX EXACT_CMM_SYMBOL";
    exit 2
  end;
  try
    let phrases = Cmm_extract.from_file ~source_file:Sys.argv.(1)
        ~output_prefix:Sys.argv.(2) in
    ignore (Cmm_extract.find_function ~symbol:Sys.argv.(3) phrases);
    List.iter (function
      | Cmm.Cfunction f when f.fun_name = Sys.argv.(3) ->
          Format.printf "Cfunction %s (selected for SSA)@." f.fun_name;
          List.iter (fun (v, ty) -> Format.printf "  parameter %a: %a@."
            Backend_var.With_provenance.print v Printcmm.machtype ty) f.fun_args;
          expression 2 [] f.fun_body
      | Cfunction f ->
          Format.printf "Cfunction %s (omitted from SSA)@.%a@."
            f.fun_name Printcmm.fundecl f
      | Cdata items ->
          Format.printf "Cdata (%d items; omitted from SSA)@.%a@."
            (List.length items) Printcmm.data items) phrases
  with exn -> Location.report_exception Format.err_formatter exn; exit 1
