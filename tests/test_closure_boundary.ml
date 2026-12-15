open Ocaml2vec
open Arithmetic_support
let () =
  require(Array.length Sys.argv=3) "expected source and boundary ID";
  let phrases=Cmm_extract.from_file ~source_file:Sys.argv.(1) ~output_prefix:"extracted/example" in
  require(Format.asprintf "%a" Cmm_extract.print_phrases phrases=read_file "stock.cmm") "boundary stock Cmm mismatch";
  let phrases=phrases @ Cmm_extract.application_helpers () in
  let f=List.find_map(function Cmm.Cfunction f when String.starts_with ~prefix:"camlExample__make_" f.fun_name->Some f | _->None) phrases |> Option.get in
  let suffix=match Sys.argv.(2) with
    | "mutual_recursion"->"Calloc requires a matching single-closure header, code entries and environment offset"
    | _->failwith "unknown boundary" in
  let message=try ignore(Cmm_to_ssa.lower ~code_symbols:(Cmm_closure.code_symbols phrases) ~data_symbols:(Cmm_extract.exception_data_symbols() @ Cmm_closure.data_symbols phrases) f);failwith "boundary unexpectedly accepted"
    with Cmm_to_ssa.Error message->message in
  require(String.ends_with ~suffix message) "unexpected boundary diagnostic";
  Printf.printf "PASS closure boundary %s: %s\n" Sys.argv.(2) message
