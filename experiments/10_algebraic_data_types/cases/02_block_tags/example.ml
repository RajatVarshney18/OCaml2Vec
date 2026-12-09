type t = A of int | B of int * int | C of int
let compute x y = if x < 0 then A x else if y < 0 then B (x,y) else C y
