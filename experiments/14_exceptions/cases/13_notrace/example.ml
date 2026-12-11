let compute x y = try if x < 0 then raise_notrace Exit else x+y
  with _ -> y
