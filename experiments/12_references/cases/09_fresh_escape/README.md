# Heap-backed local reference returned to the caller

```ocaml
let[@inline never] make x = ref x
let compute x y = let r = make x in r := !r + y; r
```

See [actual Cmm/SSA](WALKTHROUGH.md) and [validation](dumps/validation/results.txt).
