# 08 nested

The first closure captures a. Calling it computes b and allocates another closure capturing b. Each closure has its own code and environment; two dynamic closure allocations are required.

Read [example.ml](example.ml), the [Cmm/SSA walkthrough](WALKTHROUGH.md), and [validation](dumps/validation/results.txt).

Run `sh generate_ir.sh` in this folder. The [experiment overview](../../README.md) documents shared compiler settings, rules, tests and limits.
