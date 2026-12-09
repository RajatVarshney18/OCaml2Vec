# Immediate constructors, no allocation

```ocaml
type color = Red | Green | Blue
let compute x y = if x < 0 then Red else if y < 0 then Green else Blue
```

See [actual Cmm and SSA](WALKTHROUGH.md) and [validation](dumps/validation/results.txt).
