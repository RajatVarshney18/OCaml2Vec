(* Synthetic Cmm complements source fixtures where simplification can erase a
   particular control-flow shape. It is not presented as compiler output. *)
open Ocaml2vec
open Arithmetic_support
let check (f:Cmm.fundecl) =
  let d=Debuginfo.none in
  let x=Backend_var.With_provenance.var(fst(List.hd f.fun_args)) in
  let fresh name=Backend_var.With_provenance.create(Backend_var.create_local name) in
  let r=fresh "r" and inner=fresh "inner" and arg=fresh "arg" in
  let var binding=Cmm.Cvar(Backend_var.With_provenance.var binding) in
  let c n=Cmm.Cconst_int(n,d) in
  let add a b=Cmm.Cop(Caddi,[a;b],d) in
  let assign binding rhs=Cmm.Cassign(Backend_var.With_provenance.var binding,rhs) in
  let seq a b=Cmm.Csequence(a,b) in
  let cond a b=Cmm.Cifthenelse(Cop(Ccmpi Clt,[Cvar x;c 1],d),d,a,d,b,d) in
  let local binding value body=Cmm.Clet_mut(binding,Cmm.typ_int,value,body) in
  let catch id params body handler=Cmm.Ccatch(Nonrecursive,[(id,params,handler,d)],body) in
  let exit id args=Cmm.Cexit(id,args) in
  let fixtures=[
    "effect handler merges mutable state",
      local r (c 1) (seq
        (catch 501 []
          (cond (seq (assign r (c 3)) (exit 501 [])) (seq (assign r (c 5)) (exit 501 [])))
          (assign r (add (var r) (c 2)))) (var r));
    "scope unwinding and handler argument",
      local r (c 1) (catch 502 [arg,Cmm.typ_val]
        (cond
          (local inner (c 7) (seq (assign r (var inner)) (exit 502 [c 3])))
          (seq (assign r (c 9)) (exit 502 [c 5])))
        (add (var r) (var arg)));
    "nested exit to outer handler",
      local r (c 1) (catch 503 []
        (catch 504 []
          (cond (seq (assign r (c 3)) (exit 503 []))
                (seq (assign r (c 5)) (exit 504 [])))
          (add (var r) (c 2)))
        (add (var r) (c 4)));
    "single incoming value and old immutable snapshot",
      local r (Cvar x) (Clet(inner,var r,seq (assign r (c 9)) (var inner)));
  ] in
  List.iter(fun (name,body)->
    let fixture={f with fun_body=body} in
    let ir=Cmm_to_ssa.lower fixture in Ssa_validate.check ir;
    List.iter(fun n->let args=List.map(fun _->tag n) f.fun_args in
      require(cmm_eval fixture args=ssa_eval ir args) name) [min_int;-1;0;1;max_int]) fixtures;
  let bad name body=reject name (fun()->ignore(Cmm_to_ssa.lower {f with fun_body=body})) in
  bad "unbound assignment" (seq (assign r (c 1)) (c 1));
  bad "immutable assignment" (Clet(r,c 1,seq(assign r (c 3))(var r)));
  bad "self initializer" (local r (var r) (var r));
  bad "out of scope" (seq (local r (c 1) (Ctuple [])) (var r));
  bad "assignment value" (local r (c 1) (assign r (c 3)));
  bad "duplicate mutable identity" (local r (c 1) (local r (c 3) (var r)));
  bad "immutable reuses mutable identity" (local r (c 1) (Clet(r,c 3,var r)));
  bad "float mutable" (Clet_mut(r,Cmm.typ_float,c 1,var r));
  bad "address initializer" (local r (Cop(Cadda,[Cvar x;c 8],d)) (var r));
  bad "address assignment" (local r (c 1) (seq(assign r (Cop(Cadda,[Cvar x;c 8],d)))(var r)));
  Printf.printf "PASS synthetic mutable rules: 20 Cmm/SSA comparisons; 10 explicit rejection checks.\n"
