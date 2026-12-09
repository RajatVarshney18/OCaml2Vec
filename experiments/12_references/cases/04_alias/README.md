# Two names share one cell

```ocaml
let compute (r : int ref) y = let alias = r in alias := y; !r
```

See [actual Cmm/SSA](WALKTHROUGH.md) and [validation](dumps/validation/results.txt).
