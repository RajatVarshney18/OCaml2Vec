let compute x y =
  (if x < y then x else y) + (if x = y then x + y else x * y)
