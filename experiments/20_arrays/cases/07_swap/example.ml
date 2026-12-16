let compute x y = let a = [| x; y |] in let i = x land 1 in let j = 1 - i in let t = a.(i) in a.(i) <- a.(j); a.(j) <- t; a.(0) - a.(1)
