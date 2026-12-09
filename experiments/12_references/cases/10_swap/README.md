# Swap with distinct and aliased arguments

```ocaml
let compute (r : int ref) (s : int ref) =
  let old = !r in r := !s; s := old
```

See [actual Cmm/SSA](WALKTHROUGH.md) and [validation](dumps/validation/results.txt).
