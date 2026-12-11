let[@inline never] change r x = r := x; if x < 0 then raise Exit
let compute x y = let r = ref x in
  try change r y; !r with Exit -> !r
