(* Supported machine operations, including dynamic ordinary constructor block allocation and loads. Shared by lowering and validation
   so their accepted arity, result type and shift domain cannot diverge.
   Result types follow OCaml 4.14.2 asmcomp/selectgen.ml:oper_result_type. *)
let is_supported = function
  | Cmm.Cstore ((Word_val | Word_int), Assignment) -> true
  | Cmm.Calloc | Cload ((Word_val | Word_int | Byte_unsigned), _) | Cadda -> true
  | Cmm.Ccheckbound | Clsr | Cor | Cand | Caddi | Csubi | Clsl | Cmuli | Casr | Ccmpi _ | Ccmpa _ | Capply _ -> true
  | _ -> false

let check_operands opcode operands =
  let name = Cmm_names.operation opcode in
  if not (is_supported opcode) then Error ("unsupported operation " ^ name)
  else match opcode, operands with
    | Cmm.Calloc, ((Ssa.Constant _ | Ssa.Native_constant _) as operand) :: fields ->
        let header = match operand with
          | Ssa.Constant (n,_) -> Nativeint.of_int n
          | Native_constant(n,_) -> n | _ -> assert false in
        let literal = function Ssa.Constant(n,_) -> Some(Nativeint.of_int n)
          | Native_constant(n,_) -> Some n | _ -> None in
        if Nativeint.logand header 255n = 247n then
          (match fields with
           | Ssa.Symbol _ :: info :: captures when
               Cmm_closure.dynamic_header header (List.length fields) &&
               literal info = Some Cmm_closure.unary_info &&
               not(List.exists(function Ssa.Symbol _ -> true | _ -> false) captures) -> Ok Cmm.typ_val
           | Ssa.Symbol(code,_) :: Ssa.Native_constant(info,_) :: Ssa.Symbol(direct,_) :: captures
             when Cmm_closure.dynamic_header header (List.length fields) &&
                  Cmm_closure.multi_layout code info direct &&
                  not (List.exists (function Ssa.Symbol _ -> true | _ -> false) captures) ->
               Ok Cmm.typ_val
           | _ -> Error "Calloc requires a matching single-closure header, code entries and environment offset")
        else
        (* Low 8 bits are the constructor tag; bits 8..9 must be zero.
           246 and above are reserved runtime tags, not ordinary variants. *)
        if List.length fields >= 1 && Nativeint.shift_right_logical header 10 = Nativeint.of_int (List.length fields) &&
           Nativeint.logand header 1023n <= 245n &&
           not (List.exists (function Ssa.Symbol _ -> true | _ -> false) fields)
        then Ok Cmm.typ_val else Error "Calloc requires an ordinary constructor header (tag 0..245, zero color bits) matching its fields"
    | Calloc, _ -> Error "Calloc requires a literal ordinary constructor header (tag 0..245, zero color bits)"
    | Cstore ((Word_val | Word_int), Assignment), [_; _] when
        not (List.exists (function Ssa.Symbol _ -> true | _ -> false) operands) -> Ok Cmm.typ_void
    | Cstore _, _ -> Error "Cstore requires an address and a scalar value"
    | Cload (Word_val, _), [_] -> Ok Cmm.typ_val
    | Cload ((Byte_unsigned | Word_int), _), [_] -> Ok Cmm.typ_int
    | Cload _, _ -> Error "Cload requires one address"
    | Ccheckbound, [_; _] -> Ok Cmm.typ_void
    | Ccheckbound, _ -> Error "Ccheckbound requires a bound and an index"
    | Cadda, [_; Ssa.Value _] -> Ok Cmm.typ_addr
    | Cadda, [_; Ssa.Constant (offset,_)] when offset mod 4 = 0 -> Ok Cmm.typ_addr
    | Cadda, _ -> Error "Cadda requires a computed offset or a multiple of four bytes"
    | Cmm.Capply ty, Ssa.Symbol _ :: args ->
        if ty <> Cmm.typ_int && ty <> Cmm.typ_val && ty <> Cmm.typ_void then Error "Capply requires scalar int/val or void result"
        else if List.exists (function Ssa.Symbol _ -> true | _ -> false) args then
          Error "symbol arguments are unsupported"
        else Ok ty
    | Capply ty, Ssa.Value _ :: _ :: _ :: _ ->
        if ty<>Cmm.typ_val && ty<>Cmm.typ_int && ty<>Cmm.typ_void then
          Error "Capply requires scalar int/val or void result"
        else if List.exists(function Ssa.Symbol _->true | _->false) operands then
          Error "symbol arguments are unsupported"
        else Ok ty
    | Capply _, _ -> Error "Capply requires a direct symbol or an indirect target with arguments and environment"
    | _, operands when List.exists (function Ssa.Symbol _ -> true | _ -> false) operands ->
        Error "symbol is only allowed as a direct callee"
    | _, operands -> match operands with
    | [_; right] ->
        (match opcode, right with
         | (Cmm.Casr | Clsr | Clsl), Ssa.Constant (count, _) when count >= 0 && count < 64 ->
             Ok Cmm.typ_int
         | (Casr | Clsr | Clsl), _ ->
             Error (name ^ " requires a literal shift count in 0..63 on this target")
         | _ -> Ok Cmm.typ_int)
    | _ -> Error (name ^ " requires exactly two operands")

(* selectgen.ml:join uses Cmm.lub_component. For our scalar register subset,
   Int < Val. This is a machine-type join, not a source type inference. *)
let join left right =
  let scalar ty = ty = Cmm.typ_int || ty = Cmm.typ_val in
  if scalar left && scalar right then
    Ok [| Cmm.lub_component left.(0) right.(0) |]
  else Error "conditional branches require scalar int/val machine types"
