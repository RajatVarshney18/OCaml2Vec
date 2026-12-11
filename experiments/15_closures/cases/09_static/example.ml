let[@inline never] apply f y = f y
let compute x y = apply (fun z -> z+1) (x+y)
