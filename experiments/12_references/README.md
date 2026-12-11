# Experiment 12 — Heap-backed integer references

This approved milestone follows lists in the revised roadmap. The environment
remains OCaml 4.14.2, non-Flambda, amd64 Linux (64-bit words, 63-bit OCaml ints),
with Dune 3.24.2. The authoritative specification is unchanged. This milestone
supports the actual heap load/store forms for integer references, not every
source program containing ref. See the explicit boundaries below.

## Simple source

[example.ml](example.ml):

```ocaml
let update (r : int ref) delta = r := !r + delta; !r
```

The reference is supplied by the caller so its cell really exists in the Cmm.
The int annotation ensures an immediate-valued store rather than the general
pointer write-barrier path. It is not copied onto SSA as a semantic type.

- [Main actual Cmm and SSA](WALKTHROUGH.md)
- [Eleven separate cases](cases/README.md)
- [Combined source/Cmm/SSA walkthrough](cases/WALKTHROUGH.md)
- [Validation](dumps/validation/results.txt)
- [Explicit boundaries](boundaries/README.md)

## Memory representation

An ordinary reference is a mutable one-field, tag-zero heap block. A reference
holding source integer 5 has this layout on our target:

```text
r - 8: header = 1024 = (1 << 10) + 0
r + 0: field = 11 = tagged 5              <-- r points here
```

`ref x` uses Calloc with header 1024. `!r` reads field zero with Cload.
`r := y` changes that field with Cstore; it leaves the reference pointer unchanged.
`let alias = r` gives another name to the same pointer, not a copy of the cell.

Updating r with delta 10 loads 11, adds tagged 10 (21), subtracts 1, stores 31,
and reads 31 back. That is source result 15, still represented as 2*15+1.

## Actual main SSA

```text
define @camlExample__update_267(%r_269 {mach_type: val}, %delta_270 {mach_type: val}) -> {mach_type: val} {
entry:
    %t0 {mach_type: val} = Cload [chunk=Word_val, mutability=Mutable] %r_269
    %t1 {mach_type: int} = Caddi %t0, %delta_270
    %t2 {mach_type: int} = Caddi %t1, -1
    Cstore [chunk=Word_val, mode=Assignment] %r_269, %t2
    %t3 {mach_type: val} = Cload [chunk=Word_val, mutability=Mutable] %r_269
    ret %t3
}
```

The store does not define a temporary. The later load remains explicit; we do not
replace it with the stored operand or eliminate repeated loads. Every scalar
SSA definition is still assigned exactly once. Memory contents can change, and
the ordered instruction list plus CFG describes when those changes occur.
This is value SSA with ordered effects, not Memory SSA or an alias-analysis pass.

## New and generalized rules

1. **Optional instruction results.** Ssa.instruction.result is now int option:
   Some id for a value-producing operation, None for a zero-component effect.
   The builder allocates no temporary ID for an effect. The validator rejects a
   result on a void operation, missing scalar definitions, invalid addresses,
   arities, operand availability and machine types. Existing saved SSA rendering
   is unchanged. Phi results remain ordinary scalar definitions.
2. **Cstore.** Admit Word_val and Word_int chunks with Assignment mode, preserving
   both attributes. Operands stay address then value, evaluated right to left
   according to the existing Cmm rule. Stores are accepted only in discarded
   effect context; using one as a scalar operand is rejected. Result machtype is
   the original empty Cmm.typ_void, kept internally. No source-unit value is
   invented for the instruction.
3. **Word_int loads.** incr emits Cload Word_int and Cstore Word_int, with a
   Caddi by 2 for tagged increment. Word_int loads return machine Int; Word_val
   loads still return Val. Both retain the compiler's mutability attribute.
4. **Void direct Capply.** The compiler may discard a callee's result using
   Capply typ_void. In effect context this now emits an ordered Capply with no
   result; the original void payload remains internal. A call with a scalar
   result retains the existing `%t {mach_type: ...} = Capply ...` format.
   Indirect/external calls and void values in scalar positions remain rejected.
5. **Sequencing and branches.** Existing Csequence lowers the first expression
   for effects, then the second. Discarded conditionals preserve branch-local
   stores and join without a fictitious value. When a value-producing conditional
   selects a reference, the existing Val phi chooses the pointer to update.
   No new memory phi is introduced.

Source `()` and a void machine operation are different. In case 03, Cmm performs
Cstore and then returns Cconst_int 1 for unit. In case 08, the set function still
returns that unit value, while its caller uses Capply typ_void to ignore it:

```text
Capply @camlExample__set_267, %r_273, %y_274
%t0 {mach_type: val} = Cload [chunk=Word_val, mutability=Mutable] %r_273
ret %t0
```

No result-type payload is redundantly printed on scalar calls. No LLVM opcode
names replace Cstore/Cload/Capply, and no semantic enrichment is added.

## Cases

The separate folders cover allocation/return of a reference, reading, assignment
returning unit, aliases, incr plus sequential writes, a conditional update,
effects inside arithmetic operands, mutation through a direct call, an escaping
local reference, swapping distinct/aliased cells, and choosing which reference
to update through a conditional.

For the escaping local case, [@inline never] on make retains a visible direct
call and heap allocation for study. It is an experimental control, not a language
requirement for references. The plain local-reference case is saved separately
as an actual compiler-optimization boundary.

## Boundaries that matter

- **Promoted local references:** `let r = ref x in r := !r + y; !r` is optimized
  into Clet_mut/Cassign without a heap allocation. These mutable-register forms
  need their own SSA state/merge handling and remain rejected. We do not
  reconstruct a fictitious heap cell to bypass the compiler output.
- **Pointer-containing references:** an int list ref assignment emits the
  external runtime call caml_modify, needed for GC write-barrier semantics.
  Cextcall remains rejected; we never replace that call with a plain store.
- Floating chunks, initialization/root stores, loops, arbitrary mutable locals,
  external calls, exceptions, GC behavior and whole-module initialization are
  not implemented by this milestone. Some same-layout mutable integer record
  assignments now work because they use exactly the new Cstore rule.

See the saved real Cmm and diagnostics under boundaries. These limitations are
part of the supported scope, not silently omitted computations.

## Validation and source grounding

Twelve supported examples each pass 1,100 native/Cmm/SSA comparisons: 100 boundary
pairs plus 1,000 seeded random pairs. Tests compare scalar/reference results and
final input-cell states, exact operation/branch traces, write address/old/new
value traces, complete abstract heaps and allocation/store counts. The swap case
covers 550 distinct-cell and 550 aliased-cell inputs. Tests include min_int/max_int
and tagged arithmetic wraparound. Five targeted rejection checks cover void
value misuse, fabricated results, missing results, store arity and address types.

**13,200 new native comparisons; 126,854 overall.** Dune build/runtest pass.
All **177 earlier saved SSA files** remain byte-identical when freshly lowered
(excluding the newly promoted record boundary). Former record-store and discarded
call boundaries also pass five Cmm/SSA checks each; these ten checks are not
included in the native count. Operation attributes, literal kinds, debug/path
mapping and independent-process SSA determinism are checked throughout.

The small test-only Ref_heap module extends the previous heap model with stores.
Its callback's placeholder return is ignored for effects and never enters SSA.
Separate Cmm/SSA heaps and source-level native harnesses provide complementary
checks; neither GC correctness nor arbitrary memory safety is proved.

Pinned compiler sources: cmm.mli (Cstore payload and Clet_mut), lambda.mli
(Assignment versus initialization), selectgen.ml (Cstore result typ_void),
cmm_helpers.ml set_field/setfield/offsetref (stores, barriers, incr), and
lambda/simplif.ml eliminate_ref (local-reference promotion). Details are in
[compiler_sources.md](../../docs/compiler_sources.md).

## Reproduce

```sh
dune build
./experiments/12_references/generate_ir.sh
./experiments/12_references/generate_cases.sh
./experiments/12_references/generate_boundaries.sh
dune runtest
```

Each positive case saves compiler configuration, parse/typed trees, Lambda,
Clambda, Cmm, Linear, assembly, .cmt, compact Cmm and SSA for selected functions.
Native build artifacts remain in dumps/compiled. Stop here for review before
extending reference support or advancing to closures.

## Update in Experiment 13

The promoted-local gap described above is now supported for acyclic scalar
control flow; see [the new report](../13_local_references/README.md). The original
Experiment 12 scope/results are retained as historical documentation. Loops and
pointer write barriers remain separate limits.
