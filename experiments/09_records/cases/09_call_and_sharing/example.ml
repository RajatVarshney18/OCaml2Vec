type point = { x : int; y : int }
let[@inline never] make x y = { x; y }
let compute x y = let p = make x y in p.x + p.y + p.x
