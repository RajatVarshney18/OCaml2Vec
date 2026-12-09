# A direct call supplies the next local value

```ocaml
let[@inline never] add x y = x+y
let compute x y = let r = ref x in r := add !r y; !r
```

See [actual Cmm/SSA](WALKTHROUGH.md) and [validation](dumps/validation/results.txt).
