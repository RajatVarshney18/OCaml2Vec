let rec check n x = if n = 0 then (if x < 0 then raise Exit else x) else 1 + check (n-1) x
let compute x y = try check 3 x + y with Exit -> y
