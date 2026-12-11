let[@inline never] apply f y = f y
let compute x y =
  let r = ref x in let old = !r in
  let f z = old+z in r := y; apply f y
