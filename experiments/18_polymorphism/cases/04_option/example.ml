let[@inline never] default d = function None -> d | Some a -> a
let compute x y =
  let a = default y (if x < 0 then None else Some x) in
  let p = default (x,y) (if y < 0 then None else Some (y,x)) in
  a - fst p
