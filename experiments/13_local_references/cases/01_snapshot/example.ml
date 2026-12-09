let compute x y = let r = ref x in let old = !r in incr r; r := !r + y; old + !r
