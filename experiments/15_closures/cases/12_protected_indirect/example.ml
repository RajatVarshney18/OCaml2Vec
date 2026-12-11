let[@inline never] protected f y = try f y with Exit -> y
let compute x y =
  let f z = if x < 0 then raise Exit else x+z in protected f y
