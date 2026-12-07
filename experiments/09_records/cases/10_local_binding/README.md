# Local immutable record binding

```ocaml
type point = { x : int; y : int }
let compute x y = let p = { x; y } in p.x + p.y
```

The compiler retains this allocation and both field reads. The translator does not eliminate them.

Read [actual Cmm and SSA](WALKTHROUGH.md), [entry SSA](dumps/ssa/example.ssa),
[compact Cmm](dumps/cmm/pretty/example_expression.txt), and
[validation results](dumps/validation/results.txt).

Each case passes 1,100 native/Cmm/SSA comparisons (100 boundary pairs and 1,000
seeded random pairs), including full operation traces and allocation counts.
Native build artifacts stay under `dumps/compiled/`.
Regenerate with `./experiments/09_records/cases/10_local_binding/generate_ir.sh`.
See the [main report](../../README.md) for common rules and limits.
