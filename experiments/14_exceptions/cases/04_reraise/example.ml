let compute x y = try
  (try if x < 0 then raise Exit else x + y with e -> raise e)
  with Exit -> y
