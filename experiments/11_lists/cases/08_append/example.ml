let rec append left right = match left with
  | [] -> right
  | head :: tail -> head :: append tail right
let compute _x xs = append xs xs
