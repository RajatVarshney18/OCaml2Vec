let[@inline never] choose x =
  if x < 0 then (fun y -> x+y) else (fun y -> x-y)
let[@inline never] apply f y = f y
let compute x y = apply (choose x) y
