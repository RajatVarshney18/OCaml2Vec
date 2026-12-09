# The unchanged path contributes its old value

```ocaml
let compute x y = let r = ref x in (if y > 0 then r := x+y); !r
```

See [actual Cmm/SSA](WALKTHROUGH.md) and [validation](dumps/validation/results.txt).
