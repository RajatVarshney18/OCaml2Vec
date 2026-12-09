# Append copies its left spine and shares its right list

```ocaml
let rec append left right = match left with
  | [] -> right
  | head :: tail -> head :: append tail right
let compute _x xs = append xs xs
```

See [actual Cmm and SSA](WALKTHROUGH.md) and [validation results](dumps/validation/results.txt).

The local append helper copies the left spine and shares its right argument. compute deliberately uses the same input for both. Expected new cells: input length. Native and heap checks verify suffix identity.

Compiler setup, supported scope and test protocol: [main report](../../README.md).
