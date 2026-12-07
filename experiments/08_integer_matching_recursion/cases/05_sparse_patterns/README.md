# Sparse and negative integer patterns

This is a separate source example for Experiment 08.

```ocaml
let compute n = match n with
  | -10 -> n * n
  | 0 -> n + 7
  | 42 -> n * 3
  | n -> n + 1
```

The compiler emits nested comparisons, not a switch. Preserve tagged constants and the wildcard fallback.

Validation inputs: 20 explicit edge inputs plus 1000 seeded full-range samples. See [results](dumps/validation/results.txt).

Read the [actual Cmm and SSA walkthrough](WALKTHROUGH.md),
[entry SSA](dumps/ssa/example.ssa), and
[compact entry Cmm](dumps/cmm/pretty/example_expression.txt).
All selected helper functions also have individual SSA/Cmm files.
Regenerate with `./experiments/08_integer_matching_recursion/cases/05_sparse_patterns/generate_ir.sh`.

The [main report](../../README.md) explains the shared rules and limitations.
