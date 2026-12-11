let compute x y = try
  if x < 0 then raise Not_found else if y = 0 then raise Exit else x+y
  with Exit -> x
