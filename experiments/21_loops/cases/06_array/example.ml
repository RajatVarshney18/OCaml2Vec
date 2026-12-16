let compute x y = let a = [| x; y; x - y |] in for i = 0 to Array.length a - 1 do a.(i) <- a.(i) + i done; a.(1) + a.(2)
