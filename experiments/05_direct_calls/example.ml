let[@inline never] add x y = x + y
let[@inline never] square x = x * x
let direct x y = add x y
let nested x y = square (add x y)
let bound x y = let n = add x y in n * n
let branches x y = if x < y then add x y else square x
let operands x y = add (square x) (square y)
let discarded x y = let _ = square x in add x y
let constants x y = add (add x 7) y
