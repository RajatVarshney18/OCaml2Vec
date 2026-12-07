# Experiment 07 — Tuples

Implemented against the existing **OCaml 4.14.2, non-Flambda, amd64** setup.
The selected subset is dynamic, tag-0 tuples containing integer, boolean or
nested tuple values. No semantic enrichment, recursion or integer pattern
matching is introduced. See [source](example.ml), [generated walkthrough](WALKTHROUGH.md)
and [validation results](dumps/validation/results.txt).

## Reproduce

```sh
dune build
./experiments/07_tuples/generate_ir.sh
./experiments/07_tuples/boundaries/constant/generate_ir.sh
dune runtest
```

The generation script saves actual parse/typed trees, Lambda, Clambda, Cmm,
Linear, assembly and `.cmt`, plus readable Typedtree and per-function nested Cmm
and SSA. Structured extraction matches the entire stock Cmm dump. Each emitted
function is independently regenerated in another process and compared. The
source has its own Dune editor target.

## Examples and coverage

| Function | What it exercises |
|---|---|
| `pair` | Dynamic two-field allocation, preserved by `[@inline never]` |
| `first`, `second` | Field loads from a tuple parameter; byte offset for field 1 |
| `sum` | Tuple parameter pattern; compiler exposes two machine parameters |
| `triple` | Three-field header and a computed field |
| `nested` | Nested allocations and right-to-left evaluation |
| `mixed` | Integer/boolean pair, retaining boolean tagging |
| `swap` | Tuple destructuring and construction in reverse field order |
| `bound` | Tuple returned from a direct call, bound once, and read twice |
| `choose` | Separate tuple allocations in branches; pointer result merged by phi |
| `eliminated` | Compiler-eliminated construction/destructuring; arithmetic only |

Integer annotations on `mixed` and `choose` specialize comparisons and avoid
polymorphic comparison external calls. Source tuple destructuring is not the
same as general pattern-matching support. In particular, OCaml's tupled-function
optimization can expose one Cmm parameter per tuple field. The translator follows
the actual `fun_args`; it does not assume one Cmm argument per source argument.
Native tests call `sum` and `swap` with source pairs, while Cmm/SSA tests supply
their actual two machine parameters.

## Construction: preserve the header and field order

```ocaml
let[@inline never] pair x y = (x, y)
```

The structured Cmm body is:

```text
Cop (Calloc,
  [Cconst_natint (2048n, dbg); Cvar x; Cvar y],
  dbg)
```

The compiler's header is `(field_count << 10) + tag`. A pair has two fields and
tag 0, hence 2048; a triple has header 3072. The header is raw metadata, not a
tagged source integer. We preserve it unchanged and retain `Cconst_natint` as
`Ssa.Native_constant (nativeint, debug)`, avoiding truncation through OCaml `int`.
Native constants print as decimal operands in SSA, with their original kind
retained internally and shown in pretty Cmm.

Actual pair SSA:

```text
define @camlExample__pair_267(%x_269 {mach_type: val}, %y_270 {mach_type: val}) -> {mach_type: val} {
entry:
    %t0 {mach_type: val} = Calloc 2048, %x_269, %y_270
    ret %t0
}
```

`Calloc` returns a `Val` pointing to the first field. It includes initialization
of all fields; we do not split it into invented store operations. Arguments are
lowered right to left, but the header and field positions are unchanged. Nested
tuples retain every allocation present in Cmm. This does not support Cmm's
nonempty `Ctuple` expression: source heap tuples are represented by `Calloc`.

## Projection: byte addresses and loads

For `snd p`, the compiler accesses field 1, eight bytes after the first field on
this 64-bit target:

```text
define @camlExample__second_274(%p_276 {mach_type: val}) -> {mach_type: val} {
entry:
    %t0 {mach_type: addr} = Cadda %p_276, 8
    %t1 {mach_type: val} = Cload [chunk=Word_val, mutability=Mutable] %t0
    ret %t1
}
```

`Cadda` creates a derived heap address (`Addr`), not a tagged value. `Cload`
reads a `Word_val` and returns `Val`. We preserve the original `Mutable` load
attribute even though the source tuple is immutable. It is compiler metadata,
not an instruction to mutate the tuple or a reason to relabel the load.
`fst p` reads at the original pointer and requires no address addition.

## New and adjusted translation rules

- `Cconst_natint`: preserve the full native-width literal and debug information;
  return a machine `Int` operand without an instruction.
- `Calloc`: accept a literal tag-0 header matching at least two scalar fields;
  preserve operand order and emit one `Calloc` result with machine type `Val`.
  This deliberately restricts allocation support to the tested tuple layout.
- `Cadda`: emit the original operation with machine result `Addr`; the supported
  offset is a nonnegative, word-aligned literal. Base operands must be `Val` or
  `Addr`. Dynamic/negative/misaligned offsets remain unsupported.
- `Cload (Word_val, mutability)`: accept one `Val`/`Addr` address, preserve both
  attributes, and produce `Val`. Other memory chunks remain unsupported.
- The validator admits `Addr` temporaries only where operation rules permit them.
  Derived addresses cannot be ordinary arithmetic operands, allocation fields,
  call arguments or phi results in this subset. Lowering rejects returning a
  derived address. This is not a GC liveness or safepoint validator.
- Existing lexical binding, calls, branch and phi rules compose with tuple
  pointers. No new structural opcode is needed. Machine `Val` does not identify
  a tuple semantic type or its element types.

## Validation and source grounding

The test-only `Tuple_heap` models headers, initialized words, field addresses and
nested blocks with deterministic abstract addresses. Separate heaps are used for
Cmm and SSA execution. Their outputs are serialized structurally and compared
with the stock native program: actual native addresses are never compared.
Both interpreters share this small memory model, so native results and structural
opcode checks are essential independent checks; the model is not a replacement
for OCaml's runtime or GC.

**12,100 native/Cmm/SSA comparisons passed**: eleven functions × 100 boundary
pairs and 1,000 seeded random pairs. Tests also compare executed operation paths,
original opcode attributes/debug paths and allocation counts. Six rejection
checks cover malformed headers, static data symbols, misaligned offsets,
unsupported load chunks and derived addresses in arithmetic. All earlier tests
pass, for **69,780 total native comparisons**. All 60 earlier primary SSA
files, including the promoted conditional boundary, remain byte-identical.

Inspected pinned sources: `asmcomp/cmm.mli` for Cconst_natint, Calloc, Cadda and
Cload; `cmm_helpers.ml:47` for block_header; lines 622–628 for field_address and
get_field; `selectgen.ml:68–91` for machine result types; and its Ialloc emission
for allocation followed by field initialization. The existing right-to-left
argument traversal remains grounded in emit_parts_list/emit_tuple_not_flattened.

## Explicit limits

The [constant tuple boundary](boundaries/constant/example.ml), `let constant _ =
(1,2)`, compiles to a static data symbol, not dynamic Calloc. Its stock Cmm and
[diagnostic](boundaries/constant/dumps/validation/diagnostic.txt) are saved, and its
script verifies explicit rejection. Supporting it requires static-data operands
and data-phrase resolution; inventing an allocation would change sharing.

Float boxing/unboxing, arbitrary block tags, mutation, stores, arbitrary address
arithmetic, allocation failure, GC movement, memory safety of arbitrary inputs,
closures, runtime exceptions and general heap graphs remain outside this
milestone. Examples use well-formed tuple inputs. The interpreter models successful
allocations; it does not establish whole-runtime equivalence.

Stop after tuples. At the researcher's request, integer pattern matching and
recursion are the next intended milestone, rather than the original record step.
