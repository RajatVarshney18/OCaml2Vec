type inner = I of int * int
type outer = O of inner | P of int
let compute x y = O (I (x,y))
