(* OCaml 4.14.2, 64-bit curried closure layout. Keep the original words;
   decoding here validates representation, not source-level function types.
   cmm_helpers.ml:closure_info; runtime/caml/mlvalues.h:Make_closinfo. *)
let unary_info = 72057594037927941n (* arity 1; environment starts at field 2 *)
let dynamic_header header fields =
  Nativeint.logand header 1023n = 247n &&
  Nativeint.shift_right_logical header 10 = Nativeint.of_int fields

(* Multi-argument closures have a curry entry and a direct entry. The
   generated intermediate shortcut also has to match the remaining arity. *)
let arity info = Nativeint.to_int (Nativeint.shift_right info 56)
let multi_layout code info direct =
  let n = arity info in
  n >= 2 && Nativeint.logand info 0x00ffffffffffffffn = 7n &&
  (code = "caml_curry" ^ string_of_int n ||
   (direct = code ^ "_app" &&
    (* cmm_helpers.ml generates shortcuts up to max_arity_optimized. *)
    n < 15 && List.exists (fun supplied ->
      code = Printf.sprintf "caml_curry%d_%d" (n+supplied) supplied)
      (List.init (15-n) succ)))


type static = { direct : string option; symbol : string; code : string; header : nativeint; info : nativeint }
let statics phrases = List.filter_map (function
  | Cmm.Cdata items ->
      let items=List.filter(function Cmm.Cglobal_symbol _->false | _->true) items in
      (match items with
       | [Cmm.Cint header; Cdefine_symbol symbol; Csymbol_address code; Cint info]
         when Nativeint.shift_right_logical header 10=2n &&
              Nativeint.logand header 255n=247n && info=unary_info ->
           Some {symbol;code;header;info;direct=None}
       | [Cmm.Cint header; Cdefine_symbol symbol; Csymbol_address code; Cint info; Csymbol_address direct]
         when header=4087n && multi_layout code info direct ->
           Some {symbol;code;header;info;direct=Some direct}
       | _ -> None)
  | _ -> None) phrases
let code_symbols phrases = List.filter_map(function
  | Cmm.Cfunction f -> Some f.fun_name | _ -> None) phrases
let data_symbols phrases = List.map(fun s->s.symbol)(statics phrases)
let print_static ppf s =
  Format.fprintf ppf "static &%s: header=%sn; fields=[@%s, %sn%s]\n"
    s.symbol (Nativeint.to_string s.header) s.code (Nativeint.to_string s.info)
    (match s.direct with None -> "" | Some name -> ", @" ^ name)
