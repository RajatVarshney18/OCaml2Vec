let[@inline never] combine a b c = a - b + c
let[@inline never] apply f x = f x
let compute x y = let g = combine x y in apply g 7
