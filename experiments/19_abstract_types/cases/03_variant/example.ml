module Box : sig
  type t
  val make : int -> t
  val read : t -> int
end = struct
  type t = Missing | Present of int
  let[@inline never] make x = if x < 0 then Missing else Present x
  let[@inline never] read = function Missing -> 0 | Present x -> x
end

let compute x y = Box.read (Box.make x) + y
