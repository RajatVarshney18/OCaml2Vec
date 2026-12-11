let[@inline never] run f y = f y; ()
let compute x y =
  let r = ref x in let f z = r := !r+z in
  run f y; !r
