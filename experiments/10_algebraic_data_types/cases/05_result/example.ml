let[@inline never] read = function Ok x -> x + 1 | Error y -> y - 1
let compute x y = read (if x < 0 then Error y else Ok x)
