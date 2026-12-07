# Guarded recursive match

This is a separate source example for Experiment 08.

```ocaml
let rec compute n =
  match n with
  | n when n <= 0 -> 0
  | n -> n + compute (n - 1)
```

The guard becomes a comparison and branch. Nonpositive inputs return immediately; positive inputs recurse.

Validation inputs: min_int, min_int+1, -100, -1, and 0..100. See [results](dumps/validation/results.txt).

Read the [actual Cmm and SSA walkthrough](WALKTHROUGH.md),
[entry SSA](dumps/ssa/example.ssa), and
[compact entry Cmm](dumps/cmm/pretty/example_expression.txt).
All selected helper functions also have individual SSA/Cmm files.
Regenerate with `./experiments/08_integer_matching_recursion/cases/02_negative_guard/generate_ir.sh`.

The [main report](../../README.md) explains the shared rules and limitations.
