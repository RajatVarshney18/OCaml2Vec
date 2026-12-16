module Box : sig
  type t
  val make : int -> t
  val read : t -> int
end = struct
  type t = int
  let[@inline never] make x = x
  let[@inline never] read x = x
end

let compute x y = Box.read (Box.make x) + y
