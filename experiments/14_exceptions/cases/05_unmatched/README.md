# 05 unmatched

The handler catches Exit only. A Not_found exception must escape the function and reach the native test harness. Normal results and escaping exceptions are both tested.

Read the [source](example.ml), [actual Cmm/SSA walkthrough](WALKTHROUGH.md), and [validation result](dumps/validation/results.txt).

Run `sh generate_ir.sh` in this folder to regenerate its artifacts. Compiler settings, general rules, test methodology and limitations are documented in the [experiment overview](../../README.md).
