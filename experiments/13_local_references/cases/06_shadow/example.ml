let compute x y = let r = ref x in
  let inner = (let r = ref y in incr r; !r) in r := !r + inner; !r
