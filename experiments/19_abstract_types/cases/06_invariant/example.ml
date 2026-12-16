module Box : sig
  type t
  val make : int -> t
  val read : t -> int
end = struct
  type t = int
  let[@inline never] make x = if x < 0 then raise Exit else x
  let[@inline never] read x = x
end

let compute x y = try Box.read (Box.make x) with Exit -> y
