# Experiment 14 — exceptions

This user-approved milestone follows optimized local references. It implements
explicit raises and handlers, including exceptions propagated by direct calls.
The environment remains OCaml 4.14.2, non-Flambda, amd64 Linux, 64-bit words and
63-bit source integers. No semantic annotations or embeddings are introduced.

## Start with this example

```ocaml
let compute x y =
  try if x < 0 then raise Exit else x + y
  with Exit -> y
```

`compute 3 10` returns 13; `compute (-3) 10` raises Exit internally and returns 10
from its handler. Read the actual [nested Cmm](dumps/cmm/pretty/example_expression.txt),
[SSA](dumps/ssa/example.ssa), and [side-by-side walkthrough](WALKTHROUGH.md).
The full [stock Cmm](dumps/cmm/raw/example.txt) also contains module initialization
and static closure data, which are not translated as computational functions.

In simple terms:

1. `Ctrywith(body, exn, handler, dbg)` says: evaluate the body; if it raises,
   bind that exception to `exn` and evaluate the handler.
2. `Exit` already has a runtime identity. Here the compiler loads it from
   `camlStdlib + 16`. This is a byte offset in this pinned module layout, not
   a new exception opcode or a universal offset for other compiler versions.
3. `Craise Raise_notrace` transfers that value to the nearest active handler.
   There is no normal result temporary and no execution of the remaining body.
4. The handler compares the caught value with the identity of Exit. On a match
   it returns `y`; otherwise it raises the same exception outward.
5. Normal completion and handler completion join using our existing `phi` rule.
   Tagged addition is still two original `Caddi` operations, including `-1`.

The stock compiler emits `Raise_notrace` for these builds without `-g`. The IR
retains the actual `Lambda.raise_kind` even when source syntax says `raise`.
Synthetic tests additionally verify `Raise_regular` and `Raise_reraise` payloads.
We preserve these distinctions; the test interpreter does not simulate backtraces.

## New rules and generalization

| Cmm construct | SSA treatment |
|---|---|
| `Ctrywith` | Create a handler block; temporarily install it while translating the body. Translate its handler under the outer exception context. Join only paths that return normally. |
| `Cop(Craise kind,[value],dbg)` | Emit the original `Craise [kind=...]` as a terminator, with either `handler bN` or `propagate`. Preserve debug information and Cmm tree path. |
| Direct `Capply` inside a protected body | Preserve `Capply` and its result type, but give it normal and exceptional successors. Define each outcome only on its own successor. |
| Exception binding | Use the raised operand directly for one incoming edge; use a `phi` for several incoming exceptions. |
| Mutable locals at a handler | Snapshot the current SSA operands at each exceptional edge and merge them with state phis. Updates before raising remain visible. |
| Runtime module-table symbol | Preserve it as a `Data_symbol`, printed `&camlStdlib` or `&camlExample`. Direct callee symbols still print `@...`. |

The new internal terminator variant `Invoke` is a control-flow representation,
not a replacement computational opcode. The printed operation remains:

```text
%t0 {mach_type: val} = Capply @callee, %x normal b2 exception %t1 {mach_type: val} b3
```

`%t0` exists only on normal completion; `%t1` exists only on exceptional
completion. Private successor blocks make ordinary dominance checks sufficient
to enforce this restriction. Void calls have no result temporary. Calls outside
a local handler remain ordinary `Capply` instructions; an exception escapes the
function. A function with no normal return is printed with `{mach_type: void}`;
this records absence of a returned machine value, not source-level `unit`.

The translator requires an explicit `data_symbols` context for module roots.
The CLI supplies Stdlib and the current compilation unit. This does not load or
translate arbitrary static data. The declared roots are assumed initialized.
Cmm symbols have machine type Int in the pinned selector; the validator permits
these explicit symbol operands as memory bases without treating all Int values
as pointers. Machine metadata remains separate from future semantic types.

## Payload representation

For `exception E of int`, raising `E x` allocates an ordinary two-field block:

```text
header: 2048 = (2 << 10) | 0
field 0: pointer to E's unique exception descriptor
field 1: tagged x
```

The generated code loads E's descriptor from the current module table. Matching
`E n` compares field 0 with that descriptor, then loads field 1 (byte offset 8)
as `n`. Existing `Calloc`, `Cload`, `Cadda` and `Ccmpi` rules already handle this.
A constant exception such as `Exit` or custom `Stop` is the descriptor itself;
raising it does not allocate a fresh payload block. Descriptor identity, rather
than the spelling of an exception name, determines matching.

## Operand-staging correction discovered during this experiment

Case 09 revealed a real gap in the earlier eager operand traversal:

```ocaml
let r = ref x in
try check (r := y; x) + !r with Exit -> !r
```

In the actual Cmm, `r` is a mutable local register. OCaml 4.14.2's selector can
leave a simple `Cvar r` read until after the other operand has assigned `r`.
For this pinned compiler, `x=0,y=1` returns 1; reading `r` eagerly produced 0.
`lib/cmm_arguments.ml` now follows `selectgen.ml`'s two stages: force operands
that cannot be deferred right-to-left, then evaluate deferred simple operands
right-to-left, retaining their original argument positions. Effects/coeffects
control deferral; a mutable heap load cannot move across an arbitrary effect.
Constants, immutable bindings and existing arithmetic retain their meaning.
This correction also changes saved instruction ordering in record cases 04/08
and the list-reverse helper; their artifacts are regenerated and native tests pass.
The structured Cmm and SSA interpreters share this audited operand scheduler,
so native execution is the independent check for its scheduling decisions.

## Cases and validation

The main example plus [19 isolated cases](cases/README.md) exercise normal paths,
multiple handlers, payloads, nested handlers, reraising, unmatched propagation,
direct and recursive calls, always-raising functions, optimized locals, heap
updates, effect-only handlers, guards, wildcard catches, `raise_notrace`, custom
constant exceptions, and exceptions during operand/payload evaluation.
Each has its own source, harness, compiler dumps, SSA and walkthrough.

```sh
dune build
dune runtest
sh experiments/14_exceptions/generate_ir.sh
sh experiments/14_exceptions/generate_cases.sh
sh experiments/14_exceptions/generate_boundaries.sh
```

All **22,000 native/Cmm/SSA outcome comparisons** pass: 100 combinations of
boundary values and 1,000 deterministic random pairs per fixture. Both normal
results and escaping exception identities/payloads are checked. Tests also
compare execution traces (operations/branches across calls), complete test-heap
contents, original opcode payloads/literals/debug locations, CFG dominance and
phi predecessors. Structured compiler-libs Cmm must equal the stock `-dcmm`
dump, and independently rerunning the CLI must reproduce each saved SSA file.
Three synthetic raise-kind cases and seven invalid CFG/subset checks pass.
Full `dune runtest` passes. Aggregate native comparisons through Experiment 14:
**167,554**. The prior saved-output audit found **236 of 241** files unchanged;
five files (including two entry aliases) change only with the documented staging
correction. Their regenerated outputs are included.

The test-only runtime initializes Stdlib exception identities and discovers
custom constructor slots from structured module-entry `Clet`/root-store nodes.
It supplies deterministic abstract addresses, independently for Cmm and SSA.
Native harnesses use actual runtime exceptions and source patterns. We do not
present test initialization as translated module startup or a production runtime.

## Explicit limits

- This is selected-function translation, with initialized module tables and
  successful allocations. Module startup, descriptor creation (`caml_fresh_oo_id`),
  GC, resource exhaustion, asynchronous signals, stack overflow and backtrace
  recording are not modeled.
- Local handler edges model explicit `Craise` and direct `Capply` exceptions.
  Cextcall, indirect/closure calls and runtime checked primitives remain outside
  the supported operation subset. Allocation failure is excluded by the memory
  model; it is not silently claimed as a tested handler edge.
- A retained `Ctrywith` with no modeled exceptional source currently rejects
  explicitly. We have not added an optimization that removes such handlers.
- Static payload data (for example `invalid_arg "negative"`) remains unsupported,
  as does the static location payload of the earlier nonexhaustive-list fixture.
  Supporting `Craise` alone does not make all built-in exception sources supported.
- Examples use integer payloads and the already supported scalar/ordinary heap
  subset. This is broad exception-control-flow coverage, not all OCaml payloads.
- Loop-carried mutable locals, pointer write barriers, closures, source-semantic
  enrichment and embeddings remain separate future milestones.

The two [boundary fixtures](boundaries/README.md) save the exact diagnostics.
Stop here for researcher review before another feature.
