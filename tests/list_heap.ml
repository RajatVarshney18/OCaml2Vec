(* Test-only view of integer lists in the existing abstract word heap.
   Production SSA deliberately carries no list-specific semantic annotation. *)
open Arithmetic_support
let nil = 1L
let rec of_list heap = function
  | [] -> nil
  | head :: tail ->
      let tail = of_list heap tail in
      Tuple_heap.pair heap (tag head) tail
let field heap pointer n =
  require (Hashtbl.find heap.Tuple_heap.sizes pointer = 2) "list cell must have two fields";
  require (Hashtbl.find heap.words (Int64.sub pointer 8L) = 2048L) "list cell must have tag zero";
  Hashtbl.find heap.words (Int64.add pointer (Int64.of_int (8*n)))
let to_list heap pointer =
  let seen = Hashtbl.create 16 in
  let rec walk pointer =
    if pointer = nil then [] else begin
      require (not (Hashtbl.mem seen pointer)) "cycle in output list";
      Hashtbl.add seen pointer ();
      let head = field heap pointer 0 in
      require (Int64.logand head 1L = 1L) "expected integer list element";
      untag head :: walk (field heap pointer 1)
    end in
  walk pointer
let render values = "[" ^ String.concat ";" (List.map string_of_int values) ^ "]"
let rec drop heap count pointer =
  if count = 0 then pointer else drop heap (count-1) (field heap pointer 1)
