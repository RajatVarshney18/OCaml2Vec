# Closure boundaries

The [binary maker](multi_argument/example.ml) is now supported. Its original
diagnostic records the unary-only milestone. See [Experiment 16 case 12](../../16_partial_application/cases/12_captured_binary/WALKTHROUGH.md)
for the same source, its current SSA and validation.

[Mutually recursive closures](mutual_recursion/example.ml) still require shared
infix layouts. The boundary generator checks this rejection against stock Cmm.
