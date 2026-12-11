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
