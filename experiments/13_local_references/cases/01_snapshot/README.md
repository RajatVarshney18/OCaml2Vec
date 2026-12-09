# Immutable snapshot survives later assignments

```ocaml
let compute x y = let r = ref x in let old = !r in incr r; r := !r + y; old + !r
```

See [actual Cmm/SSA](WALKTHROUGH.md) and [validation](dumps/validation/results.txt).
