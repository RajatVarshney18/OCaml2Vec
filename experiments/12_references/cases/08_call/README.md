# A direct call mutates the shared cell

```ocaml
let[@inline never] set (r : int ref) y = r := y
let compute r y = set r y; !r
```

See [actual Cmm/SSA](WALKTHROUGH.md) and [validation](dumps/validation/results.txt).
