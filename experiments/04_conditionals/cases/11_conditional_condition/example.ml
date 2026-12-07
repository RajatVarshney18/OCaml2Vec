let compute x y =
  if (if x < y then x + y else x * y) < 0 then x else y
