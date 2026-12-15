let rec map f = function
  | [] -> []
  | h :: t -> f h :: map f t

let rec sum = function
  | [] -> 0
  | h :: t -> h + sum t

let[@inline never] add a b = a + b
let compute x y = sum (map (add x) [x; y])
