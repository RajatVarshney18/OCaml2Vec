let[@inline never] fail x = if x < 0 then raise Exit else raise Not_found
let compute x y = try fail x + y with Exit -> x | Not_found -> y
