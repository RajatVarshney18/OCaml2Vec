open Ocaml2vec
open Arithmetic_support

(* Direct Cmm cases isolate sequencing/void behavior, including invalid inputs
   that source compilation would reject or simplify before Cmm. *)
let () =
  let phrases = Cmm_extract.from_file ~source_file:Sys.argv.(1) ~output_prefix:Sys.argv.(2) in
  let f = Cmm_extract.find_function ~symbol:"camlExample__square_sum_267" phrases in
  let d = Debuginfo.none in
  let c n = Cmm.Cconst_int (n,d) in
  let add a b = Cmm.Cop (Caddi,[a;b],d) in
  let local = Backend_var.create_local "discarded" in
  let binding = Backend_var.With_provenance.create local in
  let check body expected count =
    let f = {f with fun_body = body} in
    let ssa = Cmm_to_ssa.lower f in
    Ssa_validate.check ssa;
    require (ssa_eval ssa [1L;1L] = expected && cmm_eval f [1L;1L] = expected
             && List.length ssa.entry.instructions = count) "discard semantics mismatch";
    ssa in
  ignore (check (Csequence (Ctuple [],c 9)) 9L 0);
  let ordered = check (Csequence (add (c 1) (c 2), add (c 3) (c 4))) 7L 2 in
  require (List.map (fun (i : Ssa.instruction) -> i.cmm_path) ordered.entry.instructions = [[0];[1]])
    "sequence evaluation order reversed";
  ignore (check (Csequence (Clet (binding,add (c 1) (c 2),Ctuple []),c 9)) 9L 1);
  ignore (check (Csequence (Csequence (add (c 1) (c 2),Ctuple []),c 9)) 9L 1);
  let bad name body = reject name (fun () -> ignore (Cmm_to_ssa.lower {f with fun_body = body})) in
  bad "void return" (Ctuple []);
  bad "void as arithmetic operand" (add (Ctuple []) (c 1));
  bad "nonempty discarded tuple" (Csequence (Ctuple [c 1],c 9));
  bad "unsupported discarded computation" (Csequence (Cop (Cdivi,[c 2;c 1],d),c 9));
  bad "sequence local escapes" (Csequence (Clet (binding,c 1,Cvar local),Cvar local));
  bad "unsupported computation before void" (Csequence (Csequence (Cop (Cdivi,[c 2;c 1],d),Ctuple []),c 9));
  Printf.printf "PASS discard: 4 positive checks (order, void, discarded let, nesting); 6 rejection checks.\n"
