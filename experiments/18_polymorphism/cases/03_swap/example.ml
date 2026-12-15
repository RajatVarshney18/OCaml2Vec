let[@inline never] swap p = let a,b = p in b,a
let compute x y =
  let flag, a = swap (x, x < y) in
  let b, pair = swap ((x,y), y) in
  if flag then a - b else snd pair
