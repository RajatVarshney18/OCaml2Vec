# Filter: allocation depends on the selected branch

```ocaml
let rec positives = function
  | [] -> []
  | head :: tail -> if head > 0 then head :: positives tail else positives tail
let compute _x xs = positives xs
```

See [actual Cmm and SSA](WALKTHROUGH.md) and [validation results](dumps/validation/results.txt).

The positive branch allocates a cell; the other branch returns the recursively filtered tail. Expected new cells: number of positive input elements. The input stays unchanged.

Compiler setup, supported scope and test protocol: [main report](../../README.md).
