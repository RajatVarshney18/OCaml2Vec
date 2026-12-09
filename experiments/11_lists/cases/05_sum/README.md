# Recursive sum and tagged arithmetic

```ocaml
let rec sum = function [] -> 0 | head :: tail -> head + sum tail
let compute _x xs = sum xs
```

See [actual Cmm and SSA](WALKTHROUGH.md) and [validation results](dumps/validation/results.txt).

Recursive Capply traverses the tail; the actual operand evaluation order is preserved before tagged addition. Expected new cells: 0. Boundary contents exercise integer wraparound.

Compiler setup, supported scope and test protocol: [main report](../../README.md).
