let rec fold_left f acc = function
  | [] -> acc
  | h :: t -> fold_left f (f acc h) t

let compute x y = fold_left (fun a b -> a + a - b) 1 [x; y]
