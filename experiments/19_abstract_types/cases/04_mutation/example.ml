module Counter : sig
  type t
  val make : int -> t
  val add : t -> int -> unit
  val read : t -> int
end = struct
  type t = int ref
  let[@inline never] make x = ref x
  let[@inline never] add r n = r := !r + n
  let[@inline never] read r = !r
end

let compute x y =
  let c = Counter.make x in
  let alias = c in
  Counter.add alias y;
  Counter.read c
