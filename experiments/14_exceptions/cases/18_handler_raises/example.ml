let compute x y = try
  if x < 0 then raise Exit else x+y
  with Exit -> raise Not_found
