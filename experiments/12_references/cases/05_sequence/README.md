# Ordered updates and distinct reads

```ocaml
let compute (r : int ref) y =
  incr r; let before = !r in r := !r + y; before + !r
```

See [actual Cmm/SSA](WALKTHROUGH.md) and [validation](dumps/validation/results.txt).
