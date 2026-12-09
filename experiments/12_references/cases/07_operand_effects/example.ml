let compute (r : int ref) y =
  (r := y; !r) + (r := !r + 1; !r)
