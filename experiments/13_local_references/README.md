# Sequential local update

```ocaml
let compute x y = let r = ref x in r := !r + y; !r
```

See [actual Cmm/SSA](WALKTHROUGH.md) and [validation](dumps/validation/results.txt).
