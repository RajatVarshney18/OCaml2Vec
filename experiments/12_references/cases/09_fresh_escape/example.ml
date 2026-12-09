let[@inline never] make x = ref x
let compute x y = let r = make x in r := !r + y; r
