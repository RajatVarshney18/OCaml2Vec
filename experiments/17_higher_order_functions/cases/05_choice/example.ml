let[@inline never] apply f x = f x
let compute x y =
  let f = if x < 0 then (fun z -> z + x) else (fun z -> z - x) in
  apply f y
