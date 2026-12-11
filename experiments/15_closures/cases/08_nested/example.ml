let[@inline never] make x =
  let a=x+1 in fun y -> let b=a+y in fun z -> b+z
let[@inline never] apply f y = f y
let compute x y =
  let outer = make x in let inner = apply outer y in apply inner x
