# 13 effect only

A closure updates a captured reference and its result is discarded. Actual Cmm uses an indirect void Capply; SSA emits no result temporary for it.

Read [example.ml](example.ml), the [Cmm/SSA walkthrough](WALKTHROUGH.md), and [validation](dumps/validation/results.txt).

Run `sh generate_ir.sh` in this folder. The [experiment overview](../../README.md) documents shared compiler settings, rules, tests and limits.
