let compute x y = let a = if x < 0 then [| y |] else [| x; y |] in Array.length a
