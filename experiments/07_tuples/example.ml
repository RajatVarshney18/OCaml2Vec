let[@inline never] pair x y = (x, y)
let first p = fst p
let second p = snd p
let sum (x, y) = x + y
let triple x y = (x, y, x + y)
let nested x y = ((x, y), (y, x))
let mixed (x : int) (y : int) = (x, x < y)
let swap (x, y) = (y, x)
let bound x y = let p = pair x y in fst p + snd p
let choose (x : int) (y : int) = if x < y then (x,y) else (y,x)
let eliminated x y = let (a,b) = (x,y) in a+b
