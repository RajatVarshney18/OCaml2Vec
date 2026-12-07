# Record destructuring

```ocaml
type point = { x : int; y : int }
let compute { x; y } = x + y
```

The record pattern becomes field loads and arithmetic. No record-pattern opcode is needed.

Read [actual Cmm and SSA](WALKTHROUGH.md), [entry SSA](dumps/ssa/example.ssa),
[compact Cmm](dumps/cmm/pretty/example_expression.txt), and
[validation results](dumps/validation/results.txt).

Each case passes 1,100 native/Cmm/SSA comparisons (100 boundary pairs and 1,000
seeded random pairs), including full operation traces and allocation counts.
Native build artifacts stay under `dumps/compiled/`.
Regenerate with `./experiments/09_records/cases/02_record_pattern/generate_ir.sh`.
See the [main report](../../README.md) for common rules and limits.
