# Dense integer patterns

This is a separate source example for Experiment 08.

```ocaml
let compute n = match n with
  | 0 -> n + 11
  | 1 -> n * 17
  | 2 -> n + 23
  | 3 -> n * 29
  | 4 -> n + 31
  | n -> n * n
```

Ccmpa guards the range. Cswitch indexes distinct case blocks, whose returning values merge through a phi.

Validation inputs: 20 explicit edge inputs plus 1000 seeded full-range samples. See [results](dumps/validation/results.txt).

Read the [actual Cmm and SSA walkthrough](WALKTHROUGH.md),
[entry SSA](dumps/ssa/example.ssa), and
[compact entry Cmm](dumps/cmm/pretty/example_expression.txt).
All selected helper functions also have individual SSA/Cmm files.
Regenerate with `./experiments/08_integer_matching_recursion/cases/06_dense_switch/generate_ir.sh`.

The [main report](../../README.md) explains the shared rules and limitations.
