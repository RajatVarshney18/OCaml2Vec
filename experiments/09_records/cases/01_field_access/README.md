# Field projection

```ocaml
type point = { x : int; y : int }
let compute p = p.y
```

Read p.y using Cadda by 8 bytes and Cload Word_val. The input record is supplied by the harness.

Read [actual Cmm and SSA](WALKTHROUGH.md), [entry SSA](dumps/ssa/example.ssa),
[compact Cmm](dumps/cmm/pretty/example_expression.txt), and
[validation results](dumps/validation/results.txt).

Each case passes 1,100 native/Cmm/SSA comparisons (100 boundary pairs and 1,000
seeded random pairs), including full operation traces and allocation counts.
Native build artifacts stay under `dumps/compiled/`.
Regenerate with `./experiments/09_records/cases/01_field_access/generate_ir.sh`.
See the [main report](../../README.md) for common rules and limits.
