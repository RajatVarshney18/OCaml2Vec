(* Mutable construction state is private to one lowering run. A block must be
   terminated exactly once before it can be exported as immutable SSA. *)
type pending = {
  label : int; debug : Debuginfo.t;
  mutable instructions : Ssa.instruction list;
  mutable phis : Ssa.phi list;
  mutable terminator : Ssa.terminator option;
}
type t = {
  mutable next : int; mutable next_block : int;
  mutable current : pending; mutable blocks : pending list;
}
let pending label debug = {label; debug; instructions = []; phis = []; terminator = None}
let create debug =
  let entry = pending 0 debug in
  {next = 0; next_block = 1; current = entry; blocks = [entry]}
let fresh t = let id = t.next in t.next <- id + 1; id
let open_block t =
  if t.current.terminator <> None then invalid_arg "SSA builder: block already terminated"
let emit t ~opcode ~operands ~machine_type ~debug ~cmm_path =
  open_block t;
  let result = fresh t in
  t.current.instructions <- Ssa.{result=Some result; opcode; operands; machine_type; debug; cmm_path}
    :: t.current.instructions;
  Ssa.Value (Ssa.Temporary result)
let emit_effect t ~opcode ~operands ~debug ~cmm_path =
  open_block t;
  t.current.instructions <- Ssa.{result=None; opcode; operands;
    machine_type=Cmm.typ_void; debug; cmm_path} :: t.current.instructions
let label t = t.current.label
let new_block t debug =
  let b = pending t.next_block debug in
  t.next_block <- t.next_block + 1;
  t.blocks <- b :: t.blocks;
  b.label
let switch t label = t.current <- List.find (fun b -> b.label = label) t.blocks
let terminate t term = open_block t; t.current.terminator <- Some term
let phi t ~incoming ~machine_type ~debug ~cmm_path =
  open_block t;
  if t.current.instructions <> [] then invalid_arg "SSA builder: phi after instruction";
  let result = fresh t in
  t.current.phis <- Ssa.{result; incoming; machine_type; debug; cmm_path} :: t.current.phis;
  Ssa.Value (Ssa.Temporary result)
let finish_closed t =
  let blocks = List.rev_map (fun b ->
    let terminator = match b.terminator with
      | Some term -> term | None -> invalid_arg "SSA builder: unterminated block" in
    Ssa.{label = b.label; debug = b.debug; phis = List.rev b.phis;
         instructions = List.rev b.instructions; terminator}) t.blocks in
  match blocks with entry :: rest -> entry, rest | [] -> assert false

let finish t operand = terminate t (Ssa.Ret operand); finish_closed t

(* An expression whose every arm exits has no fallthrough merge. Remove only
   the untouched reserved block; never discard emitted computations. *)
let remove_empty t label =
  let b = List.find (fun b -> b.label = label) t.blocks in
  if b.instructions <> [] || b.phis <> [] || b.terminator <> None then
    invalid_arg "SSA builder: cannot remove a populated block";
  t.blocks <- List.filter (fun b -> b.label <> label) t.blocks

(* The loop body needs the header definitions before its back edges are known.
   Reserve IDs first, then install the finished phis at the header's start. *)
let complete_header t label phis =
  let b = List.find (fun b -> b.label = label) t.blocks in
  b.phis <- b.phis @ List.rev phis

(* A back edge can widen a provisional Int to Val. Only phi definitions and
   the return type depend on these joins. Opcode result types are fixed.
   The scalar lattice has one upward step, so even cyclic joins terminate. *)
let resolve_loop_types (f:Ssa.func) =
  let blocks=Ssa.all_blocks f in
  let values=Hashtbl.create 16 in
  let mark id=Hashtbl.replace values id () in
  let register (i:Ssa.instruction) =
    if i.machine_type=Cmm.typ_val then Option.iter mark i.result in
  List.iter (fun (b:Ssa.block) ->
    List.iter register b.instructions;
    match b.terminator with
    | Invoke {call;exception_result;_} -> register call; mark exception_result
    | _ -> ()) blocks;
  let is_val = function
    | Ssa.Value (Temporary n) -> Hashtbl.mem values n
    | Value (Parameter v) -> List.exists (fun (p:Ssa.parameter) ->
        Backend_var.same (Backend_var.With_provenance.var p.binding) v &&
        p.machine_type=Cmm.typ_val) f.parameters
    | _ -> false in
  let changed=ref true in
  while !changed do
    changed:=false;
    List.iter (fun (b:Ssa.block) -> List.iter (fun (p:Ssa.phi) ->
      if not (Hashtbl.mem values p.result) &&
         List.exists (fun (_,op)->is_val op) p.incoming then
        (mark p.result; changed:=true)) b.phis) blocks
  done;
  let update (b:Ssa.block) = {b with phis=List.map (fun (p:Ssa.phi) ->
    if Hashtbl.mem values p.result then {p with machine_type=Cmm.typ_val} else p) b.phis} in
  let result_type=if List.exists (fun (b:Ssa.block)->match b.terminator with
    | Ret op -> is_val op | _ -> false) blocks then Cmm.typ_val else f.result_type in
  {f with entry=update f.entry;blocks=List.map update f.blocks;result_type}
