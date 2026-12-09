let compute (r : int ref) y =
  let selected = if y > 0 then r else ref y in
  selected := !selected + 1; !r + !selected
