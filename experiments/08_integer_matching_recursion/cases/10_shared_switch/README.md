# Shared switch actions and static exits

This is a separate source example for Experiment 08.

```ocaml
let compute n = match n with
  | 0 | 2 -> n + 1
  | 1 | 3 -> n * n
  | 4 -> n + 7
  | 5 -> n * 11
  | n -> n + 9
```

Repeated table entries target the same case block. Some cases exit to enclosing static handlers; those paths supply no switch-merge value.

Validation inputs: 20 explicit edge inputs plus 1000 seeded full-range samples. See [results](dumps/validation/results.txt).

Read the [actual Cmm and SSA walkthrough](WALKTHROUGH.md),
[entry SSA](dumps/ssa/example.ssa), and
[compact entry Cmm](dumps/cmm/pretty/example_expression.txt).
All selected helper functions also have individual SSA/Cmm files.
Regenerate with `./experiments/08_integer_matching_recursion/cases/10_shared_switch/generate_ir.sh`.

The [main report](../../README.md) explains the shared rules and limitations.
