let[@inline never] const x _ = x
let compute (x : int) y = if const (x < y) x then const x (x,y) else y
