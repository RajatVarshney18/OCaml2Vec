# Recursive length, with no allocation

```ocaml
let rec length = function [] -> 0 | _ :: tail -> 1 + length tail
let compute _x xs = length xs
```

See [actual Cmm and SSA](WALKTHROUGH.md) and [validation results](dumps/validation/results.txt).

The helper follows tail pointers until immediate 1. Tagged zero is 1; source increment by one becomes machine increment by two. Expected new cells: 0.

Compiler setup, supported scope and test protocol: [main report](../../README.md).
