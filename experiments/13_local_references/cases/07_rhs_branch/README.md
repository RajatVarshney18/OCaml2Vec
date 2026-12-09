# Assignment receives a value-producing conditional

```ocaml
let compute x y = let r = ref x in
  r := (if y > 0 then !r+y else !r-y); !r
```

See [actual Cmm/SSA](WALKTHROUGH.md) and [validation](dumps/validation/results.txt).
