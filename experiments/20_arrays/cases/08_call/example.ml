let[@inline never] set (a : int array) i v = a.(i) <- v
let compute x i = let a = [| x; x+1 |] in set a i 7; a.(0) - a.(1)
