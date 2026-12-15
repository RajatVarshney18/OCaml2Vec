let rec map f = function
  | [] -> []
  | h :: t -> f h :: map f t

let rec sum = function
  | [] -> 0
  | h :: t -> h + sum t

let compute x y =
  let pairs = map (fun a -> a,y) [x; y] in
  sum (map (fun p -> fst p - snd p) pairs)
