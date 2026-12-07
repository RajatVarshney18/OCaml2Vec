let compute n =
  let selected = match n with 0 -> n + 2 | 1 -> n * 3 | _ -> n + 4 in
  selected * selected
