(* Optional closed-group check. The single-function translator still preserves
   unresolved direct symbols. This check resolves a selected set of functions,
   including cycles, without attempting to inline or execute callees. *)
(* Indirect calls cannot be proved closed by symbol lookup. Callers must supply
   an explicit candidate set and validate the environment/code relationship at
   runtime (as the closure fixture evaluator does). *)
let check_closed ?(statics=[]) ?indirect_targets functions =
  let symbols = Hashtbl.create 16 in
  List.iter (fun (f:Ssa.func) ->
    Ssa_validate.check f;
    if Hashtbl.mem symbols f.symbol then raise (Ssa_validate.Error "duplicate function symbol");
    Hashtbl.add symbols f.symbol f) functions;
  let check_code arity name =
    match Hashtbl.find_opt symbols name with
    | None -> raise(Ssa_validate.Error("unresolved closure code: "^name))
    | Some f ->
        let count=List.length f.Ssa.parameters in
        if count<>arity && count<>arity+1 then
          raise(Ssa_validate.Error("closure code arity mismatch: "^name)) in
  (* Callbacks can enter through static data without any Calloc in a body. *)
  List.iter (fun (s:Cmm_closure.static) ->
    check_code 1 s.code;
    Option.iter (check_code (Cmm_closure.arity s.info)) s.direct) statics;
  List.iter (fun f -> List.iter (fun (block:Ssa.block) ->
    List.iter (fun (i:Ssa.instruction) -> match i.opcode,i.operands with
      | Cmm.Capply _, Ssa.Symbol(name,_)::args ->
          (match Hashtbl.find_opt symbols name with
           | None -> raise (Ssa_validate.Error ("unresolved direct callee: "^name))
           | Some callee -> if List.length args <> List.length callee.parameters then
               raise (Ssa_validate.Error ("callee arity mismatch: "^name)))
      | Cmm.Calloc, _ :: Ssa.Symbol(name,_) :: Native_constant(info,_) :: Symbol(direct,_) :: _ ->
          check_code 1 name; check_code (Cmm_closure.arity info) direct
      | Cmm.Calloc, _ :: Ssa.Symbol(name,_) :: _ ->
          check_code 1 name
      | Cmm.Capply _, Ssa.Value _ :: _ ->
          (match indirect_targets with
           | Some (_::_ as targets) -> List.iter (fun name -> if not (Hashtbl.mem symbols name) then
               raise (Ssa_validate.Error ("unresolved indirect candidate: "^name))) targets
           | _ -> raise(Ssa_validate.Error "indirect call requires an explicit candidate set"))
      | _ -> ()) (block.instructions @ (match block.terminator with Ssa.Invoke {call;_}->[call] | _->[]))) (Ssa.all_blocks f)) functions
