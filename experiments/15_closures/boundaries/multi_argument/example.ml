let[@inline never] make x =
  let offset = x+1 in fun y z -> offset+y+z
let compute x y = let f = make x in f y y
