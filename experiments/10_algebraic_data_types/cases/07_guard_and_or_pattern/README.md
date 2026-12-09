# Guard fallthrough and shared payload patterns

```ocaml
type t = A of int | B of int | Empty
let[@inline never] read = function A n when n < 0 -> 0 | A n | B n -> n+1 | Empty -> 2
let compute x y = read (if x = 0 then Empty else if y < 0 then A x else B y)
```

See [actual Cmm and SSA](WALKTHROUGH.md) and [validation](dumps/validation/results.txt).
