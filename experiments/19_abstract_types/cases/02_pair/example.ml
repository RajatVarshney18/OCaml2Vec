module Box : sig
  type t
  val make : int -> t
  val read : t -> int
end = struct
  type t = int * int
  let[@inline never] make x = (0, x)
  let[@inline never] read b = snd b
end

let compute x y = Box.read (Box.make x) + y
