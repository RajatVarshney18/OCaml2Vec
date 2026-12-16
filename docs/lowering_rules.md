# Lowering rules — Experiments 01–04

| Input | Action |
|---|---|
| Selected `Cfunction` | Preserve symbol and parameter identities/types; create an entry block; lower body; terminate with `ret`. |
| `Cconst_int (n, dbg)` | Return a literal operand with exactly `n` and `dbg`; emit no instruction. It is already a machine value, so do not tag it. |
| `Cvar v` | Look up the exact original `Backend_var.t`; fail for an unbound identity. |
| `Clet (v, definition, body)` | Lower `definition` once in the current environment. Bind the original identity to its result operand and machine type in a new map, then lower `body` there. Return the body's result; emit no binding instruction. |
| `Csequence (first, second)` | Lower first in discarded context, then second in the surrounding requested context. No environment from first escapes into second. Emit no sequencing opcode. |
| `Ctuple []` in discarded context | Accept the zero-component machine value and emit nothing. Reject it in value/return position. Nonempty `Ctuple` remains unsupported. |
| `Cop (op, args, dbg)` for supported `op` | Recursively lower the argument list right-to-left while retaining positions; check the shared operation rules; emit one fresh definition with the unchanged opcode, machine type `int`, debug information and tree path. |
| `Cifthenelse (condition, then_dbg, ifso, else_dbg, ifnot, dbg)` in value context | Lower condition, emit `condbr`, lower arms in separate blocks, emit `br` to merge; return a fresh `phi` with each arm's actual final block and result. |
| `Cifthenelse` in discarded context | Same conditional control flow; recursively discard arms; join control without a phi. |
| Any other operation/expression | Fail with function symbol, child path and constructor name. Mutable bindings (`Clet_mut`), assignment (`Cassign`), static handlers/exits, loops, switches and calls remain unsupported. |

`ret`, `br`, `condbr` and `phi` are structural vocabulary introduced by SSA. `Csequence`, `Ctuple`, `Clet`, `Cop`, `Cvar`, `Cconst_int`,
`Cifthenelse` and `Cfunction` are not computational opcodes. Computational opcodes are
`Caddi` (Experiment 01), `Cmuli` and `Casr` (Experiment 02), and `Ccmpi` (Experiment 04). They retain the
original constructor names. All have arity two and result type `Int`.
`Casr` currently requires a constant count from 0 through 63; dynamic,
negative and oversized counts fail explicitly.

Right-to-left traversal is explicit OCaml sequencing rather than an assumption
about function-argument evaluation. It follows `Selectgen.emit_parts_list` and
`emit_tuple_not_flattened` in 4.14.2. Instruction selection may defer/reorder
pure expressions; these experiments implement only pure scalar arithmetic and conditional control flow. Supporting
effects later requires revisiting those rules and testing them explicitly.
`Clet` always lowers its defining expression before its body. Right-to-left
ordering applies between `Cop` operands; it does not reverse a binding's
definition/body order.
The same is true of `Csequence`: first is lowered before second. A discarded
context can contain a nested let or sequence; only an empty `Ctuple` produces
no machine component. Discarding an unsupported computation still fails.

For Experiment 01, the right outer operand is constant `-1` and emits no
instruction. The inner `Caddi` is emitted as `%t0`; the outer as `%t1`. The
translator does no constant folding, reassociation, untagging or arithmetic
normalization.

For Experiment 02, the compiler emits:

```text
Caddi (Cmuli (Caddi (Caddi x y) -2)
             (Casr (Caddi (Caddi y z) -1) 1)) 1
```

This is abbreviated tree notation; the actual input is structured `Cop` nodes.
The right subtree emits two `Caddi` instructions and a `Casr` before the left
subtree emits two `Caddi` instructions. `Cmuli` follows both, and the final
`Caddi` restores the tag. The `-2` was produced by the compiler's Cmm helpers;
our translator neither invents nor splits it.

For Experiment 03, the compiler retains `Clet sum/271`. The defining addition
emits `%t0` and `%t1`; the body resolves both `Cvar sum/271` occurrences to the
same `%t1`. Its arithmetic shift, decrement, multiplication and increment emit
four further instructions. The new input constructor adds no opcode vocabulary.
Binding types come from the defining expression: an alias of a `Val` parameter
remains `Val`, while this example's `Caddi` result is machine `Int`.

Nested and shadowed local bindings use persistent environments keyed by compiler
identity. A self-reference in a fresh binding's definition is unbound; an inner
binding's name may match an outer binding without sharing its identity. A
binding created inside a definition or sibling operand is not in scope in the
enclosing body. Duplicate active binding identities fail explicitly.

The broader 14-case suite demonstrates compiler-eliminated constants/aliases,
retained dependent/shadowed/nested bindings, simultaneous `let ... and ...`,
unused names, wildcard bindings, annotations and alias patterns. Lowering
follows the resulting Cmm, not the source keyword count. Simultaneous source
bindings have an unspecified RHS evaluation order and enclosing-scope RHS
lookup; compiler variable identities and the actual Cmm structure determine
our translation. No general effectful ordering claim is made.

## Experiment 04: structured control flow

`Ccmpi` preserves its predicate (`Ceq`, `Cne`, `Clt`, `Cgt`, `Cle`, `Cge`)
as an operation attribute. It compares signed machine words, yielding raw 0/1
of machine type `Int`. The current `condbr` rule requires a scalar `Int`
condition: zero selects else, any nonzero word selects then. It does not test
for the tagged source boolean values 1/3.

For each `Cifthenelse`, the condition is lowered before allocating its arm and
merge blocks; the condition itself may create a CFG. Each arm starts with the
same persistent lexical environment. Lowering an arm can end in an inner merge,
so phi incoming labels are captured **after** recursively lowering each arm.
Both arm exits emit `br merge`. In value context the merge gets one phi; in
discarded context it gets none. Constants and parameters can be phi inputs
without copies. There is no phi simplification or branch optimization pass.

Phi machine types follow the pinned compiler's `Cmm.lub_component`:
Int/Int → Int, Val/Val → Val, Int/Val → Val. This is a machine-type join and
emits no conversion. Unsupported components and value-producing void fail.
The source-level type of a phi is not inferred or annotated.

Cifthenelse child paths are 0 = condition, 1 = then, 2 = else. The conditional
terminator preserves the final debug field; the then/else entry blocks preserve
their respective debug fields; the merge block and phi preserve the final field.
Blocks are printed in deterministic allocation order, not execution order.
An incoming block or definition may print later while still dominating its use
on the appropriate path. Straight-line outputs use the same explicit machine metadata as CFG outputs.

Conditional expressions inside `Cop` operands use the existing right-to-left
traversal. This serializes their CFGs before the containing operation, preserving
operand positions. General effectful instruction-selection scheduling remains
outside the supported subset. The compiler may also encode source conditionals
using `Ccatch`/`Cexit`; those forms are explicitly rejected, with a real boundary
fixture saved under Experiment 04.

## Explicit machine-type notation

SSA prints each definition's existing Cmm machine type as `{mach_type: int}`
or `{mach_type: val}`, including parameters, phi results and function result
annotations. This is a presentation rule; it changes neither type derivation
nor operations. A `Ccmpi` result therefore has `{mach_type: int}` even though
the source comparison is boolean. No `semantic_type` field is generated yet.

## Validation

Parameters must have distinct compiler identities. Temporaries must have one
definition; each ordinary use must be dominated by its definition, and local uses must follow it. Every supported operation has two scalar
integer-register operands (`Val` or `Int`) and an `Int` result. The returned
operand must exist and match the derived result type. Each block has exactly one `ret`, `br` or `condbr` terminator in its ADT.
Targets must exist, all blocks must be reachable, and entry has no predecessor.
Phi incoming labels must cover the predecessor set exactly once; values must
be available at those predecessor exits and their joined type must equal the
phi type. Conditions must have machine type `Int`. Dominance is checked by a
fixed-point computation, without a general SSA-reconstruction algorithm.
There is no nullable terminator or instruction position after it. Invalid/unsupported SSA fails before rendering.

The tests independently evaluate the input Cmm and output SSA with `Int64.add`,
`Int64.mul` and signed `Int64.shift_right`. Arithmetic wraps modulo 2^64;
`Casr` sign-extends and does not perform logical right shift. They compare both
against a harness linked with the stock native compilation of `example.ml`.
Using OCaml `int` for the machine-word interpreter would incorrectly lose the
64th bit, so only source inputs and native results use OCaml `int`.

The algebra explains all tagged inputs: for `T(n) = 2n + 1`,
`T(x) + T(y) - 1 = 2(x+y) + 1 (mod 2^64)`. OCaml source addition wraps modulo
2^63; tagging maps that wraparound to the same 64-bit word. The concrete test
suite supplements this argument with boundary cases and seeded samples; it is
not an exhaustive enumeration or a whole-module proof.

For Experiment 03, let `s` be the source-width wrapped sum `x+y`. The definition
produces `T(s)` once. The body computes `(T(s)-1) * Casr(T(s),1) + 1`, hence
`2s*s+1 (mod 2^64)`: exactly the tagged, source-width wrapped square. Reusing the
result preserves the explicit sharing in Cmm. Direct lexical tests also check
constant/parameter aliases and preservation of an unused defining computation.

For Experiment 02, let `a` and `b` be the source-width wrapped sums `x+y` and
`y+z`. The left factor is `T(a)-1 = 2a (mod 2^64)`, constructed directly as
`T(x)+T(y)-2`. The right factor is `Casr(T(b),1) = b`, interpreted as a signed
word. The final machine result is `2ab+1 (mod 2^64)`, which equals the tag of
the native 63-bit wrapped product. Tests cover overflow in both sums and the
product, as well as negatives and zeros.

An arithmetic-vs-logical shift mistake could be masked in this expression:
the alternative results differ by 2^63 for a negative input shifted by one,
and multiplying by the even left factor removes that difference modulo 2^64.
Therefore the suite checks signed shifts independently, including literal
counts 0, 1 and 63, as well as the original `Casr` constructor and operand order.

For Experiment 04, tests record executed `Cop` paths and conditional decisions
in both interpreters. Matching these traces checks evaluation order and absence
of speculation into untaken branches, beyond result equality. Every retained
conditional edge is exercised. All six signed comparison predicates and mixed
Val/Int joins are covered by actual source examples. See the
[experiment report](../experiments/04_conditionals/README.md) for counts,
worked examples and the explicit `Ccatch` boundary.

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

## Experiment 15 — unary closure rules

This milestone supersedes earlier statements that all indirect calls and
reserved-tag allocations are unsupported. Only the following new shapes are
accepted; ordinary block and direct-call rules remain intact.

| Input | Rule |
|---|---|
| `Calloc [header; code; info; captures...]` with tag 247 | Require a matching field count, zero dynamic color bits, a known code symbol, and unary `info = 72057594037927941n` (arity 1/startenv 2). Preserve every operand and its Cmm order. |
| Code `Cconst_symbol` from a structured Cfunction | Preserve as Symbol for a closure code field or direct callee. Do not authorize arbitrary scalar symbol computations. |
| Recognized static unary closure Cdata | Supply its label as a Data_symbol, retain original header/code/info in a separate static-data artifact. No module-startup translation. |
| `Capply` with a value target | Accept a scalar result or void, one argument and one environment operand; evaluate operands with the existing Cmm staging rules and preserve their positions. Literal/non-value indirect targets reject. |
| Protected indirect Capply | Use existing normal/exceptional outcome blocks, with the original Capply payload. |
| Captured variable reads | Existing Cadda/Cload; the explicit environment parameter remains an ordinary Cmm machine value. |

The machine type of the observed loaded code pointer is Val because the original
load is Word_val. Native symbol operands are Int. Neither is a semantic function
type. No new computational opcodes were added. Single recursive captures reuse
direct recursion with an explicit environment. General multi-argument/currying
helpers and mutually recursive infix groups remain outside this milestone.
See [examples and validation](../experiments/15_closures/README.md).

## Experiment 16 — currying and partial application

For a positive multi-argument closure, validate tag 247, size, curry code,
arity and startenv 3, then preserve the direct code field and captures. A
generated intermediate shortcut must match its remaining arity. Unary wrappers
keep startenv 2. Indirect Capply accepts one or more arguments plus the final
environment. Lower the compiler's helper bodies through existing operations,
branch joins and exception edges. Preserve specialized wrappers even when they
retain an unused original closure field.

## Experiments 17 and 18 — higher-order functions and polymorphism

Pass callback values through ordinary operands, captures and heap fields.
Lower each code-field load and Capply exactly as emitted, including repeated
loads, explicit environment operands and exception edges. For a generic
identity Cvar, return the existing parameter. Preserve each caller's actual
Capply and machine type. No type instantiation rule is needed for these Cmm
bodies. A generic comparison that emits Cextcall still fails explicitly.

## Experiments 19–21

* **Abstract types.** Lower each selected function body as emitted.
  A signature constraint adds no computational operation. Keep each Capply
  and use the actual implementation's allocation and access operations.
* **Integer arrays.** Preserve Clsr and Cor as binary word operations.
  Cadda accepts computed integer offsets and literal multiples of four
  bytes on this target. This accommodates the tagged index correction.
  The result is a derived address. Ccheckbound takes bound then index and
  has a void result. Preserve the compiler's operands even for folded constant
  checks. Continue only when the unsigned index is below the bound. Use the
  nearest protected exception edge when one exists.
* **Loops.** In effect position recognize
  `Ccatch (Recursive, [(k, [], body, dbg)], Cexit (k, []))`.
  Snapshot incoming state, branch to a fresh header, reserve one phi per
  scoped mutable binding and lower body with k bound to the header.
  Each matching Cexit records a back edge. Other exits retain their outer
  targets. Complete each phi with the entry value and one value per back
  edge. Ordinary fallthrough remains possible only when the body falls
  through. Propagate Val inputs through dependent Int/Val phis until stable
  and update the return machine type. This finite join preserves fixed
  opcode result types and keeps semantic information separate.
