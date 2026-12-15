let rec filter p = function
  | [] -> []
  | h :: t -> if p h then h :: filter p t else filter p t

let rec sum = function
  | [] -> 0
  | h :: t -> h + sum t

let compute x y = sum (filter (fun a -> a > 0) [x; y; x - y])
