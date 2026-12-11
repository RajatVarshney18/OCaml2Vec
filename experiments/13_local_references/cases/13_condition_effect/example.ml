let compute x y = let r = ref x in
  (if (incr r; y > 0) then r := !r + y); !r
