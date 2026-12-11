# 11 exception

The closure body can raise Exit. The exception crosses an ordinary indirect call in apply and is caught by the surrounding protected direct call in compute.

Read [example.ml](example.ml), the [Cmm/SSA walkthrough](WALKTHROUGH.md), and [validation](dumps/validation/results.txt).

Run `sh generate_ir.sh` in this folder. The [experiment overview](../../README.md) documents shared compiler settings, rules, tests and limits.
