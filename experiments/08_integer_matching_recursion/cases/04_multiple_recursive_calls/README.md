# Two recursive calls and an or-pattern

This is a separate source example for Experiment 08.

```ocaml
let rec compute n = match n with
  | 0 | 1 -> n
  | n -> compute (n - 1) + compute (n - 2)
```

The 0 | 1 base case uses an unsigned range test. Recursive operands are evaluated right to left and retain their positions.

Validation inputs: 0..18. See [results](dumps/validation/results.txt).

Read the [actual Cmm and SSA walkthrough](WALKTHROUGH.md),
[entry SSA](dumps/ssa/example.ssa), and
[compact entry Cmm](dumps/cmm/pretty/example_expression.txt).
All selected helper functions also have individual SSA/Cmm files.
Regenerate with `./experiments/08_integer_matching_recursion/cases/04_multiple_recursive_calls/generate_ir.sh`.

The [main report](../../README.md) explains the shared rules and limitations.
