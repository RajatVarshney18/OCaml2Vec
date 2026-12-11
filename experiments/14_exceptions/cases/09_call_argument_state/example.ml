let[@inline never] check x = if x < 0 then raise Exit else x
let compute x y = let r = ref x in
  try check (r := y; x) + !r with Exit -> !r
