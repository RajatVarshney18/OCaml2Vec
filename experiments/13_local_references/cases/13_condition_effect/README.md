# Mutation in the condition is visible on both edges

```ocaml
let compute x y = let r = ref x in
  (if (incr r; y > 0) then r := !r + y); !r
```

[Actual Cmm and SSA](WALKTHROUGH.md), [validation](dumps/validation/results.txt).
