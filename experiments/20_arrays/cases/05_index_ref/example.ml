let compute x y = let a = [| x; y; x - y |] in let i = ref (x land 1) in let v = a.(!i) in incr i; a.(!i) <- v; a.(1) - a.(2)
