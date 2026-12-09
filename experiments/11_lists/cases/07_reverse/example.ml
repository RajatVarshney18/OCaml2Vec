let rec reverse_into acc = function
  | [] -> acc
  | head :: tail -> reverse_into (head :: acc) tail
let compute _x xs = reverse_into [] xs
