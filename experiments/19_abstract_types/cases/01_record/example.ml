module Box : sig
  type t
  val make : int -> t
  val read : t -> int
end = struct
  type t = { value : int }
  let[@inline never] make x = { value = x }
  let[@inline never] read b = b.value
end

let compute x y = Box.read (Box.make x) + y
