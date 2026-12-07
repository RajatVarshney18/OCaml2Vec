# Record results from branches

```ocaml
type point = { x : int; y : int }
let compute x y = if x < y then { x; y } else { x = y; y = x }
```

Allocate only in the selected branch, then merge the resulting Val pointer with the existing phi rule.

Read [actual Cmm and SSA](WALKTHROUGH.md), [entry SSA](dumps/ssa/example.ssa),
[compact Cmm](dumps/cmm/pretty/example_expression.txt), and
[validation results](dumps/validation/results.txt).

Each case passes 1,100 native/Cmm/SSA comparisons (100 boundary pairs and 1,000
seeded random pairs), including full operation traces and allocation counts.
Native build artifacts stay under `dumps/compiled/`.
Regenerate with `./experiments/09_records/cases/07_record_branches/generate_ir.sh`.
See the [main report](../../README.md) for common rules and limits.
