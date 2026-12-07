let compute n = match n with
  | 0 -> n + 11
  | 1 -> n * 17
  | 2 -> n + 23
  | 3 -> n * 29
  | 4 -> n + 31
  | n -> n * n
