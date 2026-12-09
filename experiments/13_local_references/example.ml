let compute x y = let r = ref x in r := !r + y; !r
