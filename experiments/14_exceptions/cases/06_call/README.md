# 06 call

The protected body calls a separate check function. The Capply has distinct normal and exceptional outcomes; only the normal outcome has a call result. inline never keeps this call visible for inspection.

Read the [source](example.ml), [actual Cmm/SSA walkthrough](WALKTHROUGH.md), and [validation result](dumps/validation/results.txt).

Run `sh generate_ir.sh` in this folder to regenerate its artifacts. Compiler settings, general rules, test methodology and limitations are documented in the [experiment overview](../../README.md).
