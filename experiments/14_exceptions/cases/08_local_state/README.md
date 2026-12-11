# 08 local state

Both branches update a promoted local and then raise. The handler merges the current local value separately from the caught exception value, using two phis. Updates are not rolled back.

Read the [source](example.ml), [actual Cmm/SSA walkthrough](WALKTHROUGH.md), and [validation result](dumps/validation/results.txt).

Run `sh generate_ir.sh` in this folder to regenerate its artifacts. Compiler settings, general rules, test methodology and limitations are documented in the [experiment overview](../../README.md).
