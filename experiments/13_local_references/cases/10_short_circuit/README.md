# Short-circuit static exits preserve mutable state

```ocaml
let compute x y = let r = ref x in
  let flag = (incr r; x > 0) || (r := y; y > 0) in
  if flag then !r else !r + 1
```

See [actual Cmm/SSA](WALKTHROUGH.md) and [validation](dumps/validation/results.txt).
