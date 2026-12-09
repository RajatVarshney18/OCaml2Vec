# Rebuild a list with a direct recursive function

```ocaml
let rec add_each delta = function
  | [] -> []
  | head :: tail -> (head + delta) :: add_each delta tail
let compute x xs = add_each x xs
```

See [actual Cmm and SSA](WALKTHROUGH.md) and [validation results](dumps/validation/results.txt).

The local add_each helper takes a scalar delta, not a function argument. It recursively builds a fresh tail and cell. Expected new cells: input length. This is not higher-order List.map support.

Compiler setup, supported scope and test protocol: [main report](../../README.md).
