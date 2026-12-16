let compute x i = let a = [| x; x + 1 |] in try a.(i) <- 7; a.(i) with _ -> a.(0)
