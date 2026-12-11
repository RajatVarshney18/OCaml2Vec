exception E of int
let[@inline never] check x = if x < 0 then raise Exit else x
let compute x y = try raise (E (check x)) with Exit -> y | E n -> n+y
