# 14 local recursion

A locally recursive function captures offset. Its recursive calls pass the same environment explicitly. This is a single closure, not a mutually recursive infix closure group.

Read [example.ml](example.ml), the [Cmm/SSA walkthrough](WALKTHROUGH.md), and [validation](dumps/validation/results.txt).

Run `sh generate_ir.sh` in this folder. The [experiment overview](../../README.md) documents shared compiler settings, rules, tests and limits.
