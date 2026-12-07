(* Optional closed-group check. The single-function translator still preserves
   unresolved direct symbols. This check resolves a selected set of functions,
   including cycles, without attempting to inline or execute callees. *)
let check_closed functions =
  let symbols = Hashtbl.create 16 in
  List.iter (fun (f:Ssa.func) ->
    Ssa_validate.check f;
    if Hashtbl.mem symbols f.symbol then raise (Ssa_validate.Error "duplicate function symbol");
    Hashtbl.add symbols f.symbol f) functions;
  List.iter (fun f -> List.iter (fun (block:Ssa.block) ->
    List.iter (fun (i:Ssa.instruction) -> match i.opcode,i.operands with
      | Cmm.Capply _, Ssa.Symbol(name,_)::args ->
          (match Hashtbl.find_opt symbols name with
           | None -> raise (Ssa_validate.Error ("unresolved direct callee: "^name))
           | Some callee -> if List.length args <> List.length callee.parameters then
               raise (Ssa_validate.Error ("callee arity mismatch: "^name)))
      | _ -> ()) block.instructions) (Ssa.all_blocks f)) functions
