# 09 call argument state

A call argument assigns the promoted local before calling check. The handler sees the new value if check raises. On normal completion the deferred Cvar read also sees the new value: x=0,y=1 returns 1. This exposed the operand-staging gap fixed in this experiment.

Read the [source](example.ml), [actual Cmm/SSA walkthrough](WALKTHROUGH.md), and [validation result](dumps/validation/results.txt).

Run `sh generate_ir.sh` in this folder to regenerate its artifacts. Compiler settings, general rules, test methodology and limitations are documented in the [experiment overview](../../README.md).
