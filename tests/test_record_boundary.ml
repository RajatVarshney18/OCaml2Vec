open Ocaml2vec
open Arithmetic_support
let () =
  require(Array.length Sys.argv=3) "expected source and boundary ID";
  let phrases=Cmm_extract.from_file ~source_file:Sys.argv.(1) ~output_prefix:"extracted/example" in
  require(Format.asprintf "%a" Cmm_extract.print_phrases phrases=read_file "stock.cmm") "boundary stock Cmm mismatch";
  let f=List.find_map(function Cmm.Cfunction f when f.fun_args<>[]->Some f | _->None) phrases |> Option.get in
  if Sys.argv.(2)="mutable_assignment" then begin
    let ir=Cmm_to_ssa.lower f in Ssa_validate.check ir;
    List.iter(fun value ->
      let hc=Tuple_heap.create() and hs=Tuple_heap.create() in
      let pc=Ref_heap.create_cell hc (tag 0) and ps=Ref_heap.create_cell hs (tag 0) in
      let vc=cmm_eval ~memory:(Ref_heap.operation hc) f [pc;tag value] in
      let vs=ssa_eval ~memory:(Ref_heap.operation hs) ir [ps;tag value] in
      require(vc=1L && vs=1L && Ref_heap.read hc pc=tag value && Ref_heap.read hs ps=tag value)
        "promoted record store mismatch") [min_int;-1;0;1;max_int];
    print_endline "PASS former record mutation boundary: 5 Cmm/SSA store comparisons"
  end else begin
  let suffix=match Sys.argv.(2) with
    | "mutable_assignment"->"unsupported operation Cstore"
    | "float_record"->"unsupported operation Cload"
    | "static_constant"->"unsupported expression Cconst_symbol"
    | _->failwith "unknown boundary" in
  let message=try ignore(Cmm_to_ssa.lower f);failwith "boundary unexpectedly accepted"
    with Cmm_to_ssa.Error message->message in
  require(String.ends_with ~suffix message) "unexpected boundary diagnostic";
  Printf.printf "PASS record boundary %s: %s\n" Sys.argv.(2) message

  end
