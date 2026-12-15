let[@inline never] twice f y = f y; f y
let compute x y =
  let r = ref x in
  twice (fun z -> r := !r + z) y;
  !r
