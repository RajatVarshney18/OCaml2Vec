let compute x i =
  let a = [| x; x + 1; x + 2 |] in
  a.(i) <- a.(i) + 10;
  a.(i)
