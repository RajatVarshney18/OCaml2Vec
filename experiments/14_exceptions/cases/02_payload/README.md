# 02 payload

E carries an integer. Calloc builds a tag-0 block with the E descriptor and tagged payload; the handler compares field 0 and loads field 1. For x=-3,y=10 the result is 7.

Read the [source](example.ml), [actual Cmm/SSA walkthrough](WALKTHROUGH.md), and [validation result](dumps/validation/results.txt).

Run `sh generate_ir.sh` in this folder to regenerate its artifacts. Compiler settings, general rules, test methodology and limitations are documented in the [experiment overview](../../README.md).
