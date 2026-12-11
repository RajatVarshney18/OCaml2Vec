let[@inline never] make_adder x =
  let offset = x + 1 in
  fun y -> offset + y
let[@inline never] apply f y = f y
let compute x y =
  let f = make_adder x and g = make_adder y in
  apply f y - apply g x
