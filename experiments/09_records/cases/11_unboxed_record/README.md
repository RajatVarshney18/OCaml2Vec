# Explicitly unboxed record

```ocaml
type box = { value : int } [@@unboxed]
let compute x y = { value = x + y }
```

With [@@unboxed], this single-field record is represented by its payload. Actual Cmm contains addition only and no allocation.

Read [actual Cmm and SSA](WALKTHROUGH.md), [entry SSA](dumps/ssa/example.ssa),
[compact Cmm](dumps/cmm/pretty/example_expression.txt), and
[validation results](dumps/validation/results.txt).

Each case passes 1,100 native/Cmm/SSA comparisons (100 boundary pairs and 1,000
seeded random pairs), including full operation traces and allocation counts.
Native build artifacts stay under `dumps/compiled/`.
Regenerate with `./experiments/09_records/cases/11_unboxed_record/generate_ir.sh`.
See the [main report](../../README.md) for common rules and limits.
