let[@inline never] make x =
  let offset=x+1 in
  let[@inline never] add y = offset+y in add
let compute x y = let f = make x in f y
