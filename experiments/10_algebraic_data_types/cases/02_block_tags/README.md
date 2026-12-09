# Nonzero block tags and multiple fields

```ocaml
type t = A of int | B of int * int | C of int
let compute x y = if x < 0 then A x else if y < 0 then B (x,y) else C y
```

See [actual Cmm and SSA](WALKTHROUGH.md) and [validation](dumps/validation/results.txt).
