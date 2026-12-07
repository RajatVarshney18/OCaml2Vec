# Experiment 02 — Nested Arithmetic

This report records the Experiment 02 milestone. Experiment 03 subsequently
adds immutable `Clet` support to the shared translator; this experiment's
saved SSA and tests remain unchanged. See [Experiment 03](../03_local_let/README.md)
for the current binding support.

Completed and validated on 2026-12-02 after researcher approval to work through
another example and generalize the translator. Following the project roadmap,
this experiment adds nested arithmetic with multiplication:

```ocaml
let product_of_sums x y z = (x + y) * (y + z)
```

The objective is to flatten a deeper Cmm tree with computations in both
operands, preserving the exact compiler operations and integer representation.

## Environment and commands

Uses the existing OCaml 4.14.2 switch: amd64 Linux, 64-bit machine words,
63-bit source integers, Flambda disabled. No compiler or switch was modified.
The shared extractor still checks this configuration. A local `dune` library
stanza gives the editor a configuration for `example.ml`; research artifacts
come from direct compiler invocations.

From the project root:

```sh
dune build
./experiments/02_nested_arithmetic/generate_ir.sh
dune runtest
```

The per-experiment wrapper calls `tools/generate_ir.sh` with this directory,
exact symbol `camlExample__product_of_sums_267`, test executable
`test_nested_arithmetic` and `native_nested_harness.ml`. The shared script saves
the stock dumps, runs structured extraction, checks equality and determinism,
prints readable trees and runs the experiment's native comparison tests.
The Experiment 01 wrapper uses the same script with its own symbol and tests.

## Actual compiler output

The inferred signature is `int -> int -> int -> int`. The stock Cmm body is:

```text
(function{example.ml:1,20-45} camlExample__product_of_sums_267
     (x/269: val y/270: val z/271: val)
 (+ (* (+ (+ x/269 y/270) -2) (>>s (+ (+ y/270 z/271) -1) 1)) 1))
```

Structured inspection confirms the displayed `+`, `*`, and `>>s` represent
`Caddi`, `Cmuli`, and `Casr`, respectively. All three are nullary operation
constructors in pinned `cmm.mli`; their operands live in the surrounding `Cop`.
All three operation results are `typ_int` in `Selectgen.oper_result_type`.

For source sums `a = x+y` and `b = y+z`, interpreted with OCaml's 63-bit wrapping,
the compiler computes:

1. `T(y) + T(z) - 1`: the tagged right sum, `T(b)`.
2. Arithmetic right shift by one: the signed untagged value `b`.
3. `T(x) + T(y) - 2`: the even left factor `2a` modulo 2^64.
4. Multiply the factors, then add one: `2ab+1`, the tagged product.

The literal `-2` is already present in Cmm. In the pinned compiler,
`mul_int_caml` decrements the first tagged operand and untags the second, then
increments their product. `add_const` combines the left sum's tag correction
with this further decrement. Our translator does not redo those optimizations.
See [pinned source references](../../docs/compiler_sources.md).

## Actual generated SSA

```text
define @camlExample__product_of_sums_267(%x_269 {mach_type: val}, %y_270 {mach_type: val}, %z_271 {mach_type: val}) -> {mach_type: int} {
entry:
    %t0 {mach_type: int} = Caddi %y_270, %z_271
    %t1 {mach_type: int} = Caddi %t0, -1
    %t2 {mach_type: int} = Casr %t1, 1
    %t3 {mach_type: int} = Caddi %x_269, %y_270
    %t4 {mach_type: int} = Caddi %t3, -2
    %t5 {mach_type: int} = Cmuli %t4, %t2
    %t6 {mach_type: int} = Caddi %t5, 1
    ret %t6
}
```

The right subtree is lowered first, matching our source-grounded right-to-left
traversal. Operand positions remain unchanged: the multiplication consumes
the left result `%t4` first and the right result `%t2` second. Each temporary
is defined once and before every use. No phi nodes are needed.

For `x=2`, `y=3`, `z=4`, parameter words are `5`, `7`, `9`:

| Result | Machine computation | Value |
|---|---|---:|
| `%t0` | `7 + 9` | 16 |
| `%t1` | `16 - 1` | 15 |
| `%t2` | arithmetic `15 >> 1` | 7 |
| `%t3` | `5 + 7` | 12 |
| `%t4` | `12 - 2` | 10 |
| `%t5` | `10 * 7` | 70 |
| `%t6` | `70 + 1` | 71 |

Machine word `71` represents native result `35`. These interpretations explain
the computation; they are not semantic annotations added to SSA.

## What changed in the implementation

- `lib/cmm_to_ssa.ml`: one supported-`Cop` case now recursively lowers an
  argument list, visiting its tail first and restoring original positions.
  It emits the incoming `Cmm.operation` unchanged at any supported nesting depth.
- `lib/cmm_subset.ml`: centralizes the accepted operations, two-operand arity,
  `Int` result type and literal `Casr` count range. Lowering and validation both
  use it. Variable shift counts and counts outside `0..63` fail explicitly.
- `lib/ssa_validate.ml`: uses those shared rules while retaining definition,
  parameter, operand-type and return checks.
- `tools/generate_ir.sh`: shares the existing artifact workflow between the
  two small experiment wrappers. No parser or compiler modification was added.
- `tests/arithmetic_support.ml`: shares the two independent tree/SSA evaluators
  and test helpers. Addition/multiplication wrap with `Int64`; `Casr` uses signed
  `Int64.shift_right`. The new native harness calls the actual compiled example.

The SSA ADTs, builder and printer were already sufficient. New vocabulary is
only `Cmuli` and `Casr`; structural vocabulary remains `ret`. Existing unsupported
constructors such as `Clet`, calls and control flow still fail.

## Validation and saved evidence

`dune build`, `dune runtest`, and both experiment generation scripts passed.

- Full extracted Cmm is byte-identical to stock `ocamlopt -dcmm` output.
- Repeated extraction in a separate process gives identical Cmm and SSA.
- The test reconstructs the entire Cmm expression from SSA definitions and
  operands, including exact constants, identities, operation order and debug
  information, and checks it against the compiler's original tree.
- Expected opcode/tree-path sequences verify right-before-left traversal, and
  temporary IDs and machine types are checked explicitly.
- **2,000 triples** agree across Cmm evaluation, SSA evaluation and native OCaml:
  1,000 exhaustive combinations of ten boundary/representative values and 1,000
  seeded random triples. They include negatives, zeros, wrapped sums and products.
- Nine rejection checks cover malformed multiplication/shift arity, negative,
  oversized and variable shift counts, and unsupported division. Four direct
  signed-shift checks verify sign extension and counts 0, 1 and 63. This matters
  because the even multiplication factor could mask a logical-shift error in
  the final tagged result alone.
- Experiment 01 still passes its 1,100 native comparisons and 15 rejection
  checks, preserving its original two-instruction SSA.

Observed native examples: `(2+3)*(3+4) = 35`, `(-1+0)*(0+2) = -2`, and
`(max_int+1)*(1+1) = 0`, with tagged results 71, -3 and 1 respectively.

| Artifact | Location |
|---|---|
| Compiler version/config/flags | [environment](dumps/environment) |
| Parsetree | [parsetree/example.txt](dumps/parsetree/example.txt) |
| Source types | [typedtree/inferred_types.txt](dumps/typedtree/inferred_types.txt) |
| Typedtree raw / readable | [raw](dumps/typedtree/raw/example.txt), [readable](dumps/typedtree/pretty/example.txt) |
| Lambda raw / simplified | [raw](dumps/lambda/raw.txt), [simplified](dumps/lambda/simplified.txt) |
| Clambda | [clambda/example.txt](dumps/clambda/example.txt) |
| Cmm stock / extracted / readable | [stock](dumps/cmm/raw/example.txt), [extracted](dumps/cmm/raw/extracted.txt), [readable](dumps/cmm/pretty/example.txt) |
| Compact nested Cmm expression | [cmm/pretty/example_expression.txt](dumps/cmm/pretty/example_expression.txt) |
| Linear IR / assembly | [linear](dumps/linear/example.txt), [assembly](dumps/assembly/example.s) |
| Native artifacts and binary Typedtree | `dumps/compiled/example.{cmi,cmx,o,cmt}` |
| SSA | [ssa/example.ssa](dumps/ssa/example.ssa) |
| Test output | [validation/results.txt](dumps/validation/results.txt) |

## Scope and next decision

Only the computational body is translated. Five data phrases (two empty),
the static closure and `caml_curry3` reference, module block/GC roots and
`camlExample__entry` are retained in Cmm dumps but omitted from SSA. We do not
claim whole-module equivalence or executable LLVM output.

Typedtree displays `int -> int -> int -> int`, but we have not projected source
types onto machine temporaries. Semantic enrichment, embeddings, effects,
variable shifts, other targets, local-let lowering and control flow remain
deferred. No blockers remain. Stop here for researcher review before Experiment 03.
