# Explicit unboxed variant has no block

```ocaml
type t = Wrap of int [@@unboxed]
let compute x y = Wrap (x+y)
```

See [actual Cmm and SSA](WALKTHROUGH.md) and [validation](dumps/validation/results.txt).
