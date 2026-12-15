type 'a tree = Leaf of 'a | Node of 'a tree * 'a tree
let rec count = function Leaf _ -> 1 | Node (l,r) -> count l + count r
let compute (x : int) y =
  let t = if x < y then Leaf x else Node (Leaf x, Leaf y) in
  count t + count (Leaf (x,y))
