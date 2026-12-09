type t = Point of { x:int; y:int } | Single of int
let[@inline never] read = function Point {x;y} -> x+y | Single n -> n
let compute x y = read (if x < 0 then Single y else Point {x;y})
