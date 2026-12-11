# Experiment 11 — Lists

The next approved feature after ordinary variants is lists: pattern matching and
recursion were already implemented earlier in our revised roadmap. This milestone
uses the existing OCaml 4.14.2, non-Flambda, amd64 Linux setup (64-bit words,
63-bit OCaml integers; Dune 3.24.2). The authoritative project specification is
unchanged. No semantic enrichment or embeddings are added.

## Small main example

[example.ml](example.ml):

```ocaml
let make x xs = x :: xs
```

This allocates one new list cell and shares the existing list as its tail.
The source function is polymorphic; our native tests instantiate it with integers.
We do not infer or attach that semantic type to SSA.

- [Actual main Cmm and SSA](WALKTHROUGH.md)
- [All eleven additional cases](cases/README.md)
- [Combined source/Cmm/SSA walkthrough](cases/WALKTHROUGH.md)
- [Main validation results](dumps/validation/results.txt)
- [Explicit unsupported cases](boundaries/README.md)

## What a list is in memory

The compiler's built-in list type has two constructors: `[]` and `head :: tail`.
`[]` is immediate machine value **1**, the tagged constant-constructor index zero.
A nonempty cell is a tag-zero block with two fields: its head and its tail.
For the integer list `[10; 20]`, the representation on this target is:

```text
list pointer p
    |
    v
p - 8: header 2048               q - 8: header 2048
p + 0: head = 21 (tagged 10)      q + 0: head = 41 (tagged 20)
p + 8: tail = q  ---------------->q + 8: tail = 1 (empty list)
```

The pointer addresses field zero, with the header one word before it. Each field
occupies 8 bytes. Header 2048 encodes two fields and tag zero: `(2 << 10) + 0`.
The header also has runtime GC-related bits; the allocation operands here have
zero color bits. A list is a linked chain, not one contiguous array. The addresses
above illustrate layout, not saved native addresses.

A head is a general OCaml value; in these validation cases it is a tagged integer.
A tail is either another cell pointer or immediate 1. Source names such as `list`,
`head`, and `tail` are not encoded as new computational opcodes.

## Actual Cmm and SSA for prepend

```ocaml
Cop (Calloc,
  [Cconst_natint (2048n, dbg);
   Cvar x/269;
   Cvar xs/270],
  dbg)
```

```text
define @camlExample__make_267(%x_269 {mach_type: val}, %xs_270 {mach_type: val}) -> {mach_type: val} {
entry:
    %t0 {mach_type: val} = Calloc 2048, %x_269, %xs_270
    ret %t0
}
```

The second field is the existing tail pointer; no copying of xs occurs. For a
multi-element dynamic literal, the compiler emits nested allocations. Our
right-to-left operand lowering constructs the tail before the outer cell and
preserves head/tail operand positions. Case 01 demonstrates this with `[x; x+1]`.

## Empty checks and field access

For `match xs with [] -> ... | head :: tail -> ...`, the inspected Cmm tests
`Cand xs, 1`. Valid nonempty-list pointers have low bit zero; the only immediate
constructor of a well-typed list is `[]`. This is not a general input-validation
check for arbitrary machine words. Fields are loaded only on the nonempty path.

| Source concept | Existing Cmm computation | Machine result |
|---|---|---|
| Test empty vs cell | `Cand xs, 1` then a conditional | Int condition |
| Read head | `Cload (Word_val, Mutable) xs` | Val |
| Locate tail | `Cadda xs, 8` | Addr |
| Read tail | `Cload (Word_val, Mutable)` at that address | Val |
| Construct cell | `Calloc 2048, head, tail` | Val |
| Empty list | `Cconst_int (1, dbg)` | Literal, no instruction |

No header-tag load is needed in these cases: lists have only one block
constructor. The compiler's load mutability flags are retained exactly; they do
not imply that source lists are mutable. Machine Val does not mean semantic list.

Case 03's safe tail access returns the existing tail. Case 10 tests empty,
singleton and longer lists by checking the tail before reading a second head.

## Recursion and rebuilding

The sum example is:

```ocaml
let rec sum = function
  | [] -> 0
  | head :: tail -> head + sum tail
```

Its Cmm checks emptiness, loads the tail, calls sum on that tail, loads the head,
and performs tagged addition. The actual SSA keeps this order and uses Capply for
the recursive call. A phi joins tagged zero (machine 1) with the nonempty result.
The Capply result payload is Val even though this function body's arithmetic
result is inferred Int; that existing machine-type distinction is preserved.

For map, the recursive call produces a new tail, then Calloc builds a cell around
it. Reverse allocates a cell in an accumulator and passes that accumulator to the
next recursive call. Append returns its right argument when its left list is
empty; otherwise it recursively copies the left spine. Case 08 uses `append xs xs`
and verifies that the suffix after the copied cells is physically the original xs.
Filter allocates only for positive elements. The contains example uses the
existing short-circuit/static-exit rules and stops at the first matching element.

The source reverse helper is tail recursive. Our custom SSA retains Capply and
returns; it does not guarantee constant-stack execution or implement a tail-call
execution engine. Tests use finite lists of length at most 128.

## Translation rules and implementation decisions

**No production lowering rule or opcode needed changing.** This is a composition
of the existing variant layout, field-load, conditional, direct-call, recursion
and static-exit rules. No list-specific special case, normalization, `cons`,
`head`, `tail` or `list_map` opcode is introduced.

The implementation additions are the experiment/case sources and generation
workflow, a small test-only List_heap view over the existing abstract heap, and
a list validation suite. The readable Typedtree/Cmm tools already handle these
constructors and top-level recursive functions. The source uses local direct
recursive helpers so every selected callee can be checked in one closed group;
it does not add higher-order or standard-library linking support.

## Validation

All **13,200 new native/Cmm/SSA comparisons pass**: twelve examples, each with
100 deterministic boundary fixtures and 1,000 seeded random fixtures. Inputs
include empty and singleton lists, lengths up to 128, zeros, negative/positive
values, min_int/max_int and overflow-sensitive arithmetic. Search cases
explicitly include head hits, deeper hits and misses.

The tests compare:

- Source-level native results against both independent Cmm and SSA traversals.
- Exact stock/extracted Cmm, operation constructors/attributes, literal kinds,
  debug/path provenance, and independently regenerated SSA text.
- Executed operation/branch traces and recursive call traces.
- Complete abstract heaps, independently specified allocation counts and input
  immutability. Rebuilt spines must use fresh cells, including identity-content cases.
- Prepend/tail/append pointer sharing in both test heaps **and native harnesses**.
- The number of search calls against the position of the first match.

Total project native comparisons: **113,654**. `dune build` and `dune runtest`
pass. All **146 earlier saved SSA files**, including entry aliases, remain
byte-identical when freshly lowered. Tests model successful allocations and
reads; they are not a GC, whole-runtime or memory-safety proof.

## Reproduce and inspect

```sh
dune build
./experiments/11_lists/generate_ir.sh
./experiments/11_lists/generate_cases.sh
./experiments/11_lists/generate_boundaries.sh
dune runtest
```

Each supported directory saves compiler configuration, parse/typed trees, Lambda,
Clambda, Cmm, Linear, assembly, .cmt, readable nested Cmm and SSA for every selected
function. Harness build products are under dumps/compiled. Source grounding is
recorded in [compiler_sources.md](../../docs/compiler_sources.md).

## Scope and stopping point

Validated scope: dynamic finite integer lists and the selected direct recursive
operations; generic source construction is tested at that concrete instantiation.
Static list constants require returned data-symbol support and remain rejected.
Experiment 14 adds Craise/exception behavior; this nonexhaustive fixture still rejects its static location payload.
The two actual boundary examples save exact diagnostics and no partial SSA.

Higher-order List.map/fold callbacks, arbitrary standard-library resolution,
cyclic lists, mutation, exceptions, arbitrary element representations, GC and
semantic type enrichment are not implemented by this milestone. Stop here for
review. Mutable references are the next deferred roadmap feature.
