# Merge two mutable locals independently

```ocaml
let compute x y = let a = ref x in let b = ref y in
  (if x < y then (a := y; b := x) else a := x+y); !a - !b
```

See [actual Cmm/SSA](WALKTHROUGH.md) and [validation](dumps/validation/results.txt).
