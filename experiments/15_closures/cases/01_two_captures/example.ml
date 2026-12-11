let[@inline never] make x y =
  let a = x+1 and b = y+2 in fun z -> a+b+z
let[@inline never] apply f y = f y
let compute x y = apply (make x y) y
