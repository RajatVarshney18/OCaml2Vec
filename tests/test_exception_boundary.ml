open Ocaml2vec
open Arithmetic_support
let () =
  require(Array.length Sys.argv=3) "expected source and boundary ID";
  let phrases=Cmm_extract.from_file ~source_file:Sys.argv.(1) ~output_prefix:"extracted/example" in
  require(Format.asprintf "%a" Cmm_extract.print_phrases phrases=read_file "stock.cmm") "boundary stock Cmm mismatch";
  let f=List.find_map(function Cmm.Cfunction f when f.fun_args<>[]->Some f | _->None) phrases |> Option.get in
  let suffix=match Sys.argv.(2) with
    | "no_exception_edge"->"Ctrywith has no modeled exceptional edge"
    | "static_string_payload"->"unsupported expression Cconst_symbol"
    | _->failwith "unknown boundary" in
  let message=try ignore(Cmm_to_ssa.lower ~data_symbols:(Cmm_extract.exception_data_symbols()) f);failwith "boundary unexpectedly accepted"
    with Cmm_to_ssa.Error message->message in
  require(String.ends_with ~suffix message) "unexpected boundary diagnostic";
  Printf.printf "PASS exception boundary %s: %s\n" Sys.argv.(2) message
