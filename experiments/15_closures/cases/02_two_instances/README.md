# 02 two instances

Calling the same maker twice allocates two closures with distinct captured values. The checks require two dynamic closure allocations and compare both environments.

Read [example.ml](example.ml), the [Cmm/SSA walkthrough](WALKTHROUGH.md), and [validation](dumps/validation/results.txt).

Run `sh generate_ir.sh` in this folder. The [experiment overview](../../README.md) documents shared compiler settings, rules, tests and limits.
