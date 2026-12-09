# Both branches assign different values

```ocaml
let compute x y = let r = ref x in (if y > 0 then r := x+y else r := x-y); !r
```

See [actual Cmm/SSA](WALKTHROUGH.md) and [validation](dumps/validation/results.txt).
