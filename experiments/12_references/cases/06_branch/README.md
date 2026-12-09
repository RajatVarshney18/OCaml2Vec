# Conditional effect with an empty else branch

```ocaml
let compute (r : int ref) y =
  (if y > 0 then r := !r + y); !r
```

See [actual Cmm/SSA](WALKTHROUGH.md) and [validation](dumps/validation/results.txt).
