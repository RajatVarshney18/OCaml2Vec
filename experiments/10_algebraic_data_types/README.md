# Experiment 10 — Ordinary algebraic data types (variants)

This milestone follows records in our revised order. It implements ordinary
variant construction and exhaustive matching using the existing OCaml 4.14.2,
non-Flambda, amd64 Linux compiler (64-bit words, little endian). The project
specification is unchanged. No semantic enrichment or embeddings are added.

The main [example.ml](example.ml) is deliberately small:

```ocaml
type item = Empty | Number of int
let make x y = Number (x + y)
```

[Actual main Cmm and SSA](WALKTHROUGH.md), [all nine additional cases](cases/README.md),
[combined case walkthrough](cases/WALKTHROUGH.md), and [unsupported examples](boundaries/README.md).
Each supported case has its own source, native harness, full compiler artifacts,
readable nested Cmm, SSA, Typedtree inspection and validation log.

## Representation, explained simply

A constructor without payload is an immediate tagged integer; a constructor
with payload is normally a pointer to a heap block. These two constructor groups
are numbered separately. For example:

```ocaml
type t = Empty | Stop | A of int | B of int * int | C of int
```

| Source value | Runtime representation |
|---|---|
| Empty | immediate 1: tagged constant-constructor index 0 |
| Stop | immediate 3: tagged constant-constructor index 1 |
| A n | one-field block with tag 0, header 1024 |
| B (x,y) | two-field block with tag 1, header 2049 |
| C n | one-field block with tag 2, header 1026 |

A block pointer points at its first payload field, not its header. For B(10,20):

```text
p - 8: header 2049 = (2 << 10) + 1
p + 0: first payload, 21 = tagged 10    <-- p
p + 8: second payload, 41 = tagged 20
```

The header contains size, tag and GC-related bits. The literal allocation
headers in this subset have zero color bits. These are not universal headers
for all OCaml runtime objects. Names such as B and the semantic type t are not
present in these Cmm operands.

## Main actual lowering

The compiler first computes the tagged sum, then allocates Number's one-field
block. Number is the first payload constructor, so its block tag is zero:

```text
%t0 {mach_type: int} = Caddi %x_272, %y_273
%t1 {mach_type: int} = Caddi %t0, -1
%t2 {mach_type: val} = Calloc 1024, %t1
ret %t2
```

The minus one corrects tagged addition. No new `make_Number` opcode is invented.
For B(x,y), the corresponding allocation operands are `Calloc 2049, x, y`.
A source constructor with two arguments stores them directly in its block; it
does not require a separate tuple block. Explicitly nested constructors in case
06 do allocate separate blocks.

## Matching and payload access

The real mixed-match reader in case 03 first computes `Cand p, 1`. Odd means
immediate; an aligned block pointer has low bit zero. Only the block arm reads
the header. Reading a header unconditionally would be invalid for Empty/Stop.

On this target, the header's lowest byte contains the tag:

```text
%address {mach_type: addr} = Cadda %p, -8
%tag {mach_type: int} = Cload [chunk=Byte_unsigned, mutability=Mutable] %address
```

These illustrative temporary names describe the actual operation sequence;
see the saved SSA for exact names and blocks. The compiler uses Cswitch for
three payload constructors, or a conditional for two. We preserve its choice.
Case 03's switch has tags 0, 1, 2 selecting A, B, C respectively.

After selecting B, payload zero is `Cload Word_val p`; payload one is
`Cload Word_val (Cadda p 8)`, just like record fields. The byte load returns
machine Int, while a payload word load returns machine Val. Neither annotation
is a source semantic type. The compiler's Mutable load flag is preserved.

## Rules added or generalized

- **Calloc**: accept nonempty ordinary blocks with tags 0..245, zero color bits,
  and a header size exactly matching the operand field count. Previously only
  tag zero was admitted. Reserved runtime tags, empty blocks, wrong sizes and
  nonliteral headers remain rejected. Header operand kind and value are retained.
- **Cand**: bitwise AND of scalar machine words, returning Int. This is the only
  new base computational opcode. It preserves the immediate/block test.
- **Cadda**: allow the literal header offset -8 as well as nonnegative aligned
  field offsets. Result remains Addr; no arbitrary signed-offset expansion.
- **Cload Byte_unsigned**: zero-extended byte load returning Int. Word_val loads
  still return Val; both preserve their original mutability attribute.
- **Ccatch/Cexit arguments**: a single nonrecursive handler can receive scalar
  arguments. Each exit evaluates arguments right to left, retains their positions
  and branches to the handler. Handler parameters become phis over the incoming
  edges, or reuse the operand for one edge. Declared Cmm parameter types constrain
  arguments (Int can flow to Val); SSA phis use the actual incoming type join.
  Handler bindings have lexical scope, and no derived Addr can be passed.
- Existing conditionals, switches, joins, direct calls and bindings compose
  unchanged. Cexit arguments have child paths 0..n-1; Ccatch keeps body path 0
  and handler path 1. Recursive/multiple handlers remain rejected.

Why handler arguments? In case 07, `A n | B n -> n + 1` shares one continuation.
The compiler emits `Cexit (id, [payload])` from each matching path. The handler
gets a phi selecting that payload, then one Caddi by 2 (tagged increment).
The guard's successful branch returns separately. This is a local CFG transfer,
not a runtime exception or a function call.

## Cases and limits

The separate cases cover immediate enumerations; nonzero block tags; mixed
constant/payload matches; option; result; nested constructor blocks; a guard
and shared or-pattern payload; inline-record constructor payloads; and an
explicit unboxed variant. Inline-record fields live in the constructor block.
`Wrap of int [@@unboxed]` has only the payload representation and no allocation.

The scope is the tested ordinary variant layouts and exhaustive matching forms.
Static payload constants and float computation have real rejection fixtures.
Nonexhaustive-match exceptions, extensible/polymorphic variants, GADTs as a
claimed feature, recursive heap structures/lists, arbitrary static data,
closures, mutation and GC behavior remain deferred. There is no whole-module
translation: module data and initialization remain outside selected functions.

## Validation and reproduction

```sh
dune build
sh experiments/10_algebraic_data_types/generate_ir.sh
sh experiments/10_algebraic_data_types/generate_cases.sh
sh experiments/10_algebraic_data_types/generate_boundaries.sh
dune runtest
```

All ten supported examples passed 1,100 comparisons each (100 boundary pairs
plus 1,000 seeded random pairs): **11,000 new native/Cmm/SSA comparisons**, and
**100,454 total** across experiments. Native harnesses inspect source constructors;
test heaps serialize immediate values and tag-labelled payload blocks. Thus
identical payloads with different constructor tags remain distinguishable.
Cmm and SSA execution traces and full abstract heap contents also agree.

Checks cover exact stock/extracted Cmm equality, all original operation attributes,
literals, debug/path mapping, SSA validation, and independent-process output
reproducibility. Six malformed-header checks run per case. Additional synthetic
checks exercise parameterized exits with narrower Int incoming values, invalid
arity/types, unsigned byte extension and rejection of signed-byte loads.
Two actual unsupported examples fail explicitly without partial SSA. All 121
earlier saved SSA files (including aliases) remain byte-identical when regenerated.
The test heap models successful allocation and loads, not GC or memory safety.

Pinned source references are recorded in [compiler_sources.md](../../docs/compiler_sources.md).
Stop here for researcher review; do not advance to lists or another feature.
