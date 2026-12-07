let compute x y =
  let sum = x + y in
  if x >= y then
    let sum = sum * x in sum * sum
  else
    let sum = sum * y in sum * sum
