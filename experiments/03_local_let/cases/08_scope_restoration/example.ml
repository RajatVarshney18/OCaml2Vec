let compute x y =
  let value = x + y in
  let inner =
    let value = value * y in
    value * value
  in
  inner + value
