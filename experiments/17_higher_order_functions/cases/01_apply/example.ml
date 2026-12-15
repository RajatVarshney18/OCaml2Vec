let[@inline never] apply f x = f x
let double x = x + x
let compute x y = apply double x - y
