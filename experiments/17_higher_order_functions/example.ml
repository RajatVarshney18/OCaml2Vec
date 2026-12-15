let[@inline never] apply_twice f x = f (f x)
let increment x = x + 1

let compute x y = apply_twice increment x + y
