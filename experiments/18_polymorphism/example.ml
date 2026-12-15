let[@inline never] id x = x

let compute x y =
  let a = id x in
  let p = id (x, y) in
  a - snd p
