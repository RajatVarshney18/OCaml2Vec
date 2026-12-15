let[@inline never] add x y = x + y
let[@inline never] apply f x = f x
let compute x y =
  let r = ref x in
  let g = add (r := !r + 1; !r) in
  r := y; apply g !r
