let[@inline never] apply f y = f y
let compute x y =
  let pair = (x,y) in
  let f z = let a,b = pair in a+b+z in apply f x
