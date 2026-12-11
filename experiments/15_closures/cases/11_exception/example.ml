let[@inline never] apply f y = f y
let compute x y =
  let f z = if z < 0 then raise Exit else x+z in
  try apply f y with Exit -> x
