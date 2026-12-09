# Discarded switch arms carry updated local state

```ocaml
let compute x y = let r = ref y in
  (match x with 0 -> r := y+1 | 1 -> r := y+3 | 2 -> r := y-2 | 3 -> r := y*2 | 4 -> r := y+7 | _ -> ()); !r
```

See [actual Cmm/SSA](WALKTHROUGH.md) and [validation](dumps/validation/results.txt).
