type 'a item = Empty | Item of 'a
let[@inline never] get d = function Empty -> d | Item x -> x
let compute x y =
  let a = get x (if y < 0 then Empty else Item y) in
  a - fst (get (x,y) (Item (y,x)))
