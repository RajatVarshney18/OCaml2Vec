# 04 selection

A runtime branch selects between two closure code bodies. Both capture x. The returned closure flows through the existing result phi and an indirect call selects its actual code.

Read [example.ml](example.ml), the [Cmm/SSA walkthrough](WALKTHROUGH.md), and [validation](dumps/validation/results.txt).

Run `sh generate_ir.sh` in this folder. The [experiment overview](../../README.md) documents shared compiler settings, rules, tests and limits.
