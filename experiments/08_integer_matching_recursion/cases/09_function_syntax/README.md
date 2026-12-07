# function syntax

This is a separate source example for Experiment 08.

```ocaml
let compute = function 0 -> 7 | 1 -> 11 | n -> n + 13
```

function patterns produce the same supported decision-tree forms as match expressions.

Validation inputs: 20 explicit edge inputs plus 1000 seeded full-range samples. See [results](dumps/validation/results.txt).

Read the [actual Cmm and SSA walkthrough](WALKTHROUGH.md),
[entry SSA](dumps/ssa/example.ssa), and
[compact entry Cmm](dumps/cmm/pretty/example_expression.txt).
All selected helper functions also have individual SSA/Cmm files.
Regenerate with `./experiments/08_integer_matching_recursion/cases/09_function_syntax/generate_ir.sh`.

The [main report](../../README.md) explains the shared rules and limitations.
