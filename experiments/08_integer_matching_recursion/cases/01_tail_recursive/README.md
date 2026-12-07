# Accumulator recursion

This is a separate source example for Experiment 08.

```ocaml
let rec loop n acc =
  match n with
  | 0 -> acc
  | n -> loop (n - 1) (acc + n)
let compute n = loop n 0
```

Each recursive Capply passes updated n and acc. The base case returns the existing accumulator.

Validation inputs: 0..100 and 1000. See [results](dumps/validation/results.txt).

Read the [actual Cmm and SSA walkthrough](WALKTHROUGH.md),
[entry SSA](dumps/ssa/example.ssa), and
[compact entry Cmm](dumps/cmm/pretty/example_expression.txt).
All selected helper functions also have individual SSA/Cmm files.
Regenerate with `./experiments/08_integer_matching_recursion/cases/01_tail_recursive/generate_ir.sh`.

The [main report](../../README.md) explains the shared rules and limitations.
