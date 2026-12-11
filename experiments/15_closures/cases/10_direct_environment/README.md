# 10 direct environment

The compiler knows the returned function and keeps a direct Capply with an explicit environment argument. The translator preserves this optimized form instead of forcing an indirect call.

Read [example.ml](example.ml), the [Cmm/SSA walkthrough](WALKTHROUGH.md), and [validation](dumps/validation/results.txt).

Run `sh generate_ir.sh` in this folder. The [experiment overview](../../README.md) documents shared compiler settings, rules, tests and limits.
