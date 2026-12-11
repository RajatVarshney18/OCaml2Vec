exception Stop
exception E of int
let compute x y = try
  if x < 0 then raise Stop else if y = 0 then raise (E x) else x+y
  with Stop -> y | E n -> n
