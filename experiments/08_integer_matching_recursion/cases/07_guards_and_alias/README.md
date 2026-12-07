# Or-pattern, alias and ordered guards

This is a separate source example for Experiment 08.

```ocaml
let compute n = match n with
  | (0 | 1) as small -> small + 10
  | x when x < 0 -> x * x
  | x when x < 10 -> x + 2
  | x -> x + 3
```

Preserve the compiler decision tree and guard priority. Aliases use existing compiler identities; no pattern opcode is invented.

Validation inputs: 20 explicit edge inputs plus 1000 seeded full-range samples. See [results](dumps/validation/results.txt).

Read the [actual Cmm and SSA walkthrough](WALKTHROUGH.md),
[entry SSA](dumps/ssa/example.ssa), and
[compact entry Cmm](dumps/cmm/pretty/example_expression.txt).
All selected helper functions also have individual SSA/Cmm files.
Regenerate with `./experiments/08_integer_matching_recursion/cases/07_guards_and_alias/generate_ir.sh`.

The [main report](../../README.md) explains the shared rules and limitations.
