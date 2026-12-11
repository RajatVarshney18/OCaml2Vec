(* Optional closed-group check. The single-function translator still preserves
   unresolved direct symbols. This check resolves a selected set of functions,
   including cycles, without attempting to inline or execute callees. *)
(* Indirect calls cannot be proved closed by symbol lookup. Callers must supply
   an explicit candidate set and validate the environment/code relationship at
   runtime (as the closure fixture evaluator does). *)
let check_closed ?indirect_targets functions =
  let symbols = Hashtbl.create 16 in
  List.iter (fun (f:Ssa.func) ->
    Ssa_validate.check f;
    if Hashtbl.mem symbols f.symbol then raise (Ssa_validate.Error "duplicate function symbol");
    Hashtbl.add symbols f.symbol f) functions;
  let check_unary_code name =
    match Hashtbl.find_opt symbols name with
    | None -> raise(Ssa_validate.Error("unresolved closure code: "^name))
    | Some f ->
        let arity=List.length f.Ssa.parameters in
        if arity<>1 && arity<>2 then
          raise(Ssa_validate.Error("closure code requires a unary argument and optional environment: "^name)) in
  List.iter (fun f -> List.iter (fun (block:Ssa.block) ->
    List.iter (fun (i:Ssa.instruction) -> match i.opcode,i.operands with
      | Cmm.Capply _, Ssa.Symbol(name,_)::args ->
          (match Hashtbl.find_opt symbols name with
           | None -> raise (Ssa_validate.Error ("unresolved direct callee: "^name))
           | Some callee -> if List.length args <> List.length callee.parameters then
               raise (Ssa_validate.Error ("callee arity mismatch: "^name)))
      | Cmm.Calloc, _ :: Ssa.Symbol(name,_) :: _ ->
          check_unary_code name
      | Cmm.Capply _, Ssa.Value _ :: _ ->
          (match indirect_targets with
           | Some (_::_ as targets) -> List.iter check_unary_code targets
           | _ -> raise(Ssa_validate.Error "indirect call requires an explicit candidate set"))
      | _ -> ()) (block.instructions @ (match block.terminator with Ssa.Invoke {call;_}->[call] | _->[]))) (Ssa.all_blocks f)) functions
