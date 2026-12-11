# 07 always raise

The helper has no normal return path. Its SSA contains raising terminators and no ret. The caller still preserves the Capply result payload supplied by Cmm and handles either exception.

Read the [source](example.ml), [actual Cmm/SSA walkthrough](WALKTHROUGH.md), and [validation result](dumps/validation/results.txt).

Run `sh generate_ir.sh` in this folder to regenerate its artifacts. Compiler settings, general rules, test methodology and limitations are documented in the [experiment overview](../../README.md).
