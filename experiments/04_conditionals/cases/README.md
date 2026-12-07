# Experiment 04 — conditional coverage

All fixtures define `compute`; the main example defines `choose`. Every row
has a Dune editor target, generation wrapper, full compiler dumps, compact
Cmm, generated SSA and native validation. This covers common scalar conditional
shapes while keeping the supported operations small. See the
[experiment report](../README.md) for rules, environment and limitations.

| Case | Source pattern | What it checks |
|---|---|---|
| [01_parameter_branches](01_parameter_branches/example.ml) | `if x <= y then x else y` | Val/Val phi; no arithmetic in either arm |
| [02_constant_branches](02_constant_branches/example.ml) | `if x = y then 7 else 11` | Int phi selects actual tagged literals 15/23 |
| [03_mixed_machine_types](03_mixed_machine_types/example.ml) | `if x <> y then x else x+y` | Val/Int phi joins as Val |
| [04_else_if](04_else_if/example.ml) | `if … then … else if …` | Outer phi uses the inner merge as predecessor |
| [05_nested_both_branches](05_nested_both_branches/example.ml) | Nested `if` in both arms | Three independent conditional joins |
| [06_branch_local_bindings](06_branch_local_bindings/example.ml) | Outer binding, branch-local shadowing, `>=` | Sharing and lexical scope inside each branch |
| [07_bound_conditional](07_bound_conditional/example.ml) | `let selected = if … in selected*selected` | Phi result is bound once and reused |
| [08_conditional_operands](08_conditional_operands/example.ml) | `(if …) + (if …)` | Right operand CFG completes before left operand CFG |
| [09_discarded_conditional](09_discarded_conditional/example.ml) | `let _ = if … then x*x else y*y in x+y` | Branch-specific work retained; no phi for discarded result |
| [10_constant_condition](10_constant_condition/example.ml) | `if true then x+y else x*y` | Compiler removes conditional; translator adds no CFG |
| [11_conditional_condition](11_conditional_condition/example.ml) | `if (if … then x+y else x*y) < 0 then x else y` | Inner phi feeds outer comparison |
| [12_identical_branches](12_identical_branches/example.ml) | `if x<y then x+y else x+y` | Compiler-retained identical branches are preserved |
| [13_without_else](13_without_else/example.ml) | Discarded `if x<y then (let _=x*x in ())` | Void arm with/without work; no phi |

The suite collectively uses `<`, `<=`, `=`, `<>`, `>` and `>=`. Cases 01/02
explicitly annotate integer parameters to avoid polymorphic-comparison calls.
All other numeric parameter types follow from the source arithmetic.

Read [WALKTHROUGH.md](WALKTHROUGH.md) to see every complete source, actual compact
Cmm, generated SSA and validation result together. Rebuild with
`./experiments/04_conditionals/generate_cases.sh`; use `--report-only` only to
refresh that report from existing artifacts.

Each case passed 1,100 native/Cmm/SSA comparisons plus matching execution traces.
The 13 extra cases contribute 14,300 comparisons; the main adds 1,100.
Both edges of every retained conditional were exercised, including nested
conditions, equality and integer-boundary inputs.

The [boolean-condition boundary](../boundaries/boolean_condition/README.md)
records a valid OCaml example requiring unsupported `Ccatch`/`Cexit`. This is
an explicit limitation, not an untested claim of support for all OCaml `if`s.
