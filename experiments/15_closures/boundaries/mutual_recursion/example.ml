let[@inline never] make x =
  let offset = x+1 in
  let rec f n = if n = 0 then offset else 1 + g (n-1)
  and g n = if n = 0 then offset+1 else 2 + f (n-1) in f
let compute x y = let f = make x in f 3 + y
