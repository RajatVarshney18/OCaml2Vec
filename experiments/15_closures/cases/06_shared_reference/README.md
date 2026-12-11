# 06 shared reference

The closure captures the reference cell itself. Calls update the same cell, so later calls observe earlier updates. This differs from capturing an immutable snapshot.

Read [example.ml](example.ml), the [Cmm/SSA walkthrough](WALKTHROUGH.md), and [validation](dumps/validation/results.txt).

Run `sh generate_ir.sh` in this folder. The [experiment overview](../../README.md) documents shared compiler settings, rules, tests and limits.
