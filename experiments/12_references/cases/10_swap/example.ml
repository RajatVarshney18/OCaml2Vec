let compute (r : int ref) (s : int ref) =
  let old = !r in r := !s; s := old
