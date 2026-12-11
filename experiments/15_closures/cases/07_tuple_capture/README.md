# 07 tuple capture

The environment stores a pointer to an ordinary tuple. The lifted body loads that pointer, then accesses its fields using the existing tuple rules.

Read [example.ml](example.ml), the [Cmm/SSA walkthrough](WALKTHROUGH.md), and [validation](dumps/validation/results.txt).

Run `sh generate_ir.sh` in this folder. The [experiment overview](../../README.md) documents shared compiler settings, rules, tests and limits.
