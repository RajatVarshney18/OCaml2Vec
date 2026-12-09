# Tail access returns the existing tail

```ocaml
let compute _x xs = match xs with [] -> [] | _ :: tail -> tail
```

See [actual Cmm and SSA](WALKTHROUGH.md) and [validation results](dumps/validation/results.txt).

The nonempty branch reads field one at byte offset 8. Empty input returns immediate 1. Expected new cells: 0. Both native and abstract-heap checks require pointer sharing.

Compiler setup, supported scope and test protocol: [main report](../../README.md).
