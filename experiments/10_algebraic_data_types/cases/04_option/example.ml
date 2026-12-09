let[@inline never] read = function None -> 0 | Some x -> x + 1
let compute x y = read (if x < 0 then None else Some y)
