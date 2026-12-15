let[@inline never] head d = function [] -> d | h :: _ -> h
let compute x y =
  let a = head y (if x < 0 then [] else [x]) in
  a - snd (head (x,x) [(x,y)])
