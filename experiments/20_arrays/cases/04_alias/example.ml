let compute x i = let a = [| x; x + 1 |] in let b = a in b.(i) <- x - 1; a.(i)
