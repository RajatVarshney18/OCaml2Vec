# Dynamic list literal: two linked allocations

```ocaml
let compute x _xs = [x; x + 1]
```

See [actual Cmm and SSA](WALKTHROUGH.md) and [validation results](dumps/validation/results.txt).

The compiler allocates the singleton tail first, then the outer cell. Expected new cells: 2, regardless of input list length. The input list is deliberately unused.

Compiler setup, supported scope and test protocol: [main report](../../README.md).
