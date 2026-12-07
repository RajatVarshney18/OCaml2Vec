let compute n = match n with
  | 0 | 2 -> n + 1
  | 1 | 3 -> n * n
  | 4 -> n + 7
  | 5 -> n * 11
  | n -> n + 9
