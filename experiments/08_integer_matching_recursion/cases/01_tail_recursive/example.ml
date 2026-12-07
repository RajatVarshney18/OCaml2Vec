let rec loop n acc =
  match n with
  | 0 -> acc
  | n -> loop (n - 1) (acc + n)
let compute n = loop n 0
