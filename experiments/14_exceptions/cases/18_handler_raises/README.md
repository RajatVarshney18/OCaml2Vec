# 18 handler raises

An Exit caught by this handler is replaced with Not_found, which escapes the function. The handler must not accidentally catch exceptions raised within itself.

Read the [source](example.ml), [actual Cmm/SSA walkthrough](WALKTHROUGH.md), and [validation result](dumps/validation/results.txt).

Run `sh generate_ir.sh` in this folder to regenerate its artifacts. Compiler settings, general rules, test methodology and limitations are documented in the [experiment overview](../../README.md).
