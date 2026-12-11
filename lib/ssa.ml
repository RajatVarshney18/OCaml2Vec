(* Original compiler operation payloads and machine types; no semantic types. *)
type value = Parameter of Backend_var.t | Temporary of int
type operand = Value of value | Constant of int * Debuginfo.t
  | Native_constant of nativeint * Debuginfo.t
  | Symbol of string * Debuginfo.t (* direct callee or validated closure code field *)
  | Data_symbol of string * Debuginfo.t (* supplied runtime root or validated static unary closure *)
type parameter = {
  binding : Backend_var.With_provenance.t;
  machine_type : Cmm.machtype;
}
type instruction = {
  result : int option; (* None for zero-component effect instructions. *)
  opcode : Cmm.operation;
  operands : operand list;
  machine_type : Cmm.machtype;
  debug : Debuginfo.t;
  cmm_path : int list;
}
(* Paths: Cop operand index; Clet/Clet_mut definition/body = 0/1;
   Cassign RHS = 0; mutable-state phis use the enclosing join path;
   Csequence first/second = 0/1; Cifthenelse condition/then/else = 0/1/2;
   supported Ccatch and Ctrywith body/handler = 0/1;
   Cswitch selector = 0, case N = N+1. *)
type phi = {
  result : int;
  incoming : (int * operand) list; (* predecessor label, value on that edge *)
  machine_type : Cmm.machtype;
  debug : Debuginfo.t;
  cmm_path : int list;
}
type terminator =
  | Raise of { opcode : Cmm.operation; exception_value : operand;
      target : int option; debug : Debuginfo.t; cmm_path : int list }
  | Invoke of { call : instruction; normal : int; exceptional : int;
      exception_result : int }
  | Ret of operand
  | Br of int
  | Switch of { selector : operand; targets : int array; debug : Debuginfo.t; cmm_path : int list }
  | Condbr of {
      condition : operand; ifso : int; ifnot : int;
      debug : Debuginfo.t; cmm_path : int list;
    }
type block = {
  label : int;
  phis : phi list;
  instructions : instruction list;
  terminator : terminator;
  debug : Debuginfo.t;
}
type func = {
  symbol : string;
  parameters : parameter list;
  result_type : Cmm.machtype;
  entry : block;
  blocks : block list; (* remaining blocks, in deterministic allocation order *)
  debug : Debuginfo.t;
}
let all_blocks f = f.entry :: f.blocks
let successors = function
  | Ret _ -> [] | Br target -> [target]
  | Raise {target;_} -> Option.to_list target
  | Invoke {normal;exceptional;_} -> [normal;exceptional]
  | Switch {targets;_} -> List.sort_uniq Int.compare (Array.to_list targets)
  | Condbr {ifso; ifnot; _} -> List.sort_uniq Int.compare [ifso; ifnot]
