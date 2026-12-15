let[@inline never] apply2 f x y = f x y
let[@inline never] make x = let offset = x + 1 in fun y -> offset - y
let compute x y = apply2 make x y
