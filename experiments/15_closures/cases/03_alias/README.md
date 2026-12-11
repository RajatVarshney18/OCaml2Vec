# 03 alias

Two local names refer to the same closure. Clet introduces no copy or second allocation; the checks require exactly one dynamic closure.

Read [example.ml](example.ml), the [Cmm/SSA walkthrough](WALKTHROUGH.md), and [validation](dumps/validation/results.txt).

Run `sh generate_ir.sh` in this folder. The [experiment overview](../../README.md) documents shared compiler settings, rules, tests and limits.
