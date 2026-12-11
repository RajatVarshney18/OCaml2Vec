let compute x y = let r = ref x in
  (try (if x < 0 then raise Exit; r := x+y) with Exit -> r := y); !r
