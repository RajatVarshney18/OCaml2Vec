# 11 effect only

The try expression updates a local in both its normal body and handler, and its value is discarded. A later read requires a state phi even though no result-value phi is needed for the try.

Read the [source](example.ml), [actual Cmm/SSA walkthrough](WALKTHROUGH.md), and [validation result](dumps/validation/results.txt).

Run `sh generate_ir.sh` in this folder to regenerate its artifacts. Compiler settings, general rules, test methodology and limitations are documented in the [experiment overview](../../README.md).
