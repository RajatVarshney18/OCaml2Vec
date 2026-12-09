# Effects inside arithmetic operands

```ocaml
let compute (r : int ref) y =
  (r := y; !r) + (r := !r + 1; !r)
```

See [actual Cmm/SSA](WALKTHROUGH.md) and [validation](dumps/validation/results.txt).
