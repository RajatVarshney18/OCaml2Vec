let[@inline never] apply f x = f x
let compute x y = apply (fun z -> x - z) y
