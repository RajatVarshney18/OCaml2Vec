# 12 guard

The first E pattern has an integer guard; a failed guard must proceed to the next matching E arm. Existing decision-tree/static-exit rules combine with the new exception entry.

Read the [source](example.ml), [actual Cmm/SSA walkthrough](WALKTHROUGH.md), and [validation result](dumps/validation/results.txt).

Run `sh generate_ir.sh` in this folder to regenerate its artifacts. Compiler settings, general rules, test methodology and limitations are documented in the [experiment overview](../../README.md).
