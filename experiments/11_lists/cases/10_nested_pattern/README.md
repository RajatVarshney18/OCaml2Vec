# Empty, singleton and two-or-more-element patterns

```ocaml
let compute default xs = match xs with
  | [] -> default
  | [only] -> only
  | first :: second :: _ -> first + second
```

See [actual Cmm and SSA](WALKTHROUGH.md) and [validation results](dumps/validation/results.txt).

The compiler checks the outer list and then its tail to distinguish zero, one and at least two elements. Expected new cells: 0. No second-head read may occur for a singleton.

Compiler setup, supported scope and test protocol: [main report](../../README.md).
