let[@inline never] checked x y = if y < 0 then raise Exit else x - y
let[@inline never] apply f x = f x
let compute x y = let g = apply checked x in try apply g y with Exit -> x
