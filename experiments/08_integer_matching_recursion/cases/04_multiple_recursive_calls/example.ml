let rec compute n = match n with
  | 0 | 1 -> n
  | n -> compute (n - 1) + compute (n - 2)
