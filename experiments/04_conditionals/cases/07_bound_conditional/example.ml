let compute x y =
  let selected = if x < y then x + y else x * y in
  selected * selected
