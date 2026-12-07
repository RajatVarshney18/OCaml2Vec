type point = { x : int; y : int }
let compute x y = if x < y then { x; y } else { x = y; y = x }
