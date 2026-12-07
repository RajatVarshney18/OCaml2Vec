let rec compute n =
  match n with
  | n when n <= 0 -> 0
  | n -> n + compute (n - 1)
