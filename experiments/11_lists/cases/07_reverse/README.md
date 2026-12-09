# Accumulator-based reversal

```ocaml
let rec reverse_into acc = function
  | [] -> acc
  | head :: tail -> reverse_into (head :: acc) tail
let compute _x xs = reverse_into [] xs
```

See [actual Cmm and SSA](WALKTHROUGH.md) and [validation results](dumps/validation/results.txt).

reverse_into builds a fresh accumulator cell before each recursive Capply. Expected new cells: input length. Source tail recursion does not imply a constant-stack guarantee for our SSA evaluator.

Compiler setup, supported scope and test protocol: [main report](../../README.md).
