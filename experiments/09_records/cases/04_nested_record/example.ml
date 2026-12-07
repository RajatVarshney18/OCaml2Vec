type point = { x : int; y : int }
type box = { point : point; active : bool }
let compute x y = { point = { x; y }; active = x < y }
