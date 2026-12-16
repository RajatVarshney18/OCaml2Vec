let compute x y = let r = ref x in let i = ref 0 in
  while !i < 3 do r := !r + y; incr i done; !r
