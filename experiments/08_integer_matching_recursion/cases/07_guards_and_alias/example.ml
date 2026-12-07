let compute n = match n with
  | (0 | 1) as small -> small + 10
  | x when x < 0 -> x * x
  | x when x < 10 -> x + 2
  | x -> x + 3
