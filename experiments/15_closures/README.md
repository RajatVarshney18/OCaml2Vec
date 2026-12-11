# Experiment 15 — closures and unary indirect calls

The next approved feature after exceptions is **closures**: function values
carrying an environment of captured variables. This milestone covers unary
closures, both dynamically allocated and static, with the existing OCaml 4.14.2
non-Flambda amd64 compiler (64-bit words, 63-bit source integers).

## Simple main example

```ocaml
let[@inline never] make_adder x =
  let offset = x + 1 in
  fun y -> offset + y
let[@inline never] apply f y = f y
let compute x y = apply (make_adder x) y
```

`make_adder 3` creates a function remembering `offset = 4`. Applying that function
to 10 returns 14. Computing `offset` before the returned function keeps this a
clear closure-construction example rather than a syntactically curried addition.
`[@inline never]` keeps the maker and application boundary visible for inspection;
it is not necessary for OCaml's closure semantics or for our translator. Compiler
optimizations may otherwise inline or directly specialize the application.

Start with the [source](example.ml), [actual Cmm/SSA walkthrough](WALKTHROUGH.md),
and [SSA files](dumps/ssa). The main `compute` SSA calls the maker and application
helper; the closure allocation and indirect call are in those separate functions.

## Representation in memory

The actual maker contains this SSA:

```text
%t0 {mach_type: int} = Caddi %x_269, 2
%t1 {mach_type: val} = Calloc 3319, @camlExample__fun_284, 72057594037927941, %t0
```

Adding source integer 1 adds 2 to the tagged representation. The closure pointer
returned by `Calloc` points to field 0, just after its header:

| Byte offset from closure pointer | Stored word | Purpose |
|---|---|---|
| -8 | 3319 | Header: three fields, tag 247 (`Closure_tag`), zero color bits |
| 0 | address of `camlExample__fun_284` | Entry code pointer |
| 8 | 72057594037927941 | Closure info: unary arity, captured environment begins at field 2 |
| 16 | tagged `offset` | Captured value |

The closure-info word is `(1 << 56) + (2 << 1) + 1` on this target. The header is
`(3 << 10) + 247`. These are preserved original `Cconst_natint` operands, not new
SSA instructions or inferred semantic types. Two captures use another field and
a correspondingly larger header; they retain the order chosen by Cmm.

The lifted function receives the ordinary argument and an environment parameter.
Its existing `Cadda`/`Cload` operations read the capture at byte offset 16. It then
performs the original tagged arithmetic. No special `capture` or `closure` opcode
is invented, and the environment argument is not removed.

## Calling the function value

The actual application helper lowers to:

```text
%t0 {mach_type: val} = Cload [chunk=Word_val, mutability=Mutable] %f_274
%t1 {mach_type: val} = Capply %t0, %y_275, %f_274
ret %t1
```

The load reads field 0: the code address. `Capply` then passes `y` and the closure
pointer `f` to that address. The final argument lets the callee find its captures.
The opcode remains **Capply**, whether its first operand is `@known_function` or
an SSA value such as `%t0`. The loaded address has machine type Val because this
actual Cmm uses `Cload Word_val`; we do not replace it with an invented semantic
code-pointer type. Some known applications remain direct calls with an explicit
environment, as case 10 shows.

If the function captures nothing, the compiler may emit a **static closure** in
`Cdata`. Case 09 exercises that path. The restricted extractor recognizes an
exact unary two-field layout and retains its header, code symbol and info word in
[dumps/ssa/static_closures.txt](dumps/ssa/static_closures.txt). Static headers
include the compiler's black color bits: a two-field closure here has header
3063. These data declarations are supplied alongside selected-function SSA;
functions referencing them are not standalone without that data context.
Unreferenced recognized static unary declarations may also appear in the file.

## Rules added or generalized

| Rule | Change |
|---|---|
| `Calloc` | In addition to ordinary blocks, accept a checked tag-247 unary closure: code symbol, exact unary/startenv info word, then captures. Require matching field count and zero dynamic color bits. |
| `Cconst_symbol` | A symbol known from structured `Cfunction` phrases may be used as a closure code field. Recognized static unary closure symbols become supplied `Data_symbol` operands. Arbitrary static data remains unsupported. |
| `Capply` | Permit a value callee with one ordinary argument plus one environment argument, retaining operand staging and the result machine type. Direct calls keep their existing rules. |
| Protected indirect `Capply` | Reuse Experiment 14's normal/exceptional successors without changing the opcode or losing the environment argument. |
| Effect-only indirect call | Reuse result-free instructions/terminators when Cmm supplies `typ_void`. |
| Program checks | Resolve allocation code symbols, require explicit indirect candidate sets, and check unary candidate parameter counts. This is not a points-to proof. |
| Static closure data | Decode only the supported structured Cdata layout; print its original words separately. No text-dump parsing or whole-module initialization is introduced. |

`Clet`, captured-field reads, ordinary allocation, branches/phis, direct recursion,
heap-reference mutation and exception handling reuse existing translation rules.
A single locally recursive captured function works by passing the same environment
to its direct recursive call. The Typedtree inspector now prints local recursive
bindings as well; this remains inspection only.

Implementation is split between `lib/cmm_closure.ml` (layout/static-data context),
`cmm_subset.ml` (operation constraints), `cmm_to_ssa.ml` (symbol/callee lowering),
`ssa_validate.ml`/`ssa_program.ml` (validation), and the existing evaluators.
No new computational opcode names were introduced.

## Cases

The main example plus [15 separate cases](cases/README.md) cover multiple captures,
independent instances, aliases, runtime closure selection, immutable snapshots,
shared mutable references, tuple captures, nested closure creation, no-capture
static closures, direct environment calls, exceptions, protected indirect calls,
effect-only calls, local recursive captures and branch-selected captured values.
Each folder has its own source, native harness, generated dumps and walkthrough.

## Validation and reproduction

```sh
dune build
dune runtest
sh experiments/15_closures/generate_ir.sh
sh experiments/15_closures/generate_cases.sh
sh experiments/15_closures/generate_boundaries.sh
```

All **17,600 new native/Cmm/SSA comparisons** pass: 100 pairs of boundary values
and 1,000 deterministic random pairs per source. Aggregate comparisons through
Experiment 15: **185,154**. Validation also checks:

- stock `-dcmm` equality with structured extraction and repeated CLI SSA output;
- original operations, attributes, symbols, literals, debug locations and paths;
- executed operation/branch/call traces, complete test heaps and expected counts
  of dynamic closure allocations (including zero for the static case);
- actual code/environment agreement and unary info at each interpreted indirect
  call, including exceptions crossing that call;
- SSA dominance and phi inputs, nine malformed-layout/call/group rejections,
  three static-data shape checks, and two real unsupported source fixtures.

The test runtime maps symbols to deterministic code/data handles. Cmm and SSA
run against separate heaps; native OCaml runs actual closures. Noncapturing code
may omit its unused environment formal even though the indirect caller supplies
that extra native argument register. The test dispatcher models this convention
explicitly rather than fabricating a captured parameter. It requires a recognized
closure and matching code field before dispatch. GC and host addresses are not
simulated.

Full `dune build`/`dune runtest` pass. All **288 earlier saved SSA files** through
Experiment 14 remain byte-identical. Existing exception and reference behavior
remains covered by the full regression suite.

## Boundaries and next steps

- Unary indirect calls are supported. General multi-argument application,
  currying/partial-application runtime helpers and generic `caml_applyN` dispatch
  require a later milestone. A compiler-generated unary wrapper can still fit the
  structural subset; that is not a claim of general currying support.
- A single recursive closure is covered. Mutually recursive closure groups use
  infix headers/shared layouts that this milestone rejects.
- Static data support is restricted to exact unary closure declarations.
  Arbitrary static objects, static multi-argument closures, external closure
  linkage and module initialization are not implemented.
- Captures use the existing scalar/ordinary-heap subset. Floating-point operations,
  pointer write barriers and loop-carried mutable-state phis remain unsupported.
- The selected-function model assumes initialized runtime data and successful
  allocations. Existing GC/resource-failure/backtrace limits still apply.
- Indirect candidate sets are explicit assumptions. The validator does not prove
  arbitrary indirect targets or infer source function signatures from Val.
- Semantic enrichment and embedding generation remain deferred.

See the [boundary fixtures](boundaries/README.md) and their saved diagnostics.
Stop after this milestone for researcher review.
