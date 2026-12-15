let[@inline never] apply f x = f x
let[@inline never] make x = let offset = x + 1 in fun a -> a - offset
let compute x y = apply (make x) y
