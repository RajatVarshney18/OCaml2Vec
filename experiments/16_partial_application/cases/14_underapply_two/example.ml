let[@inline never] combine a b c = a - b + c
let[@inline never] apply2 f x y = f x y
let[@inline never] apply f x = f x
let compute x y = let g = apply2 combine x y in apply g 7
