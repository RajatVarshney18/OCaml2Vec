(* Test-only memory model for ordinary stores. No GC/write barrier simulation. *)
let create_cell h value = Tuple_heap.allocate h 1024L [value]
let read h pointer = Hashtbl.find h.Tuple_heap.words pointer
let operation h opcode args = match opcode,args with
  | Cmm.Cstore ((Word_val | Word_int), Assignment), [address;value] ->
      let in_payload = Hashtbl.fold (fun base size found -> found ||
        (address >= base && address < Int64.add base (Int64.of_int (8*size)) &&
         Int64.rem (Int64.sub address base) 8L=0L)) h.Tuple_heap.sizes false in
      Arithmetic_support.require in_payload "store outside a heap payload";
      Hashtbl.replace h.words address value;
      0L (* Ignored by discard/effect evaluation; never an SSA result. *)
  | Cload (Word_int,_), [address] -> read h address
  | _ -> Tuple_heap.operation h opcode args
