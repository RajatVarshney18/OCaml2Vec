let compute x y = let a = ref x in
  let b = ref (a := !a + y; !a) in incr b; !a + !b
