# Experiment 03 — broader immutable let-binding coverage

This suite adds **14 real OCaml programs**, retaining OCaml 4.14.2, non-Flambda,
amd64 and the existing Cmm-native SSA vocabulary. Each program exports a
two-integer `compute` function so one native harness can validate every case.
This expands Experiment 03; it does not start the next feature.

Open the [complete walkthrough](WALKTHROUGH.md) to read each source followed
immediately by its actual compact Cmm, generated SSA and validation output.
The table below provides direct links and records what survived compilation.

## Coverage and observed results

`Clet` counts are from the actual structured Cmm, not counts of source `let`
keywords. SSA counts exclude `ret`. Every row passed 1,100 native/Cmm/SSA input
comparisons. The result column uses source inputs `x=2`, `y=3`.

| Case | Source | Compact Cmm | SSA | Clet | SSA ops | Result |
|---|---|---|---|---:|---:|---:|
| 01 Constant binding | [source](01_constant_binding/example.ml) | [Cmm](01_constant_binding/dumps/cmm/pretty/example_expression.txt) | [SSA](01_constant_binding/dumps/ssa/example.ssa) | 0 | 2 | 12 |
| 02 Parameter alias / returned binding | [source](02_parameter_alias/example.ml) | [Cmm](02_parameter_alias/dumps/cmm/pretty/example_expression.txt) | [SSA](02_parameter_alias/dumps/ssa/example.ssa) | 0 | 0 | 2 |
| 03 Alias chain / repeated use | [source](03_alias_chain/example.ml) | [Cmm](03_alias_chain/dumps/cmm/pretty/example_expression.txt) | [SSA](03_alias_chain/dumps/ssa/example.ssa) | 1 | 6 | 25 |
| 04 Dependent chained bindings | [source](04_chained_bindings/example.ml) | [Cmm](04_chained_bindings/dumps/cmm/pretty/example_expression.txt) | [SSA](04_chained_bindings/dumps/ssa/example.ssa) | 2 | 8 | 30 |
| 05 Shadowing a parameter | [source](05_parameter_shadowing/example.ml) | [Cmm](05_parameter_shadowing/dumps/cmm/pretty/example_expression.txt) | [SSA](05_parameter_shadowing/dumps/ssa/example.ssa) | 1 | 6 | 25 |
| 06 Shadowing a local | [source](06_local_shadowing/example.ml) | [Cmm](06_local_shadowing/dumps/cmm/pretty/example_expression.txt) | [SSA](06_local_shadowing/dumps/ssa/example.ssa) | 2 | 10 | 628 |
| 07 A let inside a defining expression | [source](07_nested_rhs/example.ml) | [Cmm](07_nested_rhs/dumps/cmm/pretty/example_expression.txt) | [SSA](07_nested_rhs/dumps/ssa/example.ssa) | 2 | 8 | 50 |
| 08 Restoring the outer scope | [source](08_scope_restoration/example.ml) | [Cmm](08_scope_restoration/dumps/cmm/pretty/example_expression.txt) | [SSA](08_scope_restoration/dumps/ssa/example.ssa) | 3 | 12 | 230 |
| 09 Simultaneous `let … and …` | [source](09_simultaneous_bindings/example.ml) | [Cmm](09_simultaneous_bindings/dumps/cmm/pretty/example_expression.txt) | [SSA](09_simultaneous_bindings/dumps/ssa/example.ssa) | 2 | 14 | 61 |
| 10 Simultaneous binding with shadowing | [source](10_simultaneous_shadowing/example.ml) | [Cmm](10_simultaneous_shadowing/dumps/cmm/pretty/example_expression.txt) | [SSA](10_simultaneous_shadowing/dumps/ssa/example.ssa) | 1 | 6 | 10 |
| 11 Named but unused binding | [source](11_unused_binding/example.ml) | [Cmm](11_unused_binding/dumps/cmm/pretty/example_expression.txt) | [SSA](11_unused_binding/dumps/ssa/example.ssa) | 1 | 6 | 5 |
| 12 Wildcard `let _ = …` | [source](12_wildcard_binding/example.ml) | [Cmm](12_wildcard_binding/dumps/cmm/pretty/example_expression.txt) | [SSA](12_wildcard_binding/dumps/ssa/example.ssa) | 0 | 6 | 5 |
| 13 Explicit type annotation | [source](13_type_annotation/example.ml) | [Cmm](13_type_annotation/dumps/cmm/pretty/example_expression.txt) | [SSA](13_type_annotation/dumps/ssa/example.ssa) | 1 | 6 | 25 |
| 14 Alias pattern `value as alias` | [source](14_alias_pattern/example.ml) | [Cmm](14_alias_pattern/dumps/cmm/pretty/example_expression.txt) | [SSA](14_alias_pattern/dumps/ssa/example.ssa) | 1 | 6 | 25 |

## What these cases teach us

**Source bindings may disappear before Cmm.** In case 01 the compiler folds
`offset = 7` into a machine literal `13`, combining the source offset and tag
adjustments. Case 02 returns the original parameter directly, with machine
type `Val`. Case 03 removes the intermediate aliases but retains the computed
sum. We do not reintroduce removed source bindings in SSA.

**Sharing and lexical identity survive where needed.** Cases 04–08 retain
multiple `Clet` nodes. Names such as `value/271` and `value/272` are distinct
identities. The inner definition can use the outer value, while later uses
outside the inner scope still resolve to the outer binding. The nested RHS
case retains a `Clet` inside another binding's definition.

**Nonrecursive `and` bindings are simultaneous in scope, not sequential.**
Case 10 is:

```ocaml
let compute x y =
  let x = x + y and previous = x in
  x * previous
```

`previous` refers to the parameter `x/269`, not the newly bound `x/271`.
For inputs 2 and 3 the result is 10, not 25. Cmm already encodes these original
identities, so the existing lexical translator needs no special `and` opcode.
The pinned language manual leaves RHS evaluation order unspecified; we preserve
the sequential structure of the compiler's actual Cmm. These tests are pure
and make no general claim about effectful simultaneous bindings.

**Discarded computations must not disappear during our lowering.** In case 11
the compiler retains the unused multiplication as a `Clet _unused/271`. The
leading underscore avoids an unused-variable warning but still names a binding.
Case 12 uses the wildcard pattern `_`, which binds no name. The compiler emits:

```text
Csequence (Csequence (product, Ctuple []), sum)
```

Here `product` and `sum` abbreviate the real structured arithmetic trees shown
in the compact dump. `Ctuple []` is a zero-component machine value used in a
discarded position; it is not a source tuple allocation. Both examples keep
all six original computational operations in SSA, including the unused product.

**Annotations and alias patterns require no new SSA types/opcodes.** Case 13's
source annotation appears in the typed representation but is not projected
onto SSA. Case 14 names one value twice with `as`; the compiler retains a single
binding (`alias/272`) and both references reuse its SSA operand. Typedtree
inspection now handles integer literals, wildcard patterns and alias patterns.

## Implementation changes

`Cmm_to_ssa` now handles `Csequence (first, second)` by lowering `first` in a
discarded-result context, then returning the lowered `second`. The mutually
recursive `discard` helper preserves all supported computations, traverses
nested sequences and lets, and accepts `Ctuple []` only when its result is
discarded. The common `bind` helper maintains the same lexical-scope rules in
value and discarded contexts. A void result cannot become an integer operand
or function return. Nonempty `Ctuple` and unsupported operations still fail,
even when their results are unused.

The computational vocabulary remains `Caddi`, `Cmuli`, `Casr`; structural
vocabulary remains `ret`. No arithmetic normalization, dead-code elimination,
semantic enrichment or compiler patch was introduced. All constructor names
and debug/path traces are preserved as before. Full raw Cmm remains available.

## Validation and artifacts

The suite passed **15,400 native/Cmm/SSA comparisons**: 100 boundary pairs and
1,000 seeded random pairs for each of 14 cases. Inputs include zeros, negatives,
`min_int`, `max_int`, and adjacent values. All worked `compute 2 3` results in
the table are also checked against independently specified expectations.

Each test checks stock Cmm equality, deterministic lowering, expected retained
binding/sequence/void counts, instruction counts, and a one-to-one mapping
between every original `Cop` and an emitted instruction path. It verifies
opcodes, debug information and direct literal operands. Separate checks pin the
ordering of discarded multiplication before the returned addition and the
parameter alias's original identity and `Val` result type.

Four direct sequencing/void checks and six rejection checks cover edge cases
that source compilation may simplify away. Existing Experiment 01/02/03 tests
also pass: **19,600 native comparisons in total**, plus the earlier lexical,
structural, signed-shift and negative tests.

Every case directory contains `example.ml`, a Dune target for editor support,
and its own `generate_ir.sh`. Under `dumps/` it has environment information,
Parsetree, Typedtree raw/pretty and binary `.cmt`, Lambda, Clambda, Cmm raw/pretty,
Linear IR, assembly/native artifacts, SSA, repeated-run output, and validation
logs. The original whole-module data and initialization remain visible in the
raw/detailed Cmm; only `camlExample__compute_267` is translated to SSA.

From the project root:

```sh
./experiments/03_local_let/generate_cases.sh
dune runtest
```

To regenerate only one case, run its `generate_ir.sh`. To refresh the combined
walkthrough from existing artifacts without recompiling, run
`generate_cases.sh --report-only`.

## Coverage boundary

This is broad coverage of common **immutable scalar local bindings**, not all
uses of the OCaml `let` keyword. Tuple/record/variant destructuring, local
functions and closures, `let rec`, references and mutation, exception-sensitive
evaluation, polymorphic generalization, local modules/opens and `let*`/`let+`
operators depend on later roadmap features. They remain deferred; unsupported
Cmm does not silently disappear. No conditional or subsequent experiment was
started. The next step remains researcher review of Experiment 03.
