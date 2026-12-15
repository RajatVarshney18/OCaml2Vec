(* The non-Flambda pipeline in OCaml 4.14.2 driver/optcompile.ml and
   asmcomp/asmgen.ml, stopped before instruction selection. *)

module Backend = struct
  let symbol_for_global' = Compilenv.symbol_for_global'
  let closure_symbol = Compilenv.closure_symbol
  let really_import_approx = Import_approx.really_import_approx
  let import_symbol = Import_approx.import_symbol
  let size_int = Arch.size_int
  let big_endian = Arch.big_endian
  let max_sensible_number_of_arguments = Proc.max_arguments_for_tailcalls - 1
end

let check_environment () =
  if Config.version <> "4.14.2" || Config.flambda
     || Config.architecture <> "amd64" || Arch.size_int <> 8
     || Sys.word_size <> 64 then
    failwith "Cmm extraction requires OCaml 4.14.2, non-Flambda, native amd64/64-bit"

let used = ref false

let from_file ~source_file ~output_prefix =
  check_environment ();
  (* Compile_common.with_info explicitly disallows multiple distinct units
     in one process. Keep that limitation visible rather than resetting IDs. *)
  if !used then failwith "Cmm extraction supports one compilation unit per process";
  used := true;
  Clflags.native_code := true;
  Compile_common.with_info ~native:true ~tool_name:"ocamlopt"
    ~source_file ~output_prefix ~dump_ext:"cmx" (fun info ->
      let parsed = Compile_common.parse_impl info in
      let typed = Compile_common.typecheck_impl info parsed in
      Compilenv.reset info.module_name;
      Clflags.use_inlining_arguments_set Clflags.classic_arguments;
      let program = Translmod.transl_store_implementation info.module_name
          (typed.structure, typed.coercion) in
      let code = Simplif.simplify_lambda program.code in
      let program = { program with Lambda.code } in
      Ident.Set.iter Compilenv.require_global program.required_globals;
      let clambda = Closure_middle_end.lambda_to_clambda
          ~backend:(module Backend) ~prefixname:output_prefix
          ~ppf_dump:info.ppf_dump program in
      let phrases = Cmmgen.compunit clambda in
      (* Asmgen appends a reference-symbol data phrase after compunit. *)
      let references = Cmm_helpers.reference_symbols
          (List.filter_map (fun prim ->
             if Primitive.native_name_is_external prim
             then Some (Primitive.native_name prim) else None)
             !Translmod.primitive_declarations) in
      Warnings.check_fatal ();
      phrases @ [references])

let find_function ~symbol phrases =
  match List.filter_map (function
    | Cmm.Cfunction f when f.fun_name = symbol -> Some f
    | _ -> None) phrases with
  | [f] -> f
  | [] -> failwith ("Cmm function not found: " ^ symbol)
  | _ -> failwith ("Ambiguous Cmm function: " ^ symbol)

let print_phrases ppf phrases =
  Format.fprintf ppf "@.cmm:@.";
  List.iter (fun p -> Format.fprintf ppf "%a@." Printcmm.phrase p) phrases

(* Explicit external data context for selected functions only. Module startup is
   not lowered; clients must provide initialized tables. Static object symbols
   such as camlExample__1 are deliberately not authorized here. *)
let exception_data_symbols () = ["camlStdlib"; Compilenv.make_symbol None]

(* The linker normally generates these separately. Request only helpers
   recorded for this unit, keeping the stock compilation-unit dump intact. *)
let application_helpers () =
  let unit_info = Compilenv.current_unit_infos () in
  Cmm_helpers.generic_functions true
    [{unit_info with ui_send_fun=[]; ui_curry_fun=List.filter ((<) 0) unit_info.ui_curry_fun}]
