# Read without mutation

```ocaml
let compute (r : int ref) y = !r + y
```

See [actual Cmm/SSA](WALKTHROUGH.md) and [validation](dumps/validation/results.txt).
