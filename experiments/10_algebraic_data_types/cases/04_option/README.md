# Option: immediate None and tag-zero Some

```ocaml
let[@inline never] read = function None -> 0 | Some x -> x + 1
let compute x y = read (if x < 0 then None else Some y)
```

See [actual Cmm and SSA](WALKTHROUGH.md) and [validation](dumps/validation/results.txt).
