let compute x y =
  let _ = if x < y then (let _ = x * x in ()) in
  x + y
