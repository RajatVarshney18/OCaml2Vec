(* OCaml 4.14.2 selectgen.ml: is_simple_expr, effects_of, emit_parts_list.
   First force nondeferable operands right-to-left, then evaluate the remaining
   simple operands right-to-left. Cvar has no coeffect in this compiler, even
   for Clet_mut: its register is read in the second phase. This matters when a
   sibling expression assigns that register. Unknown constructs stay strict. *)
(* Effect: none=0, raise=1, arbitrary=2.
   Coeffect: none=0, read_mutable=1, arbitrary=2. These are the ordered
   categories used by Selectgen, not source-language semantic types. *)
let join (e,c) (e',c') = max e e',max c c'
let rec effects = function
  | Cmm.Cconst_int _ | Cconst_natint _ | Cconst_symbol _ | Cvar _ -> 0,0
  | Clet(_,a,b) | Clet_mut(_,_,a,b) | Csequence(a,b) -> join (effects a) (effects b)
  | Cifthenelse(a,_,b,_,c,_) -> join(effects a)(join(effects b)(effects c))
  | Cop(op,args,_) ->
      let own=match op with
        | Capply _ | Cextcall _ | Copaque -> 2,2
        | Cstore _ -> 2,0 | Craise _ | Ccheckbound -> 1,0
        | Cload(_,Asttypes.Mutable) -> 0,1 | _ -> 0,0 in
      List.fold_left(fun ec e->join ec (effects e)) own args
  | Ctuple args -> List.fold_left(fun ec e->join ec(effects e)) (0,0) args
  | _ -> 2,2
let rec simple = function
  | Cmm.Cconst_int _ | Cconst_natint _ | Cconst_symbol _ | Cvar _ -> true
  | Clet(_,a,b) | Clet_mut(_,_,a,b) | Csequence(a,b) -> simple a && simple b
  | Cop((Capply _|Cextcall _|Calloc|Cstore _|Craise _|Copaque),_,_) -> false
  | Cop(_,args,_) | Ctuple args -> List.for_all simple args
  | _ -> false
let lower lower_one args =
  let _,annotated=List.fold_left(fun(after,acc)(n,e)->
    let effect,coeffect=effects e in
    let after_effect,after_coeffect=after in
    let defer=simple e && (if effect<>0 then after_effect=0 && after_coeffect=0
      else if coeffect=0 then true else if coeffect=1 then after_effect<=1 else after_effect=0) in
    join after (effect,coeffect),(n,e,defer)::acc) ((0,0),[]) (List.mapi(fun n e->n,e)args) in
  let staged=List.fold_left(fun acc(n,e,defer)->
    let item=if defer then `Deferred(n,e) else `Value(lower_one n e) in item::acc) [] annotated in
  let rec finish = function
    | []->[]
    | item::rest -> let rest=finish rest in
        let value=match item with `Value v->v | `Deferred(n,e)->lower_one n e in value::rest in
  finish staged
