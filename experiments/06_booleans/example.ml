let conjunction a b = a && b
let disjunction a b = a || b
let negate a = not a
let choose a b = if a then b else not b
let nested a b c = (a && b) || c
let bound a b = let both = a && b in not both
let equal (x : int) (y : int) = x = y
let unequal (x : int) (y : int) = x <> y
let less (x : int) (y : int) = x < y
let less_equal (x : int) (y : int) = x <= y
let greater (x : int) (y : int) = x > y
let greater_equal (x : int) (y : int) = x >= y
let[@inline never] positive x = x > 0
let and_call a x = a && positive x
let or_call a x = a || positive x
let compare_and x y = x < y && x > 0
let compare_or x y = x < y || y > 0
let constant_false a = false && a
let constant_true a = true || a
let boolean_condition x y =
  if (if x < y then x = 0 else y = 0) then x + y else x * y
