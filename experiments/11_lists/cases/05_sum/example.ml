let rec sum = function [] -> 0 | head :: tail -> head + sum tail
let compute _x xs = sum xs
