# Local SSA state and heap effects compose

```ocaml
let[@inline never] make x = ref x
let compute x y =
  let heap = make x in let local = ref !heap in
  (if y > 0 then local := !local + y); heap := !local; !heap
```

[Actual Cmm and SSA](WALKTHROUGH.md), [validation](dumps/validation/results.txt).
