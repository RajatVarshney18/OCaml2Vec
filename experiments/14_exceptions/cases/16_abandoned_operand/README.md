# 16 abandoned operand

If the right-hand call raises, the other effectful operand must never assign r. The handler returns the original x. This checks that the translator does not speculate an update after a failing operand.

Read the [source](example.ml), [actual Cmm/SSA walkthrough](WALKTHROUGH.md), and [validation result](dumps/validation/results.txt).

Run `sh generate_ir.sh` in this folder to regenerate its artifacts. Compiler settings, general rules, test methodology and limitations are documented in the [experiment overview](../../README.md).
