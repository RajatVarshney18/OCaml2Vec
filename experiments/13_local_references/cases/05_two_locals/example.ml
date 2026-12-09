let compute x y = let a = ref x in let b = ref y in
  (if x < y then (a := y; b := x) else a := x+y); !a - !b
