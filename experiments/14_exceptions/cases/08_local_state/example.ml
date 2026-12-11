let compute x y = let r = ref x in
  try (if x < 0 then (r := y; raise Exit) else (r := x+y; raise Exit))
  with Exit -> !r
