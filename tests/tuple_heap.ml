(* Test-only abstract heap shared by tuple, record and variant validation. Addresses are deterministic handles, not native
   addresses. Fields retain full machine words; no GC or mutation is modeled. *)
type t = { words : (int64,int64) Hashtbl.t; sizes : (int64,int) Hashtbl.t; mutable next : int64 }
let create () = {words=Hashtbl.create 32; sizes=Hashtbl.create 16; next=4096L}
let allocate h header fields =
  let n = List.length fields in
  if n = 0 || Int64.shift_right_logical header 10 <> Int64.of_int n ||
     Int64.logand header 1023L > 245L then failwith "unexpected constructor block header";
  let base = Int64.add h.next 8L in
  Hashtbl.add h.words h.next header;
  List.iteri (fun i value -> Hashtbl.add h.words (Int64.add base (Int64.of_int (8*i))) value) fields;
  Hashtbl.add h.sizes base n;
  h.next <- Int64.add base (Int64.of_int (8*n)); base
let operation h op args = match op,args with
  | Cmm.Calloc, header::fields -> allocate h header fields
  | Cadda, [base; offset] -> Int64.add base offset
  | Cload (Byte_unsigned,_), [address] ->
      let aligned = Int64.logand address (-8L) in
      let shift = 8 * Int64.to_int (Int64.sub address aligned) in
      Int64.logand (Int64.shift_right_logical (Hashtbl.find h.words aligned) shift) 255L
  | Cload (Word_val,_), [address] -> Hashtbl.find h.words address
  | _ -> failwith "unsupported test heap operation"
let pair h x y = allocate h 2048L [x;y]
let rec render h word =
  if Int64.logand word 1L = 1L then string_of_int (Arithmetic_support.untag word)
  else let n = Hashtbl.find h.sizes word in
    "(" ^ String.concat "," (List.init n (fun i ->
      render h (Hashtbl.find h.words (Int64.add word (Int64.of_int (8*i)))))) ^ ")"
