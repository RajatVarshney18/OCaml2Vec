# Discarded inner scope retains updates to outer locals

```ocaml
let compute x y = let outer = ref x in
  (let inner = ref y in incr inner; outer := !outer + !inner); !outer
```

[Actual Cmm and SSA](WALKTHROUGH.md), [validation](dumps/validation/results.txt).
