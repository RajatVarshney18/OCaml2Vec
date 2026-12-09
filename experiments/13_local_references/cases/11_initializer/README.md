# Initializer effects persist in the outer mutable local

```ocaml
let compute x y = let a = ref x in
  let b = ref (a := !a + y; !a) in incr b; !a + !b
```

See [actual Cmm/SSA](WALKTHROUGH.md) and [validation](dumps/validation/results.txt).
