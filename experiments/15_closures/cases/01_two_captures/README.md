# 01 two captures

The maker captures two separately computed integers. Inspect the larger allocation header and two environment-field loads. The compiler determines capture order; SSA preserves it.

Read [example.ml](example.ml), the [Cmm/SSA walkthrough](WALKTHROUGH.md), and [validation](dumps/validation/results.txt).

Run `sh generate_ir.sh` in this folder. The [experiment overview](../../README.md) documents shared compiler settings, rules, tests and limits.
