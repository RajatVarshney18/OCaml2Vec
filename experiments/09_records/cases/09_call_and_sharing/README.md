# Record returned by a call

```ocaml
type point = { x : int; y : int }
let[@inline never] make x y = { x; y }
let compute x y = let p = make x y in p.x + p.y + p.x
```

A non-inlined helper returns one allocated point. Bind its pointer once and preserve the repeated field reads.

Read [actual Cmm and SSA](WALKTHROUGH.md), [entry SSA](dumps/ssa/example.ssa),
[compact Cmm](dumps/cmm/pretty/example_expression.txt), and
[validation results](dumps/validation/results.txt).

Each case passes 1,100 native/Cmm/SSA comparisons (100 boundary pairs and 1,000
seeded random pairs), including full operation traces and allocation counts.
Native build artifacts stay under `dumps/compiled/`.
Regenerate with `./experiments/09_records/cases/09_call_and_sharing/generate_ir.sh`.
See the [main report](../../README.md) for common rules and limits.
