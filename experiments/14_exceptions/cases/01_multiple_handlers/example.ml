let compute x y = try
  if x < 0 then raise Exit else if y = 0 then raise Not_found else x + y
  with Exit -> y | Not_found -> x
