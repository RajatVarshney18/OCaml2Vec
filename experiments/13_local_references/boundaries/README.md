# Former loop boundary

[The original loop](while_loop/example.ml) needed a recursive Ccatch.
The [old diagnostic](while_loop/dumps/validation/diagnostic.txt) and empty
stdout record the Experiment 13 result. Experiment 21 now generates
[valid SSA](while_loop/dumps/ssa/example.ssa) for the identical source.
The boundary script compares it with [case 08](../../21_loops/cases/08_old_boundary/WALKTHROUGH.md).
Dune checks that removing a header phi input fails validation.
