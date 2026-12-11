# 19 payload evaluation

The call used to construct E’s payload can itself raise Exit. In that case E’s allocation and raise do not execute. The handler receives Exit; otherwise it receives E with the computed payload.

Read the [source](example.ml), [actual Cmm/SSA walkthrough](WALKTHROUGH.md), and [validation result](dumps/validation/results.txt).

Run `sh generate_ir.sh` in this folder to regenerate its artifacts. Compiler settings, general rules, test methodology and limitations are documented in the [experiment overview](../../README.md).
