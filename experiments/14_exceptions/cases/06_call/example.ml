let[@inline never] check x = if x < 0 then raise Exit else x
let compute x y = try check x + y with Exit -> y
