type t = Empty | Stop | A of int | B of int * int | C of int
let[@inline never] read = function Empty -> 10 | Stop -> 20 | A n -> n | B (x,y) -> x+y | C n -> n+1
let compute x y = read (if x = 0 then Empty else if y = 0 then Stop else if x < 0 then A x else if y < 0 then B (x,y) else C y)
