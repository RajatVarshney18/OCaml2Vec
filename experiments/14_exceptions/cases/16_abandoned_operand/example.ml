let[@inline never] fail x = if x < 0 then raise Exit else x
let compute x y = let r = ref x in
  try (r := y; !r) + fail x with Exit -> !r
