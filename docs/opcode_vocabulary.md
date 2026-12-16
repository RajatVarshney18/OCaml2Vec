# Opcode vocabulary — through Experiment 13

| Token | Category | Original constructor | Operands | Attributes | Machine constraint | Lowering / semantics | First experiment |
|---|---|---|---|---|---|---|---|
| `Caddi` | Computational | `Cmm.Caddi` | Two ordered scalar words | None in 4.14.2 | `Val`/`Int` inputs in this subset; `Int` result | Flatten `Cop` recursively, retain operand positions, emit one definition; addition modulo target word width (64 here) | 01 |
| `Cmuli` | Computational | `Cmm.Cmuli` | Two ordered scalar words | None in 4.14.2 | `Val`/`Int` inputs; `Int` result | Same recursive lowering; low 64 bits of the product (multiplication modulo 2^64) | 02 |
| `Casr` | Computational | `Cmm.Casr` | Word, then shift count | None in 4.14.2 | `Val`/`Int` word; literal count `0..63` in our subset; `Int` result | Same recursive lowering; arithmetic right shift with sign extension. Count is an operand, not an opcode attribute | 02 |
| `Ccmpi` | Computational | `Cmm.Ccmpi of integer_comparison` | Two ordered scalar words | Original predicate: `Ceq`, `Cne`, `Clt`, `Cgt`, `Cle`, `Cge` | `Val`/`Int` inputs; `Int` result | Signed comparison, raw 0 (false) or 1 (true); same right-to-left lowering | 04 |
| `br` | Structural | Custom `Ssa.Br` | One block target | None | Target must exist | Unconditional CFG edge | 04 |
| `condbr` | Structural | Custom `Ssa.Condbr`, from `Cifthenelse` | Condition and two block targets | Cmm debug/path retained | Scalar `Int` condition | Zero selects else; nonzero selects then; exactly one arm executes | 04 |
| `phi` | Structural | Custom `Ssa.phi`, from expression result merge | One predecessor/value pair per incoming edge | Cmm debug/path retained | Incoming scalar `Int`/`Val`; result is compiler machine-type join | Select the value from the actual incoming edge; no computation or cast | 04 |
| `Csubi` | Computational | `Cmm.Csubi` | Two ordered scalar words | None | Int/Val operands, Int result | Subtraction modulo 2^64; used by boolean negation | 06 |
| `Clsl` | Computational | `Cmm.Clsl` | Word and literal count 0..63 | None | Int/Val word, Int result | Left shift, low 64 bits; used to tag comparison results | 06 |
| `Calloc` | Computational | `Cmm.Calloc` | Header followed by fields | Header retained as an operand | Literal size-matching header, tag 0..245, zero color bits, at least one Int/Val field; Val result | Allocate and initialize an ordinary block (tuples, records, variant payloads) | 07 |
| `Cadda` | Computational | `Cmm.Cadda` | Base address, byte offset | None | Val/Addr base, literal nonnegative multiple of 8 or -8; Addr result | Compute a derived field/header address | 07 |
| `Cload` | Computational | `Cmm.Cload` | One address | Original Word_val, Word_int or Byte_unsigned chunk and Mutable/Immutable flag | Val/Addr input; Word_val → Val, Word_int/Byte_unsigned → Int | Read a payload word or zero-extended header byte | 07 |
| `Ccmpa` | Computational | `Cmm.Ccmpa of integer_comparison` | Two scalar words | Original comparison predicate | Int/Val inputs, Int result | Unsigned comparison, raw 0/1; preserves compiler integer-match range tests | 08 |
| `switch` | Structural | Custom Ssa.Switch from Cmm.Cswitch | Int selector and index-to-target table | Original debug/path retained | Nonempty valid target table | Jump to table[selector]; original surrounding guard handles out-of-range inputs | 08 |
| `Cand` | Computational | `Cmm.Cand` | Two scalar words | None | Int/Val inputs, Int result | Bitwise AND; preserves immediate/block discrimination | 10 |
| `Cstore` | Computational effect | `Cmm.Cstore` | Address, value | Word_val/Word_int chunk; Assignment mode | Val/Addr address, scalar Int/Val value; void result | Ordered memory write; no SSA result | 12 |
| `ret` | Structural | Custom `Ssa.Ret` | One defined value or literal | None | Same machine type as function result | Return the lowered body's value | 01 |

`val` and `int` are machine-type tokens, explicitly printed as `{mach_type: val}`
and `{mach_type: int}` on SSA parameters, results and phis. `mach_type` is a
metadata key, not a computational opcode or a semantic-type annotation.
`entry` and `bN` are block labels. `Cifthenelse`, `Csequence`, `Ctuple`, `Clet`, `Cvar`, `Cconst_int`, `Cop` and `Cfunction` describe
input syntax, not computational vocabulary. Literals such as `-2`, `-1`, `1`, symbol names,
parameter stamps, source locations and temporary numbers are preserved as
information; no embedding vocabulary or normalization pass exists yet.

The operation field stores the compiler ADT, preserving comparison attributes.
Supported operations are recorded in this table and the additions below. Constructor
names in diagnostic utilities alone do not expand the supported vocabulary.

Experiment 03 adds support for the expression constructor `Cmm.Clet`, with no
new computational or structural opcode. The binding associates an original
compiler identity with an existing SSA operand in a lexical environment;
subsequent `Cvar` uses reuse that operand. It does not emit `let`, `mov`, `assign`
or `phi`. The registered opcode vocabulary therefore remains unchanged.

The expanded Experiment 03 suite also supports `Csequence` and discarded
`Ctuple []` as structural input forms. Sequencing preserves the original
first-then-second computation order. The empty tuple denotes a void machine
value and emits no instruction. Neither form adds an SSA opcode; full tuples,
memory operations and effects remain deferred. Experiment 04 adds only the
structured conditional control operations listed above.

`Ccmpi` remains one base opcode. Its predicates are attributes, not six newly
invented opcode tokens. `Cifthenelse` is an input expression constructor;
`condbr`/`br`/`phi` express its control flow and result merging. Comparisons yield
raw machine truth values; no semantic `bool` annotation is inferred. Semantic
enrichment and vocabulary/embedding generation are still deferred.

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

Experiment 06 introduces the two computational operations above. Short-circuit
booleans use supported `Ccatch`/`Cexit` input forms and existing `br`, `condbr`
and `phi` structural vocabulary. `not`, `&&`, `||`, `Ccatch` and `Cexit` are not
new computational SSA opcodes. Source boolean tags and machine comparison
truth values are preserved without semantic annotations.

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

Experiment 08 adds no recursive-call opcode. Capply already represents direct
self and mutual calls. Pattern constants, aliases, guards and wildcard branches
follow their actual compiler decision trees; no source-named match/rec opcode
is invented. Repeated switch table destinations retain sharing.

Experiment 09 adds no computational or structural opcode. It extends the tested
Calloc layout to a single field (header 1024), and validates existing allocation,
load and address operations on regular records. Record labels/type names remain
in source/Typedtree inspection; no record-specific seed tokens are invented.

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

## Experiment 15 — closure coverage without new opcode names

- **Calloc** also accepts a checked unary closure layout (runtime tag 247).
  Its header, code symbol, closure-info word and capture fields remain operands.
  Do not create `closure_alloc` or per-header vocabulary tokens.
- **Cload/Cadda** read the code and environment fields with the original chunk,
  mutability and offset. There is no new `capture` or `code_load` opcode.
- **Capply** may use a temporary/parameter as its callee. The unary indirect
  convention here passes one argument plus the closure environment. Scalar/void
  result metadata and protected normal/exceptional edges remain unchanged.
- **Symbol operands** can name validated closure code entries; Data_symbol can
  name recognized static unary closure data. These are operand categories,
  not computational instructions or inferred semantic types.

The code-pointer load observed in the fixtures has machine Val. Source function
types must not be inferred from this. General currying/infix layouts remain
boundaries. See [Experiment 15](../experiments/15_closures/README.md).

## Experiment 16 — currying and partial application

Calloc supports a second code symbol in field 2 of a curried closure.
Indirect Capply accepts multiple arguments before the environment. caml_applyN
and caml_curryN name compiler-generated functions. Their bodies use the existing
computational vocabulary, including Cload, Cadda, Casr, Ccmpi, Calloc and Capply.
Closure-info words remain literal operands and source types remain deferred.

## Experiments 17 and 18 — higher-order functions and polymorphism

No new computational tokens. Callback calls use Capply and compiler-generated
helpers, and a polymorphic identity needs only structural ret. Word_val and
Val do not distinguish source integers, closures and pair pointers. The
generic comparison boundary does not register Cextcall as supported.

## Experiments 19–21

| Cmm operation | Operands | Machine result | Observed use |
|---|---|---|---|
| Clsr | word, literal shift 0–63 | int | logical right shift of array header |
| Cor | word, word | int | bitwise OR restores the length tag |
| Ccheckbound | bound, index | void | raises on unsigned index ≥ bound |

Cadda now also handles a computed byte offset and the −4 adjustment.
Abstract signatures and recursive Ccatch introduce no computational opcode.
Loop headers reuse phi, br and condbr. A protected Ccheckbound keeps its
constructor name when rendered with normal and exceptional successors.
