exception E of int
let compute x y = try if x < 0 then raise (E x) else x + y
  with E n -> n + y
