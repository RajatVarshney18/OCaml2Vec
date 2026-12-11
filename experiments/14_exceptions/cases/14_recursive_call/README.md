# 14 recursive call

A direct recursive helper may raise after several recursive calls. The exception propagates through those calls into the caller’s handler. No closure or indirect-call support is needed.

Read the [source](example.ml), [actual Cmm/SSA walkthrough](WALKTHROUGH.md), and [validation result](dumps/validation/results.txt).

Run `sh generate_ir.sh` in this folder to regenerate its artifacts. Compiler settings, general rules, test methodology and limitations are documented in the [experiment overview](../../README.md).
