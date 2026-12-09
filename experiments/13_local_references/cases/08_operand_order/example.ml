let compute x y = let r = ref x in
  let value = (r := y; !r) + (incr r; !r) in value + !r
