# Safe head access with an empty-list default

```ocaml
let compute default xs = match xs with [] -> default | head :: _ -> head
```

See [actual Cmm and SSA](WALKTHROUGH.md) and [validation results](dumps/validation/results.txt).

The empty branch returns the provided default; the other branch reads field zero. Expected new cells: 0. Empty input must never cause a field load.

Compiler setup, supported scope and test protocol: [main report](../../README.md).
