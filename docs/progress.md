# Progress

## 2026-12-07 — Experiment 09 records complete; awaiting review

Returned to records after the reordered integer-matching/recursion milestone.
Main example contains only a point type and constructor. Eleven separate case
folders cover projection, patterns, small functional updates, nesting, boxed and
unboxed single fields, layout order, branches, parameterized records, calls and
local sharing. Each has full artifacts, pretty Cmm, SSA and a walkthrough.

No new opcode was required. Generalized the existing tag-0 allocation rule from
two-or-more to one-or-more fields with exact header validation. Extended human
Typedtree inspection for declarations and record syntax. Shared the test heap
library without introducing a runtime dependency into the translator.

Build, runtest, twelve generation workflows and the three-boundary generation
script passed. New native/Cmm/SSA comparisons: 13,200, with complete operation,
attribute, literal/debug paths, execution traces, allocation counts and input
immutability/fresh-update checks. Total native comparisons: 89,454. Actual
mutation, float-only and static-constant sources remain explicit tested rejections.
All 96 earlier saved SSA files, including entry aliases, remain byte-identical.
No semantic enrichment or embeddings. Stop here for review; algebraic data types
remain the next deferred feature.

See [main report](../experiments/09_records/README.md) and
[case coverage](../experiments/09_records/cases/README.md).


## 2026-12-07 — Experiment 08 integer matching and recursion; awaiting review

Followed the revised order after tuples. Kept only factorial in the main
example.ml and placed ten additional cases in independent folders with their
own sources, harnesses, Dune targets, scripts, full dumps, SSA and walkthroughs.
New common generation compiles native harness artifacts under dumps/compiled/.

Recursive calls reuse Capply. Added optional closed-group symbol/arity validation,
Ccmpa unsigned comparisons and indexed Switch terminators. Switch lowering
preserves the compiler table, shared destinations, static exits and returning
predecessor phis. Expanded Cmm/Typedtree inspection for the observed forms.

Build, runtest and all eleven generation workflows passed. New comparisons:
6,474, including bounded recursion, mutual calls, multiple calls, full-range
integer matching, boundary values and seeded samples. Operation/debug paths,
recursive traces/frame counts and switch sharing are checked. Negative tests
cover bad symbols/arity, malformed switch input and invalid SSA selectors/targets.
All 71 earlier primary SSA outputs remain byte-identical.
Total native comparisons: 76,254. Tail-call space guarantees, recursive closures,
nonexhaustive-match exceptions, ADT/list matching and semantic enrichment remain
outside scope. Stop for review.

See [report](../experiments/08_integer_matching_recursion/README.md) and
[case coverage](../experiments/08_integer_matching_recursion/cases/README.md).


## 2026-12-03 — Experiment 07 tuples complete; awaiting review

Added native-width constant operands, dynamic tag-0 Calloc, word-aligned Cadda
and Word_val Cload, preserving exact operation names, header values and load
attributes. Addr temporaries have operation-specific validation. Examples cover
pairs, triples, nested/mixed tuples, projections, tupled parameters, swapping,
call-returned tuples, branch allocation and compiler-eliminated construction.

Build, generation and runtest passed: 12,100 new structural-value comparisons
against native OCaml, matching operation order and allocation counts, six negative
checks. Total native comparisons: 69,780. A real constant tuple is retained as an
explicit static-data boundary. GC, mutation, arbitrary memory operations, floats
and static data resolution are not implemented. No semantic enrichment.

See [report](../experiments/07_tuples/README.md) and
[walkthrough](../experiments/07_tuples/WALKTHROUGH.md). Stop here for review;
the user requested integer pattern matching and recursion after tuples.


## 2026-12-03 — Experiment 06 complete; awaiting review

Added booleans: not, all integer comparisons as values, &&/||, nested and bound
boolean results, boolean guards, short-circuit calls and compiler-folded cases.
Actual Cmm required Csubi, Clsl and nested single nonrecursive argument-free
Ccatch/Cexit. Added scoped static targets and no-fallthrough propagation; joins
now consider only returning paths. Original opcodes and explicit machine-type
annotations remain intact; no source semantic annotations were introduced.

Twenty selected functions have full compiler artifacts, pretty Cmm, SSA and a
walkthrough. Build, generation and runtest pass: 14,980 new native comparisons
with matched operation/branch traces, all boolean-only truth tables, every
conditional edge, explicit short-circuit call counts, eight rejection and four
left-shift checks. All 39 earlier primary SSA files remain byte-identical.
Total native comparisons: 57,680. The old Experiment 04
Ccatch boundary is now supported and its regression test has been promoted to
25 positive comparisons; its same computation receives native tests here.

See [report](../experiments/06_booleans/README.md). Static handler parameters,
recursion, multiple/unreferenced handlers, runtime exceptions and void calls
remain unsupported. Stop for review before tuples or later features.


## 2026-12-03 — Clearer call rendering

At the researcher's request, SSA now prints `Capply @callee, ...` with the
machine type only on the result definition. The original `Capply` payload and
its validation remain unchanged; Cmm inspection retains explicit payloads.
Updated the report and regenerated Experiment 05 outputs. All eight emitted
function files differ only by removal of the duplicate call attribute.
Generation validation (7,700 native comparisons) and `dune runtest` passed.

## 2026-12-03 — Experiment 05: direct scalar calls

Added direct `Capply` with preserved result payload and symbol operands.
Validated six caller shapes plus the binary helper over 7,700 native input
cases; compared executed operation traces and nested argument order. All prior
tests pass (42,700 total native comparisons). Generated per-function SSA and
pretty Cmm, full compiler artifacts and a worked report. Void-result discarded
calls are explicitly rejected; no claim of full OCaml application support.
Stop for review before further features.

## 2026-12-02 — Explicit machine-type annotations

At the researcher's request, changed SSA rendering from `%t0: int` to
`%t0 {mach_type: int}`. Parameters, ordinary instruction results, phi results
and function result annotations all use the same explicit metadata key. The
printer still renders the original stored `Cmm.machtype`; lowering, type
rules, operation payloads and validation semantics are unchanged. No semantic
type inference or annotations were introduced.

Updated the existing rendering expectation and documentation; regenerated
all 31 supported fixtures, repeat outputs and both combined walkthroughs.
`dune build`, `dune runtest` and generation validation passed, including all
35,000 native/Cmm/SSA comparisons. Comparison with the pre-change files verifies
that all 62 SSA files differ only in the requested machine-type notation.


## 2026-12-02 — Experiment 04 complete; awaiting review

The researcher authorized the next feature and broader case coverage. Implemented
conditionals using `let choose x y = if x < y then x + y else x * y`, plus 13
additional source fixtures covering all six integer comparison predicates,
parameter/constant/mixed-machine-type branch results, nested branches, lexical
bindings, conditional RHSs/operands/conditions, discarded results, compiler-folded
conditions, identical branches and an `if` without else in discarded context.

- Added original `Ccmpi` operation/predicate support and structural `condbr`,
  `br`, `phi`, labeled blocks and deterministic CFG construction.
- Phi incoming labels use actual arm exit blocks; machine joins call the
  compiler's `Cmm.lub_component` on scalar Int/Val. Discarded conditionals
  preserve branch-specific computations and produce no phi.
- Validator checks targets, reachability, dominance, exact phi predecessor
  coverage, operand availability, machine joins and terminators. Lowering
  needs no dominance-frontier algorithm.
- Extended both Cmm printers and the human-only Typedtree inspector. Generated
  full supported-case artifacts, compact nested Cmm and a combined walkthrough.
- `dune build`, `dune runtest`, 14 supported generation workflows and the
  boundary workflow passed. New comparisons: 15,400, with exact executed
  operation/branch traces and both outcomes of every retained conditional.
  Total across all experiments: 35,000. Added 16 rejection and four raw-truth
  checks; the separate real `Ccatch` fixture is explicitly rejected.
- All 17 earlier saved SSA files remain byte-identical when newly lowered.

See the [Experiment 04 report](../experiments/04_conditionals/README.md),
[coverage](../experiments/04_conditionals/cases/README.md), and
[walkthrough](../experiments/04_conditionals/cases/WALKTHROUGH.md).
A nested boolean condition produced `Ccatch`/`Cexit` in the compiler; its source,
actual Cmm and exact rejection diagnostic are retained as a documented boundary.
No calls, effects, general booleans/short circuiting, semantic enrichment,
embeddings or subsequent experiments were implemented. Stop here for review.


## 2026-12-02 — Experiment 03 expanded to 14 additional let cases

At the researcher's request, added source examples covering constant and
parameter aliases, alias chains, dependent bindings, parameter/local shadowing,
nested RHSs, outer-scope restoration, simultaneous `let ... and ...` with and
without shadowing, unused names, wildcards, type annotations and alias patterns.
Each case has a Dune target, reproducible wrapper and full generated artifacts.

The wildcard case revealed `Csequence` and discarded `Ctuple []`. Added minimal
pure sequencing/void handling, using a shared lexical-binding helper in value
and discarded contexts. All supported arithmetic is retained, even when unused.
Extended both Cmm printers and the Typedtree inspector for the observed forms.
Computational and structural SSA opcodes remain unchanged.

`dune build`, `dune runtest`, all 14 case generation scripts and the original
three generation scripts passed. The new suite passed 15,400 native comparisons;
combined with the original 4,200, total coverage is 19,600 native/Cmm/SSA
comparisons. Four additional discard checks and six rejection checks passed.
Every case checks compiler profiles and complete original-operation traces.
The original three SSA files remain byte-identical after regeneration.

Saved the [coverage report](../experiments/03_local_let/cases/README.md) and
[complete source/Cmm/SSA walkthrough](../experiments/03_local_let/cases/WALKTHROUGH.md).
The suite stays within immutable scalar bindings; recursion, destructuring,
closures, mutation, semantic enrichment and subsequent experiments are deferred.

## 2026-12-02 — Compact Cmm expression view

Added `tools/print_cmm_expression.ml` at the researcher's request. It reads
structured Cmm and prints only the selected function body in nested constructor
syntax, replacing debug payloads with `dbg`. No headers, module data,
initialization or trace paths appear. Unsupported constructs fail explicitly.
The shared generation script now saves `dumps/cmm/pretty/example_expression.txt`
for each experiment. Regenerated all three; all existing validation checks and
4,200 native comparisons passed. SSA lowering is unchanged.

## 2026-12-02 — Experiment 03 complete; awaiting review

The researcher approved the next experiment. Added local immutable bindings:
`let square_sum x y = let sum = x + y in sum * sum`. The stock compiler retains
a real `Clet sum/271` and two uses of that identity.

- Extended recursive lowering with an explicit persistent lexical environment.
  Definitions are lowered once before their bodies, and bound uses reuse the
  resulting operand. New computational/structural opcodes: none.
- Extended readable Cmm/Typedtree inspectors for `Clet`/nonrecursive `Texp_let`.
  Original Cmm binding identity/provenance remains available in the dumps;
  instruction debug locations and child paths remain in SSA records.
- Added the Experiment 03 source, Dune editor target, generation wrapper,
  native harness, tests and full set of compiler artifacts/SSA/validation logs.
- `dune build`, `dune runtest` and all three generation scripts passed.
  Experiment 03 passed 1,100 native/Cmm/SSA comparisons, the exact six-operation
  sharing fixture, identity/debug/path checks, 11 lexical checks and nine
  rejection checks. Total native comparisons across the three experiments: 4,200.
- Regenerated and compared Experiment 01/02 SSA against their pre-change SHA-256
  checksums: both are byte-identical. Their arithmetic and structural tests pass;
  the old malformed-Clet rejection is now explicitly labeled duplicate identity.
- Updated central architecture, lowering rules, vocabulary and source audit.

See the [Experiment 03 report](../experiments/03_local_let/README.md).
No compiler changes, semantic enrichment, embeddings, mutable bindings or
control flow were introduced. Stop here before Experiment 04 pending approval.

## 2026-12-02 — Experiment 02 complete; awaiting review

The researcher authorized another example and generalization. Following the
roadmap, added `let product_of_sums x y z = (x + y) * (y + z)` to demonstrate
nested arithmetic with multiplication. No later experiment was started.

- Generated stock compiler artifacts and structured Cmm. Observed `Caddi`,
  `Cmuli`, `Casr`, three `Val` parameters and seven computational operations.
- Generalized `lib/cmm_to_ssa.ml` to a shared right-to-left argument-list
  traversal. Added `lib/cmm_subset.ml` and reused its rules in validation.
- Preserved the actual `-2`, `-1`, `1` constants, signed shift, original symbols,
  variable identities, machine types, debug information and tree paths.
- Shared the existing generation workflow in `tools/generate_ir.sh` and test
  evaluators/helpers in `tests/arithmetic_support.ml`; retained individual
  experiment wrappers and native harnesses. Added a Dune target for editor support.
- `dune build`, `dune runtest` and both generation scripts passed. Experiment 02
  passed 2,000 native/Cmm/SSA comparisons, exact tree reconstruction, traversal
  path checks, nine rejection checks and four signed-shift checks. Experiment 01
  still passed all 1,100 comparisons and 15 rejection checks.
- Saved raw/readable IRs, `.cmt`, native artifacts, SSA and validation logs in
  `experiments/02_nested_arithmetic/dumps/`. Updated architecture, rules,
  vocabulary and pinned-source documentation.

See the [Experiment 02 report](../experiments/02_nested_arithmetic/README.md).
No compiler changes, semantic enrichment, embeddings, local-let lowering or
control flow were introduced. Stop after Experiment 02 pending review.

## 2026-12-02 — Experiment 01 complete; awaiting review

- Read the complete authoritative specification; left it unchanged.
- Inspected the initially empty implementation workspace and existing 4.14.2
  opam compiler, target configuration and compiler-libs interfaces.
- Read pinned source definitions and implemented structured extraction using
  the existing non-Flambda pipeline, without modifying the compiler.
- Generated parse/typed trees, Lambda, Clambda, Cmm, Linear IR, assembly and
  native artifacts including `.cmt`; added separate readable inspection tools.
- Implemented only constants, variable lookup, `Cop Caddi`, one block and return.
- Preserved Cmm identities, opcodes, machine types, literals and tagging.
- Built successfully; native comparisons passed for 1,100 input pairs;
  deterministic rendering, stock Cmm equality and 15 rejection checks passed.
- Saved the generated SSA and [experiment report](../experiments/01_integer_addition/README.md).

New files: Dune project/library/executable/test configuration, `lib/` modules,
`bin/main.ml`, two `tools/` inspectors, `tests/` harness and checks,
`experiments/01_integer_addition/` source/script/dumps/report, root README and
central architecture/rules/vocabulary/source-audit/progress documentation.
The original specification and installed compiler were not edited.

No semantic enrichment or embedding work was performed. No subsequent
experiment was started. Stop here until the researcher approves continuation.

## 2026-12-07 — Experiment 10 completed: ordinary algebraic data types

Implemented the next approved milestone after records. Main Number(x+y) example
plus nine separate cases cover ordinary constructors, exhaustive matches,
option/result, nested payloads, guarded or-patterns, inline records and unboxing.
Added Cand; extended allocation tags, header addresses, unsigned byte loads and
single nonrecursive static-handler arguments. Exact Cmm names/attributes retained.
11,000 new native/Cmm/SSA comparisons pass; total 100,454. Two real unsupported
fixtures reject explicitly. Dune build/runtest pass; 121 earlier saved SSA files
remain byte-identical. Full artifacts and explanations are under
experiments/10_algebraic_data_types. No semantic enrichment or embeddings.
Stopped for review; subsequent features are not implemented.

## 2026-12-09 — Experiment 11 completed: lists

Added the next approved milestone after variants: a minimal prepend source and
11 separate cases for literals, head/tail, length, sum, map-by-addition, reverse,
append, filtering, nested patterns and short-circuit search. Existing production
lowering already handles all observed Cmm; no new opcode or semantic annotation.
Added list-specific test heap traversal, allocation/freshness/sharing checks,
native sharing assertions and reproducible artifact generation. All 13,200 new
native/Cmm/SSA comparisons pass (113,654 overall), including lists of length 0..128
and tagged integer boundaries. Two real unsupported fixtures reject explicitly.
Dune build/runtest pass. 146 earlier saved SSA files remain byte-identical.
Stopped for review; mutable references and subsequent features remain deferred.

## 2026-12-09 — Experiment 12 completed: heap-backed integer references

Implemented a minimal update function and 11 separate cases. Added result-free
ordered effects, Cstore Word_val/Word_int Assignment, Cload Word_int and discarded
void direct Capply. Kept original opcode attributes and explicit machine types.
13,200 new native/Cmm/SSA result/final-state comparisons pass (126,854 overall),
including aliases, stores in branches/operands, unit returns and effectful calls.
177 earlier saved SSA files remain unchanged. Two real boundaries reject local
reference promotion and caml_modify. Former record-store/discarded-call fixtures
are now supported and have additional Cmm/SSA checks. Dune build/runtest pass.
Stopped for review; remaining reference forms and closures are deferred.

## 2026-12-09 — Experiment 13 completed: acyclic optimized local references

Completed/audited the workspace draft and added state-aware branch/switch/static
handler merges, effect-only handler support and binding-scope checks. Main source
plus 16 separate cases pass 18,700 native/Cmm/SSA comparisons (145,554 overall).
Synthetic Cmm adds 20 state/scope/handler comparisons and 10 rejection checks;
the former boundary adds 25 comparisons. Mixed heap/local effects are covered.
204 earlier saved SSA files remain byte-identical. Dune build/runtest pass.
A real while-loop fixture rejects recursive Ccatch; cyclic state phis are not
claimed. No semantic enrichment or embeddings. Stopped after local references;
runtime exceptions are the next user-requested milestone, still unimplemented.

## 2026-12-09 — Experiment 14 completed: exceptions

Implemented a simple raise/catch and 19 separate cases. Added Craise terminators,
scoped Ctrywith handlers, protected direct-call outcomes, exceptional-edge
validation, initialized module-table symbol operands and mutable-state merges.
Kept original computational names, attributes and explicit machine types.
All 22,000 new native/Cmm/SSA comparisons pass (167,554 overall), plus three
synthetic raise-kind checks, seven negative checks and two real boundaries.
Full dune build/runtest pass. Native case 09 exposed eager mutable-register reads;
operand staging now follows pinned selectgen effects/coeffects. 236/241 prior
saved SSA files were unchanged; five outputs across three examples were
regenerated for the corrected instruction order. Static payloads, runtime/GC
exceptions and module startup are not claimed. No closures, semantic enrichment
or embeddings. Stopped for researcher review.

## 2026-12-09 — Experiment 15 completed: unary closures

Implemented the next approved roadmap feature with a captured adder and 15
separate cases. Generalized Calloc for checked unary tag-247 layouts, accepted
known code-symbol fields and exact static unary Cdata declarations, and lowered
unary indirect Capply (including protected and effect-only forms). Preserved all
original operation names, metadata, environment arguments and field accesses.
Added a code/heap test runtime and closure-aware program checks with explicit
indirect candidate assumptions; no general points-to analysis is claimed.

All 17,600 new native/Cmm/SSA comparisons pass (185,154 overall), with allocation
counts, full heap/trace comparisons, 9 negative checks and 3 static-data checks.
Two valid sources delimit multi-argument and mutually recursive infix closures.
Dune build/runtest pass; all 288 prior saved SSA files remain byte-identical.
General currying/partial application and multi-argument runtime dispatch remain
future work. No semantic enrichment or embeddings. Stopped for researcher review.

## Experiment 16 — currying and partial application

2026-12-15. The main case and 14 separate cases passed 16,500 comparisons
(201,654 cumulative). Dune build and runtest passed. All 392 prior saved SSA
files reproduced unchanged. The former binary boundary is covered in case 12.
Mutually recursive infix closures and tupled application remain outside scope.
Stopped after this milestone for review.

## Experiments 17 and 18 — higher-order functions and polymorphism

2026-12-15. Higher-order functions passed 17,600 comparisons across 16
programs. Polymorphism passed 16,500 across 15 programs. The cumulative
native comparison count is 235,754. Dune build and the forced full test
suite passed. Static callback validation now checks entry arity. Two boundary
checks cover the value restriction and generic comparison. Stopped after
Experiment 18 before selecting any semantic type mapping strategy.

## Experiments 19–21 — abstract types, arrays and loops

2026-12-15. Abstract module types passed 7,700 comparisons, mutable integer
arrays 9,900 and loops 12,100. All 27 programs passed 29,700 comparisons
in total, bringing the cumulative count to 265,454. The pinned Dune build
and forced test suite passed, including a rejected abstract client and a
missing loop phi input. All 734 previously saved function SSA files checked
outside boundary folders in Experiments 01–18 reproduced byte for byte.
The former Experiment 13 loop boundary is now a positive case. Semantic
enrichment and embeddings remain deferred.
