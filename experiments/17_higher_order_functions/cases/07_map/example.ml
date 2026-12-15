let rec map f = function
  | [] -> []
  | h :: t -> f h :: map f t

let rec sum = function
  | [] -> 0
  | h :: t -> h + sum t

let compute x y =
  let xs = if x < 0 then [] else [x; y; x + y] in
  sum (map (fun a -> a + y) xs)
