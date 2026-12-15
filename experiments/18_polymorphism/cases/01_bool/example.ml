let[@inline never] id x = x
let compute (x : int) y = if id (x < y) then id x else id y
