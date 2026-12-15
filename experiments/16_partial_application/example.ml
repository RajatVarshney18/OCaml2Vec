let[@inline never] add x y = x + y
let[@inline never] apply f x = f x
let compute x y =
  let add_x = add x in
  apply add_x y
