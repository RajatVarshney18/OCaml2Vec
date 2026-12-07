let compute x y =
  if x < 0 then
    (if y < 0 then x + y else x * x)
  else
    (if y < 0 then y * y else x * y)
