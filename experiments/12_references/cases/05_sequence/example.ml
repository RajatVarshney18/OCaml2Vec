let compute (r : int ref) y =
  incr r; let before = !r in r := !r + y; before + !r
