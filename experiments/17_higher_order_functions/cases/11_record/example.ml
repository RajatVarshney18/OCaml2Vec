type operation = { run : int -> int }
let[@inline never] invoke op x = op.run x
let compute x y = invoke { run = (fun z -> x - z) } y
