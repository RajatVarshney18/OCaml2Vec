# Experiment 03 — Local Let Bindings

The original example below is now supplemented by
[14 additional binding cases](cases/README.md). Open the
[combined source/Cmm/SSA walkthrough](cases/WALKTHROUGH.md) to compare them.
Run `./experiments/03_local_let/generate_cases.sh` from the project root to
regenerate the suite. The extension remains part of Experiment 03.

Completed and validated on 2026-12-02 after researcher approval to move to the
next OCaml feature. Source:

```ocaml
let square_sum x y =
  let sum = x + y in
  sum * sum
```

Objective: lower an immutable local binding through a lexical environment,
compute its defining expression once, and reuse its SSA value at each use.
The repeated use ensures this example's binding survives compiler optimization;
the actual stock Cmm confirms a `Clet` remains.

## Environment and reproduction

The existing compiler is OCaml 4.14.2, non-Flambda, amd64 Linux, with 64-bit
machine words and 63-bit source integers. No compiler or switch was modified.
The experiment has a Dune library stanza for editor configuration.

From the project root:

```sh
dune build
./experiments/03_local_let/generate_ir.sh
dune runtest
```

The wrapper uses the existing `tools/generate_ir.sh` workflow with exact symbol
`camlExample__square_sum_267`, test `test_local_let` and
`native_local_let_harness.ml`. It generates stock compiler dumps, structured Cmm,
readable trees and SSA, verifies equality/determinism, and runs native tests.

## Actual Cmm

```text
(function{example.ml:1,15-53} camlExample__square_sum_267
     (x/269: val y/270: val)
 (let sum/271 (+ (+ x/269 y/270) -1)
   (+ (* (+ sum/271 -1) (>>s sum/271 1)) 1)))
```

The binding has constructor shape
`Clet (binding, defining_expression, body)`. Its binding identity is `sum/271`,
distinct from parameters `x/269` and `y/270`; both uses of `sum` are `Cvar`
references to this same original identity. The printed arithmetic uses the
existing constructors `Caddi`, `Cmuli` and `Casr`.

The definition computes the tagged sum. In the body, one use is decremented
to twice the source sum and the other is untagged with an arithmetic right
shift. Multiplying those factors and adding one gives the tagged square.
No normalization or arithmetic optimization is added by our translator.

The original 4.14.2 `Cmm.Clet` signature, `Cmmgen` immutable-binding case and
`Selectgen` definition-before-body evaluation were checked in the installed
source tree. [Pinned references](../../docs/compiler_sources.md) record them.

## Generalized lowering

The recursive function in `lib/cmm_to_ssa.ml` now receives `env` explicitly.
Its new rule is:

```ocaml
| Clet (binding, definition, body) ->
    let v = Backend_var.With_provenance.var binding in
    if Backend_var.Map.mem v env then
      fail path "duplicate local binding identity";
    let value = expression env (path @ [0]) definition in
    let body_env = Backend_var.Map.add v value env in
    expression body_env (path @ [1]) body
```

Here `value` is `(SSA operand, Cmm machine type)`. The RHS is evaluated once
in the enclosing environment; the new binding becomes available only in the
body. The persistent map leaves enclosing/sibling environments unchanged.
Shadowing is handled by distinct compiler identities, even when names match.
An already active identity reused as a new binding is rejected as malformed.

For this example, after lowering the definition:

```text
x/269   -> parameter %x_269 {mach_type: val}
y/270   -> parameter %y_270 {mach_type: val}
sum/271 -> temporary %t1 {mach_type: int}
```

Both body uses resolve to `%t1`. `Clet` itself emits no instruction, copy,
assignment or phi. Its result is the body's result. Binding machine types
come from definitions: this `Caddi` result is `Int`; a parameter alias would
retain its original `Val` type. No source semantic types are inferred.

The existing SSA ADTs, builder, operation subset, validator and printer suffice.
The Cmm interpreter now evaluates local bindings; the SSA interpreter is
unchanged. The Cmm inspector displays binding identity and both children;
the Typedtree inspector displays nonrecursive `Texp_let` for inspection only.

## Generated SSA

```text
define @camlExample__square_sum_267(%x_269 {mach_type: val}, %y_270 {mach_type: val}) -> {mach_type: int} {
entry:
    %t0 {mach_type: int} = Caddi %x_269, %y_270
    %t1 {mach_type: int} = Caddi %t0, -1
    %t2 {mach_type: int} = Casr %t1, 1
    %t3 {mach_type: int} = Caddi %t1, -1
    %t4 {mach_type: int} = Cmuli %t3, %t2
    %t5 {mach_type: int} = Caddi %t4, 1
    ret %t5
}
```

The definition's two operations precede the body's four. Within the body,
right-to-left `Cop` traversal emits the shift before the decrement, retaining
the original multiplication operand positions. `%t1` is defined once and
used twice; `%t0`/`%t1` are not recomputed for the two occurrences of `sum`.

For `square_sum 2 3`, tagged inputs are 5 and 7. Temporaries hold
`12, 11, 5, 10, 50, 51`, respectively. The returned word 51 represents 25.
For a source-width wrapped sum `s`, the body computes
`(T(s)-1) * Casr(T(s),1) + 1 = 2s*s+1 (mod 2^64)`, including overflow.

Trace paths are child indices from the original function body. For a `Clet`,
index 0 denotes its definition and index 1 its body. The existing `.argN`
display is retained for those edges. Thus `%t0` maps to `body.arg0.arg0` and
`%t1` to `body.arg0`; body instructions start with `body.arg1`.
The original local binding/provenance object remains in Cmm and its dumps,
not a separate SSA binding table. SSA instruction paths and debug information
provide traceability; the SSA text alone cannot recover the original let syntax.

## Validation

`dune build`, `dune runtest` and all three generation scripts passed.

- Full structured Cmm rendering equals stock `ocamlopt -dcmm` byte for byte.
  Stock `-dcmm-invariants` passes.
- Separate extraction processes produce identical Cmm and SSA.
- An exact expected-SSA fixture checks all six operations, constants, parameter
  names, types, temporary IDs, operand positions, return and shared `%t1`.
  Additional checks compare actual compiler identities, debug info and tree paths.
- **1,100 pairs** agree between Cmm evaluation, SSA evaluation and the separately
  compiled native harness: 100 boundary/representative combinations and 1,000
  seeded random pairs spanning the source integer range.
- **11 lexical checks** cover constant/parameter aliases, alias chains,
  dependent nested bindings, distinct same-name locals, shadowing and enclosing
  scope, one-time evaluation/reuse, and lowering of an unused definition.
  Direct structured-Cmm fixtures avoid compiler simplification removing these
  cases. Their expected raw machine words and instruction counts are explicit.
- **Nine rejection checks** cover self-reference, two ways of escaping scope,
  duplicate active local/parameter identities, mutable bindings, assignment,
  an unsupported unused definition and an unsupported body. A diagnostic check
  also verifies the function symbol, child path and unbound variable identity.
- Experiment 01's 1,100 and Experiment 02's 2,000 comparisons still pass.
  SHA-256 comparisons confirm their regenerated SSA files are byte-identical
  to the versions saved before the Experiment 03 changes. The old Experiment 01
  malformed-Clet fixture now explicitly checks duplicate binding identity.

Observed examples:

| Source call | Native result | Cmm/SSA tagged word |
|---|---:|---:|
| `square_sum 2 3` | 25 | 51 |
| `square_sum (-1) 3` | 4 | 9 |
| `square_sum max_int 0` | 1 | 3 |
| `square_sum max_int 1` | 0 | 1 |

Machine evaluation uses full 64-bit `Int64` arithmetic; native results obey
63-bit OCaml integer wraparound. The checks support the selected function-body
claim; they are not exhaustive enumeration or a whole-module proof.

## Artifacts

| Artifact | Location |
|---|---|
| Compiler version/config/flags | [environment](dumps/environment) |
| Parsetree | [parsetree/example.txt](dumps/parsetree/example.txt) |
| Source signature | [typedtree/inferred_types.txt](dumps/typedtree/inferred_types.txt) |
| Typedtree raw / readable | [raw](dumps/typedtree/raw/example.txt), [readable](dumps/typedtree/pretty/example.txt) |
| Lambda raw / simplified | [raw](dumps/lambda/raw.txt), [simplified](dumps/lambda/simplified.txt) |
| Clambda | [clambda/example.txt](dumps/clambda/example.txt) |
| Cmm stock / extracted / readable | [stock](dumps/cmm/raw/example.txt), [extracted](dumps/cmm/raw/extracted.txt), [readable](dumps/cmm/pretty/example.txt) |
| Compact nested Cmm expression | [cmm/pretty/example_expression.txt](dumps/cmm/pretty/example_expression.txt) |
| Linear IR / assembly | [linear](dumps/linear/example.txt), [assembly](dumps/assembly/example.s) |
| Native objects and binary Typedtree | `dumps/compiled/example.{cmi,cmx,o,cmt}` |
| SSA | [ssa/example.ssa](dumps/ssa/example.ssa) |
| Test output | [validation/results.txt](dumps/validation/results.txt) |

## Vocabulary, omissions and next decision

New supported expression constructor: `Clet`. New computational/structural
opcodes: **none**. Computation remains `Caddi`, `Cmuli`, `Casr`, with `ret` as
the structural terminator. No LLVM opcode substitutions were made.

The static closure (`caml_curry2` and the direct function pointer), module block,
GC roots, five data phrases (two empty), and `camlExample__entry` remain outside
SSA and visible in the Cmm dumps. Mutable bindings, assignment, recursive lets,
calls and control flow are unsupported. We do not claim general effectful-let
support: all accepted defining expressions and bodies remain pure.

Typedtree shows `sum : int` and `square_sum : int -> int -> int`; those source
types are displayed, not projected onto SSA. Semantic enrichment, embeddings
and Experiment 04 are deferred. No blockers remain; stop here for researcher
review before beginning conditionals.
