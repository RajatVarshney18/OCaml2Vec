let[@inline never] combine a b c = a - b + c
let[@inline never] apply3 f a b c = f a b c
let compute x y = apply3 combine x y 7
