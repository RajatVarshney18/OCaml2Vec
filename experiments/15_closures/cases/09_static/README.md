# 09 static

The anonymous function captures nothing. Its closure is stored in structured Cdata and no dynamic closure allocation occurs. Read dumps/ssa/static_closures.txt alongside the function SSA.

Read [example.ml](example.ml), the [Cmm/SSA walkthrough](WALKTHROUGH.md), and [validation](dumps/validation/results.txt).

Run `sh generate_ir.sh` in this folder. The [experiment overview](../../README.md) documents shared compiler settings, rules, tests and limits.
