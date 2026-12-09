let rec positives = function
  | [] -> []
  | head :: tail -> if head > 0 then head :: positives tail else positives tail
let compute _x xs = positives xs
