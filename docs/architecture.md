# Architecture through Experiment 04

The initial workspace contained only the project specification and no reusable
implementation. The `.git` directory is not a usable Git repository in this
environment. Existing compiler and switch files are read only for this work.

## Components and decisions

| Component | Responsibility and reason |
|---|---|
| `lib/cmm_extract.ml` | Run the verified non-Flambda pipeline to obtain `Cmm.phrase list`. Keeps compiler setup separate from lowering. |
| `lib/ssa.ml` | Small algebraic IR: parameters, constants, temporaries, instructions, labeled blocks, phis and typed `Ret`/`Br`/`Condbr` terminators. No arbitrary instruction strings. |
| `lib/ssa_builder.ml` | Per-function temporary/block counters and pending blocks; deterministic IDs, explicit current block and termination checks. |
| `lib/cmm_to_ssa.ml` | Recursively lower supported expressions and structured conditionals, resolve lexical bindings and preserve Cmm operand positions. |
| `lib/cmm_subset.ml` | Share the supported-operation, arity, result-type and shift-count rules between lowering and validation. |
| `lib/cmm_names.ml` | Exact constructor spellings for diagnostics/inspection. Listing a name does not implement that operation. |
| `lib/ssa_validate.ml` | Check CFG targets, reachability, dominance, phi edges, definitions, references, opcode arity and machine types before printing. |
| `lib/ssa_printer.ml` | Deterministic custom SSA text using original operation names. |
| `bin/main.ml` | Select an exact Cmm function symbol, save extracted Cmm and print validated SSA. |
| `tools/print_cmm.ml` | Inspect the selected constructor tree and show omitted phrases. |
| `tools/print_cmm_expression.ml` | Print only the selected body as nested constructor syntax; preserve variable identities, constants and operations, abbreviating debug information as `dbg`. Save as `dumps/cmm/pretty/example_expression.txt`. Unsupported constructs fail explicitly. |
| `tools/print_typedtree.ml` | Read a `.cmt` with `Cmt_format.read_cmt` and display arithmetic, nonrecursive local bindings and conditionals. No SSA annotations or provenance inference. |
| `tools/generate_ir.sh` | Shared dump/extraction/reproducibility/validation workflow, parameterized by experiment directory, exact symbol, test executable and harness. Small per-experiment wrappers retain the original entry points. |
| `tests/` | Independent Cmm/SSA interpreters using 64-bit words, a separately compiled native harness, structural and rejection checks. |

## Extraction

`Compile_common.with_info` initializes paths and the typing environment.
Parsing/typechecking produces a `Typedtree.implementation` and a `.cmi` under
the requested output prefix. The extractor follows `Optcompile.clambda`:
`Translmod.transl_store_implementation`, `Simplif.simplify_lambda`, then
`Closure_middle_end.lambda_to_clambda`. The backend module is wired to the same
`Compilenv`, `Import_approx`, `Arch` and `Proc` interfaces as `Optmaindriver`.
`Cmmgen.compunit` returns structured phrases; the extractor also appends the
external-primitive reference data phrase that `Asmgen` adds (empty here).

The extractor stops before instruction selection. It writes no assembly and
does not replace the stock compilation used for native artifacts. The full
`Printcmm` rendering matches the stock dump byte for byte, including symbols,
stamps, debug locations, data and initialization. This text comparison is a
regression check, not the lowering input.

Compiler APIs are version-specific and stateful. We explicitly reject a second
extraction in the same process, following `Compile_common.with_info`'s warning.
The runtime guard requires the exact verified compiler/target configuration.
This is a minimal driver for these experiments, not a replacement `ocamlopt`
supporting arbitrary command-line flags, packages or Flambda.

## Representation and traceability

SSA stores `Cmm.operation` directly, including constructor payloads.
`Caddi`, `Cmuli`, `Casr` and `Ccmpi` are accepted now. The first three have
no attributes; `Ccmpi` stores its original comparison predicate payload. `Casr` is restricted to literal shift counts in `0..63`
on this 64-bit target. This is an explicit supported subset, not a claim that
Cmm itself forbids variable shift counts. This keeps the base opcode
and operation payload separate without inventing a parallel operation enum.
Unsupported operations cannot pass validation or printing.

Parameters retain `Backend_var.With_provenance.t`; lookups use
`Backend_var.Map` keyed by original identity. The printer uses `unique_name`
(`x_269`) while the compiler dump uses `x/269`; these denote the same identity.
Temporary values occupy a separate ADT constructor from parameters.

Instructions preserve their Cmm `Debuginfo.t` and a zero-based child path from
the function body. In Experiment 01, `%t0` maps to `body.arg0`, and `%t1` to `body`. Constant
operands preserve their literal machine value and debug information. Function
debug information is retained. These paths are structural traceability within
this compilation, not a semantic Typedtree-to-SSA provenance algorithm.
For `Cop`, a child index is its operand position. For `Clet`, child 0 is the
defining expression and child 1 is the body. The existing `.argN` display is
retained for both, with the convention stated in the readable Cmm report.
For `Csequence`, child 0 is the first expression (discarded result) and child 1
is the second. Sequence order is always first-then-second.

SSA text labels machine types explicitly: `%t0 {mach_type: int}`, parameters
such as `%x_269 {mach_type: val}`, and function results `-> {mach_type: int}`.
The same notation applies to phi results. The printer formats the stored
`machine_type` field; it does not infer types. Operations use our verified
subset of `Selectgen.oper_result_type`, parameters retain `fun_args` types,
constants use `typ_int`, bindings preserve their defining value's type, and
phis use the compiler's machine-type join. Future semantic metadata belongs
in a separate explicitly named field, such as `semantic_type`; none is emitted
or inferred yet. The source specification's SSA snippets are illustrative;
this explicit notation follows the researcher's subsequent clarification.

Machine types remain `Cmm.machtype` arrays. The supported subset accepts only
scalar `Val` and `Int` parameters; it explicitly rejects other parameter types.
Constants and all four supported operation results have `typ_int`. `Cmm.fundecl` has no result-type
field: the SSA return machine type is derived from its supported body.

Machine `Int` does not mean source-level `int`. In Experiment 01 the outer addition produces a
tagged integer on tagged inputs, even though the compiler classifies the
operation's result as `Int`. The inner sum is even and is not itself a tagged
integer. Neither runtime representation nor source semantic types are added
as SSA annotations in this phase.

## Experiment 02 generalization

`Cmm_to_ssa` handles supported `Cop (opcode, args, dbg)` nodes through a single
recursive operand-list traversal. It lowers the tail before the head, then
conses the head operand back into its original position. The same mechanism
flattens all nesting depths for the supported operations. The original opcode,
literal values and tree are preserved; the translator adds no optimizations.
The shared subset checker is consulted before emission and again by validation.

The builder, SSA ADTs and printer needed no structural changes. The two
independent Cmm/SSA evaluators and common test helpers now live in
`tests/arithmetic_support.ml`; each experiment keeps its own structural checks
and native harness. Experiment 02 checks exact Cmm reconstruction from the
SSA def/use graph and explicit right-before-left tree paths. The original
Experiment 01 assertions remain in place.

## Experiment 03 generalization

The recursive lowering function now takes its environment explicitly:
`expression env path expr`. For `Clet (binding, definition, body)`, it lowers
the definition once in `env`, then lowers the body in a persistent map extended
with the original `Backend_var.With_provenance.var binding` and the resulting
`(operand, machine_type)`. The outer map is unchanged. This is a nonrecursive
binding: it is not visible in its own definition, and it cannot escape into a
sibling expression or the enclosing scope.

Different bindings with the same spelling have different compiler identities.
They coexist in the map; name-based shadowing needs no special rewriting.
Reusing an already active compiler identity for a new binding is diagnosed as
malformed input. This is distinct from valid source-level shadowing.

The local variable becomes an alias of its defining SSA operand. `sum/271`
in Experiment 03 resolves to `%t1` at both use sites; no move, assignment,
`Clet` opcode or extra definition is emitted. Constant and parameter aliases
also need no instructions. Even an unused defining computation is lowered;
there is no dead-code-elimination pass.

The SSA ADTs, builder, operation subset, validator and printer need no new
representation for immutable bindings. Parameter bindings retain provenance
in the SSA parameter records as before. Local binding objects/provenance remain
in the original structured Cmm and dumps; they are used for identity lookup
but not serialized in a separate SSA binding table. Instruction paths/debug
information provide traceability back to that Cmm. The SSA text alone does not
reconstruct the original local-let syntax or source names.

The Cmm test interpreter now evaluates `Clet` in its own lexical environment.
The SSA interpreter is unchanged. The new test checks the actual six-operation
output and shared temporary, 11 direct lexical cases, nine negative cases and
native arithmetic. The Experiment 01 rejection fixture that reused a parameter
identity as a local binding is retained and labeled as a duplicate-identity
error, since ordinary `Clet` is now supported.

## Expanded let-binding suite

`experiments/03_local_let/cases/` adds 14 source-level fixtures with complete
compiler artifacts and native checks. Each has its own `Example.compute`,
compiled in a separate process/directory. The shared generation script accepts
an optional test case identifier and forwards it through `tests/run.sh`;
the original four-argument use remains valid. `generate_cases.sh` also writes
a combined source/Cmm/SSA walkthrough from the actual artifacts.

The wildcard case introduces `Csequence` and `Ctuple []` in discarded position.
Lowering now distinguishes a value-producing context (`expression`) from a
discarded-result context (`discard`). The latter traverses sequences and lets,
emits every supported computation, and accepts the empty tuple as void without
inventing an SSA word. It shares the `bind` helper with value lowering to keep
lexical scopes identical. Returning void or using it as an arithmetic operand
fails explicitly; nonempty tuples and effectful operations remain unsupported.
This adds no SSA instruction or opcode and does not alter arithmetic.

`test_let_cases` checks fixed compiler profiles and worked examples, every
original `Cop`'s instruction trace, and 1,100 native/Cmm/SSA comparisons per
case. It does not assume every source binding survives compilation. In
particular, aliases can disappear, whereas the named-unused and wildcard
computations in these examples remain in Cmm and must remain in our SSA.
`test_discard` separately checks sequencing order, void handling and rejection
of unsupported computations even when their results would be discarded.

## Experiment 04 generalization

`Ssa.func` retains `entry` and adds remaining blocks. Blocks contain separate
phi and ordinary-instruction lists plus one mandatory terminator. The builder
uses mutable pending blocks only during construction, rejecting emission after
termination and unfinished blocks at export. Separate counters provide stable
temporary and block IDs. The CFG extension preserved the original straight-line rendering. The later
explicit `{mach_type: ...}` notation updates all outputs consistently.

`Cifthenelse` lowering creates then/else/merge blocks. The helper `branch`
lowers the condition, emits a conditional terminator and enters the then block.
The expression/discard callers lower their arm bodies and terminate each arm's
actual final block with a jump to the merge. Expression lowering emits a phi
with those predecessor labels and values; discard lowering emits no phi.
Nested conditionals and conditionals in operands reuse exactly this mechanism.
There is no special per-example translation or source keyword matching.

`Cmm_subset.join` delegates the scalar type join to `Cmm.lub_component`,
matching the register-join lattice used by the compiler. `Ccmpi` is an additional
binary computational operation, and its original predicate stays in the stored
compiler ADT. The text printer displays it as a separate attribute.

The validator collects block edges and definitions, checks reachability and
computes dominator sets. Ordinary uses are checked at their instruction position;
phi operands are checked at the end of their specified predecessor. Every phi
must cover the exact predecessor set once and have the joined machine type.
This validates structured lowering without dominance-frontier insertion.

The test Cmm interpreter traverses only the selected branch, while the SSA
interpreter follows CFG edges and chooses phi inputs by predecessor label.
Both can record computation and branch traces. Tests compare those traces and
64-bit results against one another, and compare results to stock native OCaml.
Every conditional edge in the supported suite is exercised. A separate source
boundary verifies explicit rejection when the compiler uses `Ccatch`/`Cexit`.

## Deliberate limits

Only one selected function is translated per invocation. CFG support is limited
to structured scalar conditionals; loops, switches, static handlers/exits,
exceptions, effects and calls have no lowering rules. Function code-generation
options and polling attributes are not modeled in the research SSA. The
original Cmm remains available for inspection. Closures, module initialization,
data, linking and GC behavior are outside the equivalence claim.

## Experiment 05 — direct scalar calls

`Capply` is now supported with its original result-machtype payload (`Int` or
`Val`) and a leading direct `Cconst_symbol` operand. SSA stores that callee as
`Symbol (name, debug)` and prints `@name`; it is not a source type or an opcode.
Arguments are lowered right to left with positions preserved. The resulting
instruction retains `Capply`, call debug/path and result type. Calls compose
with existing bindings, operations and phi joins; tail-position calls emit
`Capply` plus `ret`. No new control-flow opcode is needed.

Symbols are rejected outside callee position. Indirect calls and void/float/
multi-component results remain unsupported. Symbol resolution and cross-function
arity validation are not part of the single-function SSA validator. See the
[Experiment 05 report](../experiments/05_direct_calls/README.md) for actual
source, artifacts, rules, validation and the discarded-call boundary. Earlier
sections describe the supported subset before this extension.

SSA renders calls as `%t0 {mach_type: val} = Capply @callee, ...`.
The call result type appears once on the definition; the original `Capply`
payload remains stored and validated. Cmm inspection tools can still display
that payload explicitly. Comparison attributes remain visible in SSA.

## Experiment 06 — boolean values and static exits

Current additions: `Csubi` (64-bit modular subtraction) and `Clsl` (left shift,
literal counts 0..63), both returning machine `Int`. Source false/true are
machine 1/3, while comparison conditions use 0/1. Preserve all tagging and
false-value comparisons in actual Cmm; do not infer source boolean annotations.

Support `Ccatch (Nonrecursive, [(id, [], handler, dbg)], body)` and argument-free
`Cexit`. Ccatch scopes an original handler identity over the body; Cexit emits
`br` to its handler and supplies no value or fallthrough. Nonrecursive handlers
see the outer static-handler environment and the catch's lexical environment.
Paths use catch body=0 and handler=1. Empty handler lists delegate to their body.
Multiple/recursive/parameterized/unreferenced handlers remain explicitly rejected.

Conditional/catch joins now collect only returning predecessors. Two returning
paths merge with phi, one returns its operand through the merge, and zero
returning paths remove only the untouched reserved merge and propagate the
no-fallthrough signal. No computations are discarded. Existing returning-only
conditional behavior and machine-type joins are preserved. Static jumps reuse
existing structural SSA operations; no new arbitrary computation names appear.

See [Experiment 06](../experiments/06_booleans/README.md) for actual Cmm/SSA,
source references, coverage and limits. Earlier blanket rejections of Ccatch/
Cexit describe the previous milestones; the explicit subset above supersedes
them. Runtime exception handlers remain unsupported.

## Experiment 07 — dynamic tuples

Supported additions: `Cconst_natint` becomes a native-width constant operand;
`Calloc` preserves a literal tag-0 header and at least two fields, producing Val;
`Cadda` preserves word-aligned nonnegative literal offsets, producing Addr;
`Cload (Word_val, mutability)` preserves its attributes and produces Val.
Calloc initialization is atomic at this research-IR level; no new stores are
invented. Source heap tuples are not nonempty Cmm Ctuple expressions.

Addr is now admitted for intermediate address definitions and load/address
operands, with operation-specific checks. It is rejected in ordinary arithmetic,
call arguments, tuple fields and joins; lowering rejects derived-address returns.
Cconst_natint preserves nativeint/debug internally and renders a decimal literal.
The test-only abstract heap models successful allocation and reads, not GC or
mutation. Static tuple constants still require unsupported data-symbol resolution.
See [Experiment 07](../experiments/07_tuples/README.md) for source-grounded rules,
examples, native validation and explicit limitations. Earlier subset descriptions
are superseded only by these additions.

## Experiment 08 — integer matching and recursion (revised order)

Recursive and mutually recursive functions use unchanged direct Capply symbols.
`Ssa_program.check_closed` adds an optional group check: register all functions,
reject duplicate/unresolved symbols and check argument counts. It admits cycles;
it neither unrolls functions nor infers source/ABI types. Single-function lowering
remains available. Tail calls use ordinary Capply/control flow; constant-stack
execution is not guaranteed by this research IR/interpreter.

Ccmpa is now supported with its original predicate and unsigned machine-word
comparison semantics, returning Int. It is needed for integer-match range checks;
replacing it with signed Ccmpi would mishandle negative inputs.

Cswitch lowers its selector once, creates one block per case-array entry and a
merge, and emits structural Switch with targets[k] = case_label[index[k]].
Repeated entries share blocks. Only returning case exits become phi predecessors;
static exits continue through existing handlers. Selector path=0, case N path=N+1.
Switch/case debug metadata is retained. Cmm has no default switch arm; retain the
surrounding bounds-check decision tree. Validators check nonempty tables, valid
indices/targets, selector Int, reachability, dominance and phi predecessors.
Unreferenced case entries and unsupported void-case forms remain outside the
validated lowering subset. Selector range is checked dynamically in test
interpreters, not proven by the SSA validator.

See [the main factorial report](../experiments/08_integer_matching_recursion/README.md)
and its ten separate case folders. Earlier statements deferring all switches or
recursive calls are superseded by this explicit subset. Nonexhaustive-match
exceptions, captured recursive closures and ADT/list matching remain deferred.

## Experiment 09 — regular records (deferred roadmap feature)

Regular boxed records reuse tag-0 Calloc, Cadda and Cload Word_val. The allocation
subset now accepts one or more fields, not just the two-or-more required for
tuples. The literal native-width header must exactly equal field_count << 10;
zero fields and nonzero tags remain rejected. Existing result/operand machine
types, address restrictions, call handling and CFG joins are unchanged.

Record projection and destructuring follow actual field offsets/loads. Small
functional updates in the fixture create fresh allocations and preserve the
old record. Source field names and record type names are not invented as Cmm
attributes or SSA opcodes. An explicit unboxed single-field record lowers to
its payload with no allocation. Mutable assignment, float-only representation,
static constants and large update paths requiring copies/stores remain outside
the validated subset. The human-only Typedtree inspector displays declarations,
record construction, access and patterns; no semantic annotations are added.

See [Experiment 09](../experiments/09_records/README.md) and its eleven separate
cases, including actual Cmm/SSA and native validation. The tuple test heap is
shared by both suites through aggregate_heap_support; production translation
uses no interpreter heap. Existing descriptions of the two-field minimum are
historical and superseded by the nonempty tag-0 block rule above.

## Experiment 10 — ordinary algebraic data types

The current subset supersedes the historical tag-zero-only allocation rule:
Calloc accepts nonempty blocks with matching literal size, tag 0..245 and zero
color bits. Cand is a new scalar bitwise opcode (Int result). Cadda additionally
accepts -8, the header offset on this pinned target. Cload Byte_unsigned preserves
its mutability and returns Int; Word_val still returns Val. This represents the
compiler's immediate/block tests and constructor-tag reads without semantic inference.

Single nonrecursive Ccatch handlers now accept scalar Int/Val parameters.
Cexit evaluates arguments right to left, checks arity and machine compatibility,
and records predecessor/value edges. Handler parameters use incoming phis or a
single predecessor's operand, scoped only to the handler. Phi types are actual
incoming joins, possibly narrower than the declared Val constraint. Multiple and
recursive handlers remain unsupported. Existing argument-free behavior is unchanged.

See [Experiment 10](../experiments/10_algebraic_data_types/README.md) and its nine
separate cases for memory layouts, tag-sensitive validation and explicit limits.
Semantic enrichment, embeddings and subsequent features remain deferred.

## Experiment 11 — lists

Lists reuse the existing ordinary-variant and recursive-call rules; production
lowering and the opcode vocabulary are unchanged. On the pinned target, [] is
immediate 1, while a cons cell is Calloc with header 2048 and head/tail fields.
Cand xs,1 distinguishes the two constructors for valid list inputs. Head is
Cload Word_val at offset 0; tail is Cload Word_val at offset 8 via Cadda.
No tag-byte read is needed for the sole block constructor. Source element/list
types are not inferred from these operations or machine Val annotations.

Existing right-to-left operand evaluation, conditionals/phis, Capply recursion
and static exits handle traversal, reconstruction and short circuiting. Tests
add a list view over the abstract heap, check fresh rebuilt spines and shared
tails, and compare native/Cmm/SSA results and traces. Source tail recursion still
does not promise constant-stack execution in the custom SSA interpreter.
See [Experiment 11](../experiments/11_lists/README.md) and its eleven separate cases.
Static list constants and nonexhaustive-match exceptions are explicit boundaries;
higher-order callbacks and later roadmap features remain deferred.

## Experiment 12 — heap-backed integer references and ordered effects

Cstore Word_val/Word_int Assignment is supported in discarded effect context.
Its original address/value order and right-to-left evaluation are preserved;
result type is Cmm.typ_void. Ssa.instruction.result is now an optional ID, with
None for stores and void direct Capply. Effects remain in the ordered block
instruction list, consume no temporary IDs, and cannot be scalar operands.
The validator enforces result presence/type, arity, address type and dominance.
Scalar calls keep their prior text; void calls print without a result definition.
Cload Word_int is added (Int result) for incr; its load/store chunks and mode
are preserved. Csequence and discarded conditionals compose these effects.

This is ordinary value SSA with ordered memory effects, not Memory SSA or an
alias-aware optimization pass. No load/store reordering or elimination is done.
The old record assignment and discarded-call boundaries are now supported by
these rules. Clet_mut/Cassign promotion and Cextcall caml_modify write barriers
remain explicit limits, as do initialization stores and general void functions.
See [Experiment 12](../experiments/12_references/README.md) and its eleven cases.
No semantic annotations or embeddings were added; stop for researcher review.

## Experiment 13 — optimized local references

Clet_mut now binds an original identity in a separate mutable-value environment;
Cassign lowers its RHS and replaces that identity's current SSA operand, only
in effect context. Cvar uses the current binding; immutable snapshots remain
unchanged. No allocation, load, store or assignment opcode is invented for
promoted locals. Definition/body paths are 0/1; assignment RHS path is 0.

Branch conditions run before state snapshots. Actual outgoing CFG edges record
persistent states; joins use phis for differing scalar values and reuse equal
operand/type pairs. Discarded switches preserve state effects. Single nonrecursive
Ccatch/Cexit transfers carry edge state before scope unwinding and merge only
handler-visible identities, independently of handler argument phis. Effect-only
handlers are handled as effects. No Memory SSA or pruned-phi optimization is added.

Actual operand types are retained: declared Int locals may start from Val
parameters in real Cmm, and Int/Val merges use Cmm.lub_component. Unsupported
local types/Addr values, invalid identities and assignments in value positions
fail. Recursive handlers/loops still require separate backedge handling.
See [Experiment 13](../experiments/13_local_references/README.md). The former
promoted-local boundary is now supported. Exceptions are next, not implemented.

## Experiment 14 — exceptional control flow and operand staging

See the [experiment and full rules](../experiments/14_exceptions/README.md).
This section supersedes earlier milestone statements that runtime exceptions
are entirely unsupported and that eager right-to-left flattening is sufficient.

- `Ctrywith` installs a scoped handler while lowering its body. The handler runs
  under the outer exception context; normal results join with the existing phis.
- `Craise of Lambda.raise_kind` is an original computational opcode used as a
  terminator: one exception operand, no result, and a local handler target or
  outward propagation. Its kind/debug/path survive unchanged. It is not renamed.
- Protected direct `Capply` is represented internally by an `Invoke` terminator,
  still printed `Capply`, with private normal and exceptional successors. The
  result (if nonvoid) is defined only on the normal edge; the exception value
  is `{mach_type: val}` and defined only on the exceptional edge. Validation
  includes both edges in predecessor/reachability/dominance analysis. Closed-call
  checks include terminator calls as well as ordinary call instructions.
- Raised values and current mutable-local operands are recorded on exceptional
  edges. Shared handlers merge both with phis. Heap effects remain ordered
  memory operations and are not rolled back on exceptions.
- Explicit `Data_symbol` operands represent supplied initialized module tables;
  the CLI supplies Stdlib/current-unit roots. They print `&name`, separately from
  `@callee`. `Cconst_symbol` is not a new computational opcode; arbitrary static
  objects remain unsupported. Symbols have machine Int, with specific address
  validation for these declared roots.
- `lib/cmm_arguments.ml` implements the pinned selector's operand staging:
  nondeferable expressions first right-to-left, then deferred simple expressions
  right-to-left. Cvar reads have no coeffect in OCaml 4.14.2, including mutable
  register reads. This corrects eager snapshots when another operand assigns the
  register. Argument positions and Cmm operations remain unchanged.

No semantic `exn` annotation is inferred. `{mach_type: void}` on a function with
only raising paths means no normal returned word, not source-level `unit`.
`Ctrywith` and `Invoke` are structural representations; the computational vocabulary
adds only `Craise`. `Capply`, allocation, loads and comparisons retain their names.
The textual `handler`, `propagate`, `normal` and `exception` clauses describe CFG
outcomes, not additional Cmm computation.

Scope assumes initialized runtime roots and successful allocation. Runtime/GC
failures, backtrace execution, module initialization, indirect calls and static
payload data remain unmodeled. A try with no modeled exceptional source rejects
explicitly. The old nonexhaustive-list fixture now rejects its static payload
symbol rather than `Craise` itself.

## Experiment 15 — closure environments and indirect calls

`Cmm_closure` recognizes the pinned 64-bit unary representation and extracts
exact static unary closure declarations from structured `Cdata`. The CLI passes
known function code symbols and recognized static data symbols into lowering.
`Ssa.Symbol` is now valid as a direct callee or a checked closure code field;
`Data_symbol` also represents an explicitly supplied static closure object.
No source-level closure node or semantic function type is added to SSA.

`Calloc` retains the tag-247 header, code address, closure-info word and captures.
Indirect `Capply` retains its loaded callee, argument and environment. The existing
Invoke representation handles protected indirect calls, including void calls.
Function-group validation checks named closure targets and requires an explicit
candidate set for indirect calls; it does not prove arbitrary pointer targets.
Static declarations are printed separately in `dumps/ssa/static_closures.txt`.
Selected-function SSA that references them requires that data context.

The test runtime supplies code-address handles, closure heaps, and checked
indirect dispatch. Native OCaml supplies an independent result check. A closed
unary code body can omit the unused environment formal; its extra native call
argument is modeled explicitly. See the [experiment](../experiments/15_closures/README.md)
for coverage and the multi-argument/infix-group boundaries.

## Experiment 16 — currying and partial application

The extractor keeps the source-unit Cmm separate from helper phrases generated
by Cmm_helpers.generic_functions using the unit's recorded positive curry and
apply requests. Both are selectable in the CLI and pretty printer. The test
runtime initializes known module closure slots from structured root stores.
Static and dynamic layouts retain the optional direct entry. Group checks
resolve candidate names, while execution checks the actual entry and environment.
No general points-to analysis or module initialization is claimed.

## Experiments 17 and 18 — higher-order functions and polymorphism

The shared closure runner also exercises higher-order calls and polymorphic
uses. Ssa_program.check_closed accepts optional static closure declarations
and checks their entry points and arities against the selected function group.
The evaluator checks the actual target at runtime. The main identity test checks
word preservation across immediate and heap inputs. Inferred signatures and
Typedtree artifacts remain separate from machine SSA.

## Experiments 19–21

The Typedtree inspector traverses constrained module structures, arrays,
while and for expressions. It records source evidence separately from lowering.
The same compiler-libs Cmm extractor feeds all three experiments.

A protected bounds check uses the existing Invoke terminator. Its normal
edge carries no result. Its exceptional edge carries the exception value.
Outside a local handler the check remains an ordered effect.

Loop headers need names before their incoming values are available.
Cmm_to_ssa reserves those names and records mutable state on each incoming
edge. Ssa_builder installs the phis and propagates machine types over cyclic
joins. The existing validator checks the finished graph. The test Cmm
interpreter follows static exits while the SSA interpreter follows branches
and reads phi inputs simultaneously. The interpreter budgets are test guards.
