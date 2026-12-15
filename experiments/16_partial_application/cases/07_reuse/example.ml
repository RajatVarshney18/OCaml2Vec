let[@inline never] add x y = x + y
let[@inline never] apply f x = f x
let compute x y = let g = add x in apply g y - apply g 3
