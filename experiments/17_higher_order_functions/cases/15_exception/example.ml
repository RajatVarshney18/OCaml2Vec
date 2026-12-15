let[@inline never] run f x = try f x with Exit -> x
let compute x y = run (fun z -> if z < 0 then raise Exit else z + y) x
