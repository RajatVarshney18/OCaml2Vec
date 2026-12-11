exception E of int
let compute x y = try raise (E x) with
  E n when n < 0 -> y | E n -> n+y
