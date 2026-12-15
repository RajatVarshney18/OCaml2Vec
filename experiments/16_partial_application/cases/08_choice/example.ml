let[@inline never] add x y = x + y
let[@inline never] sub x y = x - y
let[@inline never] apply f x = f x
let compute x y = let f = if x < 0 then add else sub in apply (apply f x) y
