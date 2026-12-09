# A phi selects which cell is updated

```ocaml
let compute (r : int ref) y =
  let selected = if y > 0 then r else ref y in
  selected := !selected + 1; !r + !selected
```

See [actual Cmm/SSA](WALKTHROUGH.md) and [validation](dumps/validation/results.txt).
