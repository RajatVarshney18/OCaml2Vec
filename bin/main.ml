open Ocaml2vec
let () =
  if Array.length Sys.argv <> 5 then begin
    prerr_endline "Usage: main SOURCE.ml OUTPUT_PREFIX EXACT_CMM_SYMBOL CMM_DUMP";
    exit 2
  end;
  try
    let phrases = Cmm_extract.from_file ~source_file:Sys.argv.(1)
        ~output_prefix:Sys.argv.(2) in
    let channel = open_out Sys.argv.(4) in
    Fun.protect ~finally:(fun () -> close_out channel) (fun () ->
      let ppf = Format.formatter_of_out_channel channel in
      Cmm_extract.print_phrases ppf phrases;
      Format.pp_print_flush ppf ());
    let phrases = phrases @ Cmm_extract.application_helpers () in
    let f = Cmm_extract.find_function ~symbol:Sys.argv.(3) phrases in
    let ssa = Cmm_to_ssa.lower ~code_symbols:(Cmm_closure.code_symbols phrases)
      ~data_symbols:(Cmm_extract.exception_data_symbols () @ Cmm_closure.data_symbols phrases) f in
    Format.printf "%a%!" Ssa_printer.func ssa
  with
  | Cmm_to_ssa.Error message | Ssa_validate.Error message | Failure message ->
      prerr_endline message; exit 1
  | exn -> Location.report_exception Format.err_formatter exn; exit 1
