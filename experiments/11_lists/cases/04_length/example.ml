let rec length = function [] -> 0 | _ :: tail -> 1 + length tail
let compute _x xs = length xs
