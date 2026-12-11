let[@inline never] apply f y = f y
let compute x y =
  let r = ref x in let f z = r := !r+z; !r in
  let a = apply f y in let b = apply f x in a+b
