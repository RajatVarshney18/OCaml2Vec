let[@inline never] run pair z =
  let f, g = pair in f (g z)
let compute x y = run ((fun z -> x + z), (fun z -> z - y)) x
