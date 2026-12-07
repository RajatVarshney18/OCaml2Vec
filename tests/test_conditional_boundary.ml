open Ocaml2vec
open Arithmetic_support
let () =
  require (Array.length Sys.argv = 3) "expected source and output prefix";
  let phrases = Cmm_extract.from_file ~source_file:Sys.argv.(1) ~output_prefix:Sys.argv.(2) in
  let f = Cmm_extract.find_function ~symbol:"camlExample__compute_267" phrases in
  (match f.fun_body with Cmm.Ccatch _ -> () | _ -> failwith "expected stock Ccatch boundary");
  let ir = Cmm_to_ssa.lower f in
  Ssa_validate.check ir;
  List.iter (fun x -> List.iter (fun y ->
    require (ssa_eval ir [tag x;tag y] = cmm_eval f [tag x;tag y])
      "promoted conditional boundary mismatch") [0;1;-1;min_int;max_int]) [0;1;-1;min_int;max_int];
  Printf.printf "PASS former Ccatch boundary: now supported; 25 Cmm/SSA comparisons.\n"
