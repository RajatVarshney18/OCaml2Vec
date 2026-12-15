# 06 fallback

The first call returns a function. Since make has arity one, caml_apply2 calls it first and applies the returned closure to y.

Read the [source](example.ml), [Cmm and SSA](WALKTHROUGH.md) and [executed functions](dumps/validation/results.txt). The [overview](../../README.md) covers the shared rules and limits.
