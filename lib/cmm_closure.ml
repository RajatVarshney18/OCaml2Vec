(* OCaml 4.14.2, 64-bit unary closure layout. Keep the original words;
   decoding here validates representation, not source-level function types.
   cmm_helpers.ml:closure_info; runtime/caml/mlvalues.h:Make_closinfo. *)
let unary_info = 72057594037927941n (* arity 1; environment starts at field 2 *)
let dynamic_header header fields =
  Nativeint.logand header 1023n = 247n &&
  Nativeint.shift_right_logical header 10 = Nativeint.of_int fields

type static = { symbol : string; code : string; header : nativeint; info : nativeint }
let statics phrases = List.filter_map (function
  | Cmm.Cdata items ->
      let items=List.filter(function Cmm.Cglobal_symbol _->false | _->true) items in
      (match items with
       | [Cmm.Cint header; Cdefine_symbol symbol; Csymbol_address code; Cint info]
         when Nativeint.shift_right_logical header 10=2n &&
              Nativeint.logand header 255n=247n && info=unary_info ->
           Some {symbol;code;header;info}
       | _ -> None)
  | _ -> None) phrases
let code_symbols phrases = List.filter_map(function
  | Cmm.Cfunction f -> Some f.fun_name | _ -> None) phrases
let data_symbols phrases = List.map(fun s->s.symbol)(statics phrases)
let print_static ppf s =
  Format.fprintf ppf "static &%s: header=%sn; fields=[@%s, %sn]\n"
    s.symbol (Nativeint.to_string s.header) s.code (Nativeint.to_string s.info)
