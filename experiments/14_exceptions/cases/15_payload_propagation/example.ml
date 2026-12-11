exception E of int
let compute x y = if x < 0 then raise (E (x+y)) else x+y
