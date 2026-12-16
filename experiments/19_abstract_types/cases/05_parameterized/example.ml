module Box : sig
  type 'a t
  val make : 'a -> 'a t
  val read : 'a t -> 'a
end = struct
  type 'a t = { value : 'a }
  let[@inline never] make value = { value }
  let[@inline never] read b = b.value
end

let compute x y = Box.read (Box.make x) - snd (Box.read (Box.make (x,y)))
