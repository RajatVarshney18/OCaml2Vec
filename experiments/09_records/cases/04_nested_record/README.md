# Nested record and boolean field

```ocaml
type point = { x : int; y : int }
type box = { point : point; active : bool }
let compute x y = { point = { x; y }; active = x < y }
```

Allocate the inner point and outer box, preserving the tagged boolean calculation and field order.

Read [actual Cmm and SSA](WALKTHROUGH.md), [entry SSA](dumps/ssa/example.ssa),
[compact Cmm](dumps/cmm/pretty/example_expression.txt), and
[validation results](dumps/validation/results.txt).

Each case passes 1,100 native/Cmm/SSA comparisons (100 boundary pairs and 1,000
seeded random pairs), including full operation traces and allocation counts.
Native build artifacts stay under `dumps/compiled/`.
Regenerate with `./experiments/09_records/cases/04_nested_record/generate_ir.sh`.
See the [main report](../../README.md) for common rules and limits.
