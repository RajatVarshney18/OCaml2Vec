# Nested constructor allocations

```ocaml
type inner = I of int * int
type outer = O of inner | P of int
let compute x y = O (I (x,y))
```

See [actual Cmm and SSA](WALKTHROUGH.md) and [validation](dumps/validation/results.txt).
