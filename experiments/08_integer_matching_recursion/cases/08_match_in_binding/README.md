# Match result reused in a let binding

This is a separate source example for Experiment 08.

```ocaml
let compute n =
  let selected = match n with 0 -> n + 2 | 1 -> n * 3 | _ -> n + 4 in
  selected * selected
```

The selected branch value is bound once, then reused in the multiplication.

Validation inputs: 20 explicit edge inputs plus 1000 seeded full-range samples. See [results](dumps/validation/results.txt).

Read the [actual Cmm and SSA walkthrough](WALKTHROUGH.md),
[entry SSA](dumps/ssa/example.ssa), and
[compact entry Cmm](dumps/cmm/pretty/example_expression.txt).
All selected helper functions also have individual SSA/Cmm files.
Regenerate with `./experiments/08_integer_matching_recursion/cases/08_match_in_binding/generate_ir.sh`.

The [main report](../../README.md) explains the shared rules and limitations.
