# 05 snapshot

The closure captures old, an immutable snapshot of a reference read. Assigning the original reference afterward must not change the captured integer. For x=3,y=10 the result is 13.

Read [example.ml](example.ml), the [Cmm/SSA walkthrough](WALKTHROUGH.md), and [validation](dumps/validation/results.txt).

Run `sh generate_ir.sh` in this folder. The [experiment overview](../../README.md) documents shared compiler settings, rules, tests and limits.
