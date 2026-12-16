# OCaml2Vec

Experiments 01–18 are implemented and validated using the existing **OCaml 4.14.2,
non-Flambda, amd64** compiler. [OCaml2Vec_PROJECT.md](docs/OCaml2Vec_PROJECT.md)
is the authoritative specification; it has not been changed.

```sh
dune build
./experiments/01_integer_addition/generate_ir.sh
./experiments/02_nested_arithmetic/generate_ir.sh
./experiments/03_local_let/generate_ir.sh
./experiments/03_local_let/generate_cases.sh
./experiments/04_conditionals/generate_ir.sh
./experiments/04_conditionals/generate_cases.sh
./experiments/04_conditionals/boundaries/boolean_condition/generate_ir.sh
dune runtest
```

Experiment generation scripts delegate to the matching script under `tools/`, which
builds the tools, produces native compiler dumps and a
`.cmt`, extracts structured Cmm, checks it against `ocamlopt -dcmm`, generates
SSA and readable inspection reports, verifies reproducibility in a second
process, and runs the native comparison harness. No compiler patch, new switch,
external OCaml package or text-dump parser is required. Dune 3.0 or newer and
`compiler-libs.optcomp` are needed; this workspace has Dune 3.24.2.

Only the selected computational body is translated in each experiment:

- [01: Integer addition](experiments/01_integer_addition/README.md): `let add x y = x + y`.
- [02: Nested arithmetic](experiments/02_nested_arithmetic/README.md): `let product_of_sums x y z = (x + y) * (y + z)`.
- [03: Local let binding](experiments/03_local_let/README.md): `let square_sum x y = let sum = x + y in sum * sum`.
- [04: Conditionals](experiments/04_conditionals/README.md): `let choose x y = if x < y then x + y else x * y`.

Experiment 03 also has [14 additional immutable binding cases](experiments/03_local_let/cases/README.md),
with a [source → compact Cmm → SSA walkthrough](experiments/03_local_let/cases/WALKTHROUGH.md).
These cover aliases, chaining, nesting, shadowing, simultaneous bindings,
discarded bindings, annotations and alias patterns. Each has its own artifacts
and native validation.

Experiment 04 has [13 additional conditional cases](experiments/04_conditionals/cases/README.md)
and a [source → Cmm → SSA walkthrough](experiments/04_conditionals/cases/WALKTHROUGH.md).
It adds `Ccmpi` with preserved predicates and the structural operations `condbr`,
`br` and `phi`. Nested branches, local bindings, conditional operands/results,
mixed machine types and discarded conditionals are covered. A separate
[boundary example](experiments/04_conditionals/boundaries/boolean_condition/README.md)
records an explicit rejection of compiler-generated `Ccatch`/`Cexit`.
The complete suite passes 35,000 native/Cmm/SSA comparisons.

See the
[architecture](docs/architecture.md), [lowering rules](docs/lowering_rules.md),
[opcode vocabulary](docs/opcode_vocabulary.md), and
[pinned compiler references](docs/compiler_sources.md).

The current milestone stops after Experiment 13 (acyclic optimized local references). Further features, semantic type enrichment and
embeddings require further researcher approval.

For a compact nested-constructor view of each selected Cmm body, open
`experiments/<experiment>/dumps/cmm/pretty/example_expression.txt`.
The separate `tools/print_cmm_expression.ml` printer uses original variable IDs
and constructor names, abbreviates debug information as `dbg`, and omits module
data, initialization, function headers and trace-path annotations. The generation
scripts regenerate this view alongside the existing detailed reports.

SSA type annotations explicitly identify the machine layer, for example
`%t0 {mach_type: int} = Caddi %x_269, %y_270`. Parameters, phi results and
function results use the same `{mach_type: ...}` notation. These annotations
come from Cmm machine-type rules; semantic types have not been attached yet.

[Experiment 05: direct calls](experiments/05_direct_calls/README.md) adds
`Capply` and direct symbol operands, with six caller shapes, two helper bodies,
and a documented void-call boundary. Reproduce with
`./experiments/05_direct_calls/generate_ir.sh`. Total native comparisons are now
42,700; semantic types and embeddings remain deferred.

[Experiment 06: booleans](experiments/06_booleans/README.md) adds `Csubi`,
`Clsl` and the static-exit rules required by short circuiting. Reproduce with
`./experiments/06_booleans/generate_ir.sh`. The former Experiment 04 boolean
boundary is now supported. The complete suite passes 57,680 native comparisons;
semantic enrichment and embeddings remain deferred.

[Experiment 07: tuples](experiments/07_tuples/README.md) adds native-width
constants, dynamic allocation, field addresses and loads. Run
`./experiments/07_tuples/generate_ir.sh`; the constant-tuple boundary has its own
script. Total native comparisons: 69,780. Integer pattern matching and recursion
are the next intended milestone per the researcher's revised order.

[Experiment 08: integer matching and recursion](experiments/08_integer_matching_recursion/README.md)
keeps factorial in the main example and ten edge cases in separate folders.
Run its `generate_ir.sh` and `generate_cases.sh`. It adds unsigned `Ccmpa`,
structural `switch` and closed-call-group validation; recursive calls retain
`Capply`. Total native comparisons: 76,254. See the report for tested domains
and the distinction between recursive value semantics and tail-call stack usage.

[Experiment 09: records](experiments/09_records/README.md) keeps one simple
constructor in example.ml and eleven additional examples in separate folders.
Run its `generate_ir.sh`, `generate_cases.sh` and `generate_boundaries.sh`.
It reuses allocation/load/address opcodes and extends tag-0 blocks to one field.
The complete suite now covers 89,454 native comparisons. Mutation, floating
record layouts and static data remain explicit boundaries; see the report.

Experiment 10 implements [ordinary algebraic data types](experiments/10_algebraic_data_types/README.md)
with a small main example and [nine separate cases](experiments/10_algebraic_data_types/cases/WALKTHROUGH.md).
It adds Cand and generalizes constructor allocation tags, unsigned header-byte
loads and static-handler arguments. All 11,000 new native comparisons pass
(100,454 overall); 121 earlier saved SSA files remain unchanged. Stop for review.

Experiment 11 implements [lists](experiments/11_lists/README.md) using the existing
variant, field-access and recursive-call rules. A minimal prepend example and
[eleven separate cases](experiments/11_lists/cases/WALKTHROUGH.md) cover traversal,
rebuilding, tail sharing and short circuiting. All 13,200 new native comparisons
pass (113,654 overall); 146 earlier saved SSA files remain unchanged. Stop for review.

Experiment 12 adds [heap-backed integer references](experiments/12_references/README.md)
with ordered result-free Cstore/void Capply instructions and Word_int loads for
incr. [Eleven separate cases](experiments/12_references/cases/WALKTHROUGH.md) cover
aliasing, control flow, calls and mutations. All 13,200 new native comparisons
pass (126,854 overall); 177 earlier saved SSA files remain unchanged. Local
reference promotion and pointer write barriers remain explicit boundaries.

Experiment 13 fills the [optimized local-reference gap](experiments/13_local_references/README.md)
using Clet_mut/Cassign value tracking and state phis. A small main source plus
[16 cases](experiments/13_local_references/cases/WALKTHROUGH.md) pass 18,700 new
native comparisons (145,554 overall); 204 prior SSA files remain unchanged.
Loops remain a tested boundary. Runtime exceptions are covered in Experiment 14 below.

Experiment 14 adds [exceptions](experiments/14_exceptions/README.md): a simple
raise/catch example and [19 separate cases](experiments/14_exceptions/cases/README.md).
`Craise` keeps its original kind; protected `Capply` has normal/exception edges.
Handler phis preserve exception values and mutable-local state. 22,000 new
native/Cmm/SSA comparisons pass (167,554 overall). A native test also exposed and
fixed operand staging for mutable locals; three older examples have regenerated
instruction order. Static payload data and runtime/GC failures remain explicit
limits. No closures, semantic enrichment or embeddings were added. Stop for review.

Experiment 15 implements [unary closures](experiments/15_closures/README.md): a
minimal captured adder plus [15 cases](experiments/15_closures/cases/README.md).
Checked tag-247 allocation, code/environment fields, static unary closure data,
and indirect Capply reuse the original operation names. All 17,600 new native
comparisons pass (185,154 overall); all 288 earlier SSA files remain unchanged.
General currying, multi-argument dynamic calls and mutually recursive closure
groups remain future work. No semantic enrichment or embeddings. Stop for review.

## Experiment 16 — currying and partial application

[Experiment 16](experiments/16_partial_application/README.md) covers currying
and partial application. The main example and 14 cases pass 16,500 native/Cmm/SSA
comparisons. See the [case index](experiments/16_partial_application/cases/README.md).

## Experiments 17 and 18 — higher-order functions and polymorphism

[Experiment 17](experiments/17_higher_order_functions/README.md) covers
callbacks, composition, recursive list functions and callback effects.
[Experiment 18](experiments/18_polymorphism/README.md) exercises the same
polymorphic function at different concrete types. Both remain in Phase I.
The two suites add 34,100 native/Cmm/SSA comparisons.

## Experiments 19–21 — abstraction, arrays and loops

| Experiment | Main observation | Programs | Native/Cmm/SSA comparisons |
|---|---|---:|---:|
| [19 · Abstract types](experiments/19_abstract_types/README.md) | Same public interface, different private layouts | 7 | 7,700 |
| [20 · Mutable integer arrays](experiments/20_arrays/README.md) | Bounds checks, computed addresses and stores | 9 | 9,900 |
| [21 · Loops](experiments/21_loops/README.md) | Cyclic control flow and loop-carried phis | 11 | 12,100 |

Each experiment links to the compiler dumps, generated SSA, walkthrough and
individual cases. All three remain in Phase I.
