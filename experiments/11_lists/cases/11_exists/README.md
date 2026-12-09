# Short-circuit search through a list

```ocaml
let rec contains (x : int) = function
  | [] -> false
  | head :: tail -> head = x || contains x tail
let compute x xs = contains x xs
```

See [actual Cmm and SSA](WALKTHROUGH.md) and [validation results](dumps/validation/results.txt).

The helper has an int annotation to select integer equality without a generic equality runtime call. Existing Ccatch/Cexit rules implement short circuiting. Expected new cells: 0; call counts must stop at the first match.

Compiler setup, supported scope and test protocol: [main report](../../README.md).
