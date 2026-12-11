let compute x y = let r = ref x in
  (if x > 0 then r := y else r := y); !r
