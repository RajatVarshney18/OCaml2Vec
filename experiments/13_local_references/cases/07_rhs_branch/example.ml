let compute x y = let r = ref x in
  r := (if y > 0 then !r+y else !r-y); !r
