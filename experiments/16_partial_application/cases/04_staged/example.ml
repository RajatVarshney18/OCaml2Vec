let[@inline never] combine a b c = a - b + c
let[@inline never] apply f x = f x
let compute x y = let g = apply combine x in let h = apply g y in apply h 7
