let rec add_each delta = function
  | [] -> []
  | head :: tail -> (head + delta) :: add_each delta tail
let compute x xs = add_each x xs
