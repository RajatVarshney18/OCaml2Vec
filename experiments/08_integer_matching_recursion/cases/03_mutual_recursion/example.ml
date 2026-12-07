let rec even n = match n with 0 -> true | n -> odd (n - 1)
and odd n = match n with 0 -> false | n -> even (n - 1)
let compute n = if even n then 1 else 0
