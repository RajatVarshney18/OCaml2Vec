let[@inline never] id x = x
let[@inline never] apply f x = f x
let compute x y = apply (id (fun z -> x - z)) (id y)
