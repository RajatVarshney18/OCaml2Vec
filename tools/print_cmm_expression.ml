(* Concise inspection view of the selected structured Cmm body.
   "dbg" abbreviates every Debuginfo.t; this is not a serialization format.
   Reject unsupported operations rather than silently hiding their payloads. *)
open Ocaml2vec

let is_leaf = function
  | Cmm.Cvar _ | Cconst_int _ -> true
  | _ -> false

let rec expression ppf = function
  | Cmm.Cvar v -> Format.fprintf ppf "Cvar %a" Backend_var.print v
  | Cconst_symbol (name, _) -> Format.fprintf ppf "Cconst_symbol (%S, dbg)" name
  | Cconst_natint (n,_) -> Format.fprintf ppf "Cconst_natint (%sn, dbg)" (Nativeint.to_string n)
  | Cconst_int (n, _) -> Format.fprintf ppf "Cconst_int (%d, dbg)" n
  | Ctrywith(body,binding,handler,_) ->
      Format.fprintf ppf "@[<v 2>Ctrywith (@,%a,@,%a,@,%a,@,dbg)@]"
        expression body Backend_var.With_provenance.print binding expression handler
  | Cop(Craise kind,args,_) ->
      Format.fprintf ppf "@[<v 2>Cop (Craise %s,@,%a,@,dbg)@]" (Cmm_names.raise_kind kind) arguments args
  | Ctuple [] -> Format.fprintf ppf "Ctuple []"
  | Csequence (first, second) ->
      Format.fprintf ppf "@[<v 2>Csequence (@,%a,@,%a)@]"
        expression first expression second
  | Clet_mut (binding,ty,definition,body) ->
      Format.fprintf ppf "@[<v 2>Clet_mut (%a, %a,@,%a,@,%a)@]"
        Backend_var.With_provenance.print binding Printcmm.machtype ty expression definition expression body
  | Cassign (v,rhs) -> Format.fprintf ppf "@[<v 2>Cassign (%a,@,%a)@]" Backend_var.print v expression rhs
  | Clet (binding, definition, body) ->
      Format.fprintf ppf "@[<v 2>Clet (%a,@,%a,@,%a)@]"
        Backend_var.print (Backend_var.With_provenance.var binding)
        expression definition expression body
  | Ccatch (flag, [(id, params, handler, _)], body) ->
      Format.fprintf ppf "@[<v 2>Ccatch (%s,@,[(%d, [%a],@,  %a,@,  dbg)],@,%a)@]"
        (match flag with Recursive -> "Recursive" | Nonrecursive -> "Nonrecursive")
        id (Format.pp_print_list ~pp_sep:(fun ppf () -> Format.fprintf ppf "; ")
          (fun ppf (v,ty) -> Format.fprintf ppf "%a: %a"
            Backend_var.print (Backend_var.With_provenance.var v) Printcmm.machtype ty)) params
        expression handler expression body
  | Cexit (id, args) -> Format.fprintf ppf "Cexit (%d, %a)" id arguments args
  | Cswitch (selector,index,cases,_) ->
      Format.fprintf ppf "@[<v 2>Cswitch (@,%a,@,[|%s|],@,[|%a|],@,dbg)@]"
        expression selector (String.concat "; " (List.map string_of_int (Array.to_list index)))
        (Format.pp_print_list ~pp_sep:(fun ppf () -> Format.fprintf ppf ";@,")
          (fun ppf (body,_) -> Format.fprintf ppf "@[<v 2>(%a,@,dbg)@]" expression body))
        (Array.to_list cases)
  | Cifthenelse (condition, _, ifso, _, ifnot, _) ->
      Format.fprintf ppf "@[<v 2>Cifthenelse (@,%a,@,dbg,@,%a,@,dbg,@,%a,@,dbg)@]"
        expression condition expression ifso expression ifnot
  | Cop (((Ccmpi predicate | Ccmpa predicate) as op), args, _) ->
      Format.fprintf ppf "@[<v 2>Cop (%s %s,@,%a,@,dbg)@]"
        (Cmm_names.operation op)
        (Cmm_names.comparison predicate) arguments args
  | Cop (Cstore ((Word_val | Word_int) as chunk, mode), args, _) ->
      Format.fprintf ppf "@[<v 2>Cop (Cstore (%s, %s),@,%a,@,dbg)@]"
        (match chunk with Cmm.Word_val -> "Word_val" | _ -> "Word_int")
        (match mode with Lambda.Assignment -> "Assignment" | Heap_initialization -> "Heap_initialization"
         | Root_initialization -> "Root_initialization") arguments args
  | Cop (Capply ty, args, _) ->
      Format.fprintf ppf "@[<v 2>Cop (Capply %a,@,%a,@,dbg)@]" Printcmm.machtype ty arguments args
  | Cop (Cload ((Word_val | Word_int | Byte_unsigned) as chunk, mutability), args, _) ->
      Format.fprintf ppf "@[<v 2>Cop (Cload (%s, %s),@,%a,@,dbg)@]"
        (match chunk with Cmm.Word_val -> "Word_val" | Word_int -> "Word_int" | _ -> "Byte_unsigned")
        (match mutability with Asttypes.Mutable -> "Mutable" | Immutable -> "Immutable") arguments args
  | Cop ((Calloc | Cadda | Ccheckbound | Clsr | Cor | Cand | Caddi | Csubi | Clsl | Cmuli | Casr) as op, args, _) ->
      Format.fprintf ppf "@[<v 2>Cop (%s,@,%a,@,dbg)@]"
        (Cmm_names.operation op) arguments args
  | Cop (op, _, _) ->
      failwith ("Cmm expression printer: unsupported operation " ^ Cmm_names.operation op)
  | e ->
      failwith ("Cmm expression printer: unsupported expression " ^ Cmm_names.expression e)
and arguments ppf args =
  let separator ppf () =
    if List.for_all is_leaf args then Format.fprintf ppf "; "
    else Format.fprintf ppf ";@," in
  Format.fprintf ppf "@[<v 1>[%a]@]"
    (Format.pp_print_list ~pp_sep:separator expression) args

let () =
  if Array.length Sys.argv <> 4 then begin
    prerr_endline "Usage: print_cmm_expression SOURCE.ml OUTPUT_PREFIX EXACT_CMM_SYMBOL";
    exit 2
  end;
  try
    let phrases = Cmm_extract.from_file ~source_file:Sys.argv.(1)
        ~output_prefix:Sys.argv.(2) in
    let phrases = phrases @ Cmm_extract.application_helpers () in
    let f = Cmm_extract.find_function ~symbol:Sys.argv.(3) phrases in
    (* Render fully before writing, so unsupported input produces no partial tree. *)
    let rendered = Format.asprintf "%a" expression f.fun_body in
    print_endline rendered
  with
  | Failure message -> prerr_endline message; exit 1
  | exn -> Location.report_exception Format.err_formatter exn; exit 1
