let[@inline never] combine a b c = a - b + c
let[@inline never] apply f x = f x
let[@inline never] apply2 f x y = f x y
let compute x y = let g = apply combine x in apply2 g y 7
