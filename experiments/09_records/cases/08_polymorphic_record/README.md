# Parameterized record type

```ocaml
type 'a box = { value : 'a; count : int }
let compute x y = { value = (x, y); count = x + y }
```

Instantiate a parameterized record with an integer pair and an integer count. This tests its runtime layout, not semantic type enrichment or arbitrary polymorphic operations.

Read [actual Cmm and SSA](WALKTHROUGH.md), [entry SSA](dumps/ssa/example.ssa),
[compact Cmm](dumps/cmm/pretty/example_expression.txt), and
[validation results](dumps/validation/results.txt).

Each case passes 1,100 native/Cmm/SSA comparisons (100 boundary pairs and 1,000
seeded random pairs), including full operation traces and allocation counts.
Native build artifacts stay under `dumps/compiled/`.
Regenerate with `./experiments/09_records/cases/08_polymorphic_record/generate_ir.sh`.
See the [main report](../../README.md) for common rules and limits.
