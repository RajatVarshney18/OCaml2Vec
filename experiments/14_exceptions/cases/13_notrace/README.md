# 13 notrace

Source raise_notrace and a wildcard catch demonstrate an explicit no-backtrace raise. The exact kind emitted by Cmm is retained as an attribute.

Read the [source](example.ml), [actual Cmm/SSA walkthrough](WALKTHROUGH.md), and [validation result](dumps/validation/results.txt).

Run `sh generate_ir.sh` in this folder to regenerate its artifacts. Compiler settings, general rules, test methodology and limitations are documented in the [experiment overview](../../README.md).
