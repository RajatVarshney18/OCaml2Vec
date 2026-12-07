# Experiment 09 — Records

This milestone returns to the deferred record feature after integer matching
and recursion. It uses the existing **OCaml 4.14.2, non-Flambda, amd64** compiler
and Dune 3.24.2. The authoritative specification is unchanged. The tested scope
is ordinary immutable records containing supported scalar values and nested
blocks, plus one explicit unboxed-record example.

## Simple main source

```ocaml
type point = { x : int; y : int }
let make x y = { x; y }
```

The main file has one type and one constructor. [Eleven separate cases](cases/README.md)
cover projection, patterns, functional update, nesting, single fields, layout
order, branches, parameterized records, calls, local sharing and unboxed layout.

## Reproduce and inspect

```sh
dune build
./experiments/09_records/generate_ir.sh
./experiments/09_records/generate_cases.sh
./experiments/09_records/generate_boundaries.sh
dune runtest
```

The common `tools/generate_records_ir.sh` saves real compiler environment,
parse/typed trees, Lambda, Clambda, Cmm, Linear, assembly and `.cmt`. Structured
Cmm matches the complete stock dump. All selected functions pass the closed-call
group check, and each SSA output is independently regenerated in another process.
Native harness `.cmi`, `.cmx` and `.o` files are compiled into `dumps/compiled/`.

- [Main readable Cmm](dumps/cmm/pretty/example_expression.txt)
- [Main SSA](dumps/ssa/example.ssa)
- [Main walkthrough](WALKTHROUGH.md)
- [All additional examples](cases/WALKTHROUGH.md)
- [Validation results](dumps/validation/results.txt)
- [Explicit boundaries](boundaries/README.md)

## Actual main output

```text
define @camlExample__make_270(%x_272 {mach_type: val}, %y_273 {mach_type: val}) -> {mach_type: val} {
entry:
    %t0 {mach_type: val} = Calloc 2048, %x_272, %y_273
    ret %t0
}
```

A regular two-field record has the same tested runtime block layout as a pair:
header 2048, then x and y, with a Val result pointing at field zero. Field labels
and the name `point` are absent from these Cmm operands. We must not invent
`record_make`, `get_x`, or source-type annotations. Retaining those source
relationships for embeddings belongs to the later semantic-provenance phase.

## Rules reused and adjusted

1. **Construction reuses Calloc.** Its operands remain the actual native-width
   header and ordered fields. The header is `(field_count << 10) + tag`.
   Original payload constants and debug information remain intact.
2. **Generalize the existing allocation restriction.** The previous tuple
   subset required at least two tag-0 fields. A boxed single-field record needs
   one field and header **1024**. `Cmm_subset.check_operands` now accepts a
   nonempty tag-0 value-field block with an exactly matching literal header.
   Empty blocks, mismatched sizes and nonzero tags remain rejected. This is a
   layout rule; it does not infer that every such block is a record.
3. **Field access reuses Cadda and Cload.** A second field is at byte offset 8
   on this target. Cadda produces Addr; Cload Word_val produces Val. The actual
   compiler's Mutable/Immutable load flag is preserved, not guessed from source
   record mutability. Existing address operand restrictions remain unchanged.
4. **Record patterns reuse loads and lexical bindings.** There is no separate
   SSA pattern instruction. The inspected record parameter remains one pointer;
   this differs from some tupled-function cases where Cmm exposes separate fields
   as parameters. Always follow the actual fun_args.
5. **Functional update follows actual allocation.** The two-field update below
   reads unchanged y, computes x+1, and creates a fresh block. It introduces no
   store to the old record. Larger updates can compile through copy/store paths
   and are not automatically covered by this small-record rule.
6. **Existing control flow and calls compose unchanged.** A branch can return a
   record pointer, and a call can create a record that is bound and read multiple
   times. The original opcode vocabulary and explicit `{mach_type: ...}` syntax
   are preserved; this milestone adds no new computational or structural opcode.

Actual small functional-update SSA:

```text
define @camlExample__compute_270(%p_272 {mach_type: val}) -> {mach_type: val} {
entry:
    %t0 {mach_type: addr} = Cadda %p_272, 8
    %t1 {mach_type: val} = Cload [chunk=Word_val, mutability=Mutable] %t0
    %t2 {mach_type: val} = Cload [chunk=Word_val, mutability=Mutable] %p_272
    %t3 {mach_type: int} = Caddi %t2, 2
    %t4 {mach_type: val} = Calloc 2048, %t3, %t1
    ret %t4
}
```

The rightmost allocation field is lowered first, but allocation field positions
remain x then y. Source field spelling order is not substituted for the compiler's
layout order. `Caddi ... 2` implements source x+1 on tagged integers.

## Boxed and unboxed are distinct

Without `[@@unboxed]`, the one-field case contains `Calloc 1024, ...` and returns
Val. With the explicit unboxed attribute, the compiler represents the record by
its payload and emits no allocation. That example's addition returns machine Int.
We preserve the actual representation; we do not add a block merely because the
source syntax contains braces, or force Val because the source type is a record.
The local-binding case, in contrast, retains its allocation in the actual Cmm
and our SSA retains it too.

## Validation and source grounding

The test-only heap from the tuple milestone is now shared through a small test
library; production lowering does not depend on it. Separate Cmm and SSA heaps
model headers, initialized fields and reads. Native harnesses serialize the
corresponding source values; tests compare structural contents rather than real
addresses. For unboxed layout, serialization is the scalar payload.

**13,200 native/Cmm/SSA comparisons passed**: twelve supported examples × 100
boundary pairs and 1,000 seeded random pairs. Tests check every operation's
constructor, attributes, literal/debug/path preservation, execution traces and
an independently specified allocation count per case. Input-record cases check
that original fields stay unchanged; functional-update tests additionally require
a fresh result address. Header rejection tests cover zero fields, wrong size and
nonzero tag. Three real unsupported sources have separate rejection tests.

All existing tests pass, for **89,454 total native comparisons**. All 96 earlier
saved SSA files (including entry aliases) remain byte-identical when newly lowered. The shared heap
model is not an independent implementation of the OCaml runtime; native results,
stock Cmm comparisons and structural checks supply complementary evidence.
No GC, memory-safety or whole-runtime proof is claimed.

Inspected pinned sources: `lambda/translcore.ml` record construction/update and
field translation, `asmcomp/cmmgen.ml` Pmakeblock/Pfield translation, and
`asmcomp/cmm_helpers.ml` block_header and field_address/get_field. In particular,
translcore distinguishes Record_regular, Record_unboxed and Record_float, and
has a different path for sufficiently large functional updates. The readable
Typedtree inspector now prints declarations, record construction, kept/overridden
fields, field access and record patterns, solely for human inspection.

## Limits and stopping point

Static record symbols, floating-point record representation, mutation/stores,
large copy-and-mutate update paths, arbitrary block tags, GC behavior and runtime
exception handling remain unsupported. Parameterized-record syntax in one case
does not implement semantic polymorphic-type enrichment. Existing Cmm forms can
be structurally accepted beyond these examples, but support claims are restricted
to the validated layouts and computations.

No source semantic annotations or embeddings were added. Stop after this record
milestone for review; algebraic data types are the next deferred roadmap feature.
