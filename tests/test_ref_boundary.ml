open Ocaml2vec
open Arithmetic_support
let () =
  require(Array.length Sys.argv=3) "expected source and boundary ID";
  let phrases=Cmm_extract.from_file ~source_file:Sys.argv.(1) ~output_prefix:"extracted/example" in
  require(Format.asprintf "%a" Cmm_extract.print_phrases phrases=read_file "stock.cmm") "boundary stock Cmm mismatch";
  let f=List.find_map(function Cmm.Cfunction f when f.fun_args<>[]->Some f | _->None) phrases |> Option.get in
  if Sys.argv.(2)="promoted_local" then begin
    let ir=Cmm_to_ssa.lower f in Ssa_validate.check ir;
    List.iter(fun x ->List.iter(fun y ->
      let values=[tag x;tag y] in
      require(cmm_eval f values=ssa_eval ir values && ssa_eval ir values=tag(x+y))
        "promoted local regression") [min_int;-1;0;1;max_int]) [min_int;-1;0;1;max_int];
    print_endline "PASS former promoted-local boundary: 25 Cmm/SSA comparisons"
  end else begin
  let suffix=match Sys.argv.(2) with
    | "pointer_barrier"->"unsupported operation Cextcall"
    | "promoted_local"->"unsupported expression Clet_mut"
    | _->failwith "unknown boundary" in
  let message=try ignore(Cmm_to_ssa.lower f);failwith "boundary unexpectedly accepted"
    with Cmm_to_ssa.Error message->message in
  require(String.ends_with ~suffix message) "unexpected boundary diagnostic";
  Printf.printf "PASS reference boundary %s: %s\n" Sys.argv.(2) message

  end
