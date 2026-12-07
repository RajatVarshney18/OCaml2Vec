# Former boundary — boolean-valued nested condition

```ocaml
let compute x y =
  if (if x < y then x = 0 else y = 0) then x + y else x * y
```

OCaml 4.14.2 transforms this into nested `Ccatch` and `Cexit` nodes, with
`Cifthenelse` selecting static exits. These are compiler control transfers,
not source exception syntax. Compare the numeric nested condition in supported
case 11, which retains value-producing `Cifthenelse` and needs phi nodes only.

Since Experiment 06, this example is supported. Its generation script now
saves [SSA](dumps/ssa/example.ssa) and [pretty Cmm](dumps/cmm/pretty/example_expression.txt),
and the regression test checks 25 Cmm/SSA pairs. The same source computation
also receives native validation in the Experiment 06 suite.

Historical Experiment 04 finding:

The [actual stock Cmm](dumps/cmm/raw/example.txt) is preserved and matches the
structured extractor byte-for-byte. The [diagnostic](dumps/validation/diagnostic_experiment04.txt)
was:

```text
camlExample__compute_267: body: unsupported expression Ccatch
```

Experiment 06 adds the required single nonrecursive, argument-free static
handler/exit rules. Recursive or parameterized static handlers, runtime
exceptions and general boolean-related effects remain unsupported.
