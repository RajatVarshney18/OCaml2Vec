open Ocaml2vec
open Arithmetic_support
let check (f:Cmm.fundecl) =
  let d=Debuginfo.none in
  let c n=Cmm.Cconst_int(n,d) in
  let code=Cmm.Cconst_symbol("closure_code",d) in
  let alloc header info fields=Cmm.Cop(Calloc,c header::code::Cconst_natint(info,d)::fields,d) in
  let lower body=Cmm_to_ssa.lower ~code_symbols:["closure_code"] {f with fun_body=body} in
  Ssa_validate.check(lower(alloc 3319 Cmm_closure.unary_info [c 3]));
  List.iter(fun(name,body)->reject name (fun()->ignore(lower body)))[
    "closure field count",alloc 2295 Cmm_closure.unary_info [c 3];
    "closure color bits",alloc (3319+256) Cmm_closure.unary_info [c 3];
    "closure arity",alloc 3319 144115188075855877n [c 3];
    "closure environment start",alloc 3319 72057594037927943n [c 3];
    "closure code in capture slot",alloc 3319 Cmm_closure.unary_info [code];
    "closure code missing",Cmm.Cop(Calloc,[c 3319;c 7;Cconst_natint(Cmm_closure.unary_info,d);c 3],d);
    "literal indirect target",Cmm.Cop(Capply Cmm.typ_val,[c 1;c 3;c 5],d)
  ];
  let binary curry info =
    Cmm.Cop(Calloc,[c 3319;Cconst_symbol(curry,d);Cconst_natint(info,d);code],d) in
  let lower_binary curry info = Cmm_to_ssa.lower ~code_symbols:[curry;"closure_code"]
      {f with fun_body=binary curry info} in
  Ssa_validate.check(lower_binary "caml_curry2" 144115188075855879n);
  reject "binary entry arity mismatch" (fun()->ignore(lower_binary "caml_curry3" 144115188075855879n));
  reject "binary startenv mismatch" (fun()->ignore(lower_binary "caml_curry2" 144115188075855877n));
  let parameter=Backend_var.With_provenance.var(fst(List.hd f.fun_args)) in
  let indirect=lower(Cmm.Cop(Capply Cmm.typ_val,[Cvar parameter;c 3;Cvar parameter],d)) in
  Ssa_validate.check indirect;
  reject "unproved indirect group" (fun()->Ssa_program.check_closed [indirect]);
  reject "unresolved closure code" (fun()->Ssa_program.check_closed [lower(alloc 3319 Cmm_closure.unary_info [c 3])]);
  let valid_data=Cmm.Cdata [Cint 3063n;Cdefine_symbol "static_closure";Csymbol_address f.fun_name;Cint Cmm_closure.unary_info] in
  require(List.length(Cmm_closure.statics [valid_data])=1) "static unary closure not extracted";
  require(Cmm_closure.statics [Cdata [Cint 2048n;Cdefine_symbol "ordinary";Csymbol_address f.fun_name;Cint Cmm_closure.unary_info]]=[])
    "ordinary block mistaken for static closure";
  require(Cmm_closure.statics [Cdata [Cint 4087n;Cdefine_symbol "binary";Csymbol_address "caml_curry2";Cint 144115188075855879n;Csymbol_address f.fun_name]]<>[])
    "binary closure missing";
  Printf.printf "PASS synthetic closure rules: unary and binary allocation, 11 malformed-layout/call/group rejections, 3 static-data checks.\n"
