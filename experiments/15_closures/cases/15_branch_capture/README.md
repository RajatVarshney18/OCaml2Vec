# 15 branch capture

A branch first chooses an integer. The resulting phi value is captured in a closure and loaded by the lifted body. This composes existing branch rules with closure allocation.

Read [example.ml](example.ml), the [Cmm/SSA walkthrough](WALKTHROUGH.md), and [validation](dumps/validation/results.txt).

Run `sh generate_ir.sh` in this folder. The [experiment overview](../../README.md) documents shared compiler settings, rules, tests and limits.
