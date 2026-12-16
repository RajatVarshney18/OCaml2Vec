let compute x i = let a = [| x; x + 1 |] in a.(i) <- 7; a.(0) - a.(1)
