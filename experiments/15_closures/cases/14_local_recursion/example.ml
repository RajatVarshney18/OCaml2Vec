let[@inline never] make x =
  let offset=x+1 in
  let rec f n = if n = 0 then offset else 1 + f (n-1) in f
let[@inline never] apply f y = f y
let compute x y = apply (make x) 3 + y
