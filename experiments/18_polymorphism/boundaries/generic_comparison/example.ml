let[@inline never] id x = x
let compute x y = if id (x < y) then id x else id y
