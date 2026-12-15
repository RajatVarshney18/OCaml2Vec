let[@inline never] add x y = x + y
let[@inline never] apply f x = f x
let compute x y = try let g = add (if x < 0 then raise Exit else x) in apply g y with Exit -> y
