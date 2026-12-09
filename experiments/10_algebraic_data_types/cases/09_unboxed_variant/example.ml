type t = Wrap of int [@@unboxed]
let compute x y = Wrap (x+y)
