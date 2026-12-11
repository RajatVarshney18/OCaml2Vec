let[@inline never] make_adder x =
  let offset = x + 1 in
  fun y -> offset + y
let[@inline never] apply f y = f y
let compute x y = apply (make_adder x) y
