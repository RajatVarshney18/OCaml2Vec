# 10 heap state

The helper receives a heap reference, stores y, and may raise. Both normal and handler paths read the updated cell. The protected effect-only Capply has no result temporary; final heaps are compared.

Read the [source](example.ml), [actual Cmm/SSA walkthrough](WALKTHROUGH.md), and [validation result](dumps/validation/results.txt).

Run `sh generate_ir.sh` in this folder to regenerate its artifacts. Compiler settings, general rules, test methodology and limitations are documented in the [experiment overview](../../README.md).
