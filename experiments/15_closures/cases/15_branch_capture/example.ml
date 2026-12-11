let[@inline never] apply f y = f y
let compute x y =
  let chosen = if x < 0 then y else x in
  let f z = chosen+z in apply f y
