(* Names for diagnostics and inspection, not additional supported opcodes. *)
let operation = function
  | Cmm.Capply _ -> "Capply" | Cextcall _ -> "Cextcall"
  | Cload _ -> "Cload" | Calloc -> "Calloc" | Cstore _ -> "Cstore"
  | Caddi -> "Caddi" | Csubi -> "Csubi" | Cmuli -> "Cmuli"
  | Cmulhi -> "Cmulhi" | Cdivi -> "Cdivi" | Cmodi -> "Cmodi"
  | Cand -> "Cand" | Cor -> "Cor" | Cxor -> "Cxor"
  | Clsl -> "Clsl" | Clsr -> "Clsr" | Casr -> "Casr"
  | Ccmpi _ -> "Ccmpi" | Caddv -> "Caddv" | Cadda -> "Cadda"
  | Ccmpa _ -> "Ccmpa" | Cnegf -> "Cnegf" | Cabsf -> "Cabsf"
  | Caddf -> "Caddf" | Csubf -> "Csubf" | Cmulf -> "Cmulf"
  | Cdivf -> "Cdivf" | Cfloatofint -> "Cfloatofint"
  | Cintoffloat -> "Cintoffloat" | Ccmpf _ -> "Ccmpf"
  | Craise _ -> "Craise" | Ccheckbound -> "Ccheckbound" | Copaque -> "Copaque"

let expression = function
  | Cmm.Cconst_int _ -> "Cconst_int" | Cconst_natint _ -> "Cconst_natint"
  | Cconst_float _ -> "Cconst_float" | Cconst_symbol _ -> "Cconst_symbol"
  | Cvar _ -> "Cvar" | Clet _ -> "Clet" | Clet_mut _ -> "Clet_mut"
  | Cphantom_let _ -> "Cphantom_let" | Cassign _ -> "Cassign"
  | Ctuple _ -> "Ctuple" | Cop _ -> "Cop" | Csequence _ -> "Csequence"
  | Cifthenelse _ -> "Cifthenelse" | Cswitch _ -> "Cswitch"
  | Ccatch _ -> "Ccatch" | Cexit _ -> "Cexit" | Ctrywith _ -> "Ctrywith"

let path p = "body" ^ String.concat "" (List.map (Printf.sprintf ".arg%d") p)

(* Payloads stay separate from the base computational opcode. *)
let comparison = function
  | Cmm.Ceq -> "Ceq" | Cne -> "Cne" | Clt -> "Clt"
  | Cgt -> "Cgt" | Cle -> "Cle" | Cge -> "Cge"
let operation_with_attributes op = match op with
  | (Cmm.Ccmpi predicate | Ccmpa predicate) -> operation op ^ " [predicate=" ^ comparison predicate ^ "]"
  | Cmm.Cload ((Word_val | Byte_unsigned) as chunk, mutability) -> "Cload [chunk=" ^
      (match chunk with Cmm.Word_val -> "Word_val" | _ -> "Byte_unsigned") ^ ", mutability=" ^
      (match mutability with Asttypes.Mutable -> "Mutable" | Immutable -> "Immutable") ^ "]"
  | Cmm.Capply ty -> Format.asprintf "Capply [result_mach_type=%a]" Printcmm.machtype ty
  | _ -> operation op
