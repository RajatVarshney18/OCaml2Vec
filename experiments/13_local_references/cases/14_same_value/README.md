# Equal incoming values can reuse an operand

```ocaml
let compute x y = let r = ref x in
  (if x > 0 then r := y else r := y); !r
```

[Actual Cmm and SSA](WALKTHROUGH.md), [validation](dumps/validation/results.txt).
