# Mutual recursion

This is a separate source example for Experiment 08.

```ocaml
let rec even n = match n with 0 -> true | n -> odd (n - 1)
and odd n = match n with 0 -> false | n -> even (n - 1)
let compute n = if even n then 1 else 0
```

even and odd refer to each other by original symbols. The complete function group is registered before resolving calls.

Validation inputs: 0..100 and 1000. See [results](dumps/validation/results.txt).

Read the [actual Cmm and SSA walkthrough](WALKTHROUGH.md),
[entry SSA](dumps/ssa/example.ssa), and
[compact entry Cmm](dumps/cmm/pretty/example_expression.txt).
All selected helper functions also have individual SSA/Cmm files.
Regenerate with `./experiments/08_integer_matching_recursion/cases/03_mutual_recursion/generate_ir.sh`.

The [main report](../../README.md) explains the shared rules and limitations.
