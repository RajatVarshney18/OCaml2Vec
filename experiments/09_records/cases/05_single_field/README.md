# Boxed one-field record

```ocaml
type box = { value : int }
let compute x y = { value = x + y }
```

Allocate a one-field tag-0 block with header 1024. This is the core allocation-rule extension.

Read [actual Cmm and SSA](WALKTHROUGH.md), [entry SSA](dumps/ssa/example.ssa),
[compact Cmm](dumps/cmm/pretty/example_expression.txt), and
[validation results](dumps/validation/results.txt).

Each case passes 1,100 native/Cmm/SSA comparisons (100 boundary pairs and 1,000
seeded random pairs), including full operation traces and allocation counts.
Native build artifacts stay under `dumps/compiled/`.
Regenerate with `./experiments/09_records/cases/05_single_field/generate_ir.sh`.
See the [main report](../../README.md) for common rules and limits.
