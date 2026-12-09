# Nested branch merges

```ocaml
let compute x y = let r = ref x in
  (if x > 0 then (if y > 0 then r := x+y else r := x-y) else r := y); !r
```

See [actual Cmm/SSA](WALKTHROUGH.md) and [validation](dumps/validation/results.txt).
