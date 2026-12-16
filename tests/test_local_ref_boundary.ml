open Ocaml2vec
open Arithmetic_support
let () =
  require(Array.length Sys.argv=3) "expected source and boundary ID";
  let phrases=Cmm_extract.from_file ~source_file:Sys.argv.(1) ~output_prefix:"extracted/example" in
  require(Format.asprintf "%a" Cmm_extract.print_phrases phrases=read_file "stock.cmm") "boundary stock Cmm mismatch";
  let f=List.find_map(function Cmm.Cfunction f when f.fun_args<>[]->Some f | _->None) phrases |> Option.get in
  require (Sys.argv.(2)="while_loop") "unknown boundary";
  let ir=Cmm_to_ssa.lower f in
  Ssa_validate.check ir;
  let header=List.find (fun (b:Ssa.block)->b.phis<>[]) ir.blocks in
  let phi=List.hd header.phis in
  require (List.length phi.incoming=2) "missing initial or loop input";
  let broken={header with phis={phi with incoming=[List.hd phi.incoming]}::List.tl header.phis} in
  let blocks=List.map (fun (b:Ssa.block)->if b.label=header.label then broken else b) ir.blocks in
  (try Ssa_validate.check {ir with blocks}; failwith "accepted missing back edge"
   with Ssa_validate.Error _ -> ());
  print_endline "PASS former while boundary and missing phi input rejection"
