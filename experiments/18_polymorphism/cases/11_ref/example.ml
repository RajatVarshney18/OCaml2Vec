let[@inline never] cell x = ref x
let compute x y =
  let a = cell x and b = cell (x,y) in
  a := y;
  !a - fst !b
