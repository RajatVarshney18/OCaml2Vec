let rec contains (x : int) = function
  | [] -> false
  | head :: tail -> head = x || contains x tail
let compute x xs = contains x xs
