# Operand effects and captured values preserve evaluation order

```ocaml
let compute x y = let r = ref x in
  let value = (r := y; !r) + (incr r; !r) in value + !r
```

See [actual Cmm/SSA](WALKTHROUGH.md) and [validation](dumps/validation/results.txt).
