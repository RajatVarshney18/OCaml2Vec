# Experiment 04 — Conditionals

This milestone generalizes the existing scalar arithmetic/immutable-binding
translator to structured `Cifthenelse`. The source is:

```ocaml
let choose x y = if x < y then x + y else x * y
```

The verified environment remains OCaml **4.14.2**, non-Flambda, amd64 Linux,
64-bit machine words and 63-bit source integers; Dune 3.24.2. No compiler changes
or new packages were needed. This experiment adds the main example and
[13 additional cases](cases/README.md), with a
[complete generated source → Cmm → SSA walkthrough](cases/WALKTHROUGH.md).

## Reproduce and inspect

From the project root:

```sh
dune build
./experiments/04_conditionals/generate_ir.sh
./experiments/04_conditionals/generate_cases.sh
./experiments/04_conditionals/boundaries/boolean_condition/generate_ir.sh
dune runtest
```

Each supported example has its own Dune library for editor support. The wrappers
call `tools/generate_ir.sh`, which generates parse/typed trees, Lambda, Clambda,
Cmm, Linear, assembly and native artifacts including `.cmt`; extracts structured
Cmm with compiler-libs; compares the entire extracted dump against stock
`ocamlopt -dcmm -dcmm-invariants`; lowers the selected function; prints readable
Cmm/Typedtree; checks reproducibility in a second process; runs native validation.
The extraction pipeline is unchanged. SSA never parses the text dumps.

- [Stock Cmm](dumps/cmm/raw/example.txt)
- [Compact nested Cmm](dumps/cmm/pretty/example_expression.txt)
- [Detailed Cmm with paths](dumps/cmm/pretty/example.txt)
- [Generated SSA](dumps/ssa/example.ssa)
- [Validation log](dumps/validation/results.txt)

## Actual computation

The selected function is `camlExample__choose_267`, with original `Val`
parameters `x/269` and `y/270`. Its stock Cmm body is:

```text
(if (< x/269 y/270)
    (+ (+ x/269 y/270) -1)
    (+ (* (+ x/269 -1) (>>s y/270 1)) 1))
```

The structured comparison is `Cop (Ccmpi Clt, ...)`. It compares signed machine
words and produces raw **0 or 1** of machine type `Int`. It is not a tagged
source boolean. `Cifthenelse` tests zero/nonzero, executing only one arm.
For signed source integers, `T(n) = 2n+1` preserves signed order, so comparing
the tagged inputs implements `x < y`, including `min_int` and `max_int`.

The then arm computes `T(x)+T(y)-1 = T(x+y)`. The else arm computes
`(T(x)-1) * Casr(T(y),1) + 1 = T(x*y)`, modulo 2^64. No tagging operations
were removed or introduced by our translation. Machine `Int` does not assert
that every intermediate is a source integer or a tagged value.

## Actual generated SSA

```text
define @camlExample__choose_267(%x_269 {mach_type: val}, %y_270 {mach_type: val}) -> {mach_type: int} {
entry:
    %t0 {mach_type: int} = Ccmpi [predicate=Clt] %x_269, %y_270
    condbr %t0, b1, b2
b1:
    %t1 {mach_type: int} = Caddi %x_269, %y_270
    %t2 {mach_type: int} = Caddi %t1, -1
    br b3
b2:
    %t3 {mach_type: int} = Casr %y_270, 1
    %t4 {mach_type: int} = Caddi %x_269, -1
    %t5 {mach_type: int} = Cmuli %t4, %t3
    %t6 {mach_type: int} = Caddi %t5, 1
    br b3
b3:
    %t7 {mach_type: int} = phi [b1: %t2], [b2: %t6]
    ret %t7
}
```

For `choose 2 3`, tagged inputs are 5 and 7. `Ccmpi Clt` returns 1, so only
`b1` executes: 5+7-1 = 11, representing source 5. The phi selects `%t2`.
For `choose 3 2`, the comparison returns 0, so only `b2` executes:
(7-1) * (5 >>s 1) + 1 = 13, representing source 6. The phi selects `%t6`.

## New rules and implementation decisions

1. **Comparison operation.** `Cmm_subset` accepts `Ccmpi` with the original
   `Ceq`, `Cne`, `Clt`, `Cgt`, `Cle`, or `Cge` payload. It has two ordered
   scalar register operands and result type `Int`. The printer separates the
   base opcode from `[predicate=...]`; it never substitutes `icmp` or another
   LLVM computational opcode.
2. **Control flow.** `Cmm_to_ssa.expression` first lowers the condition, then
   emits `condbr` to fresh then/else blocks. Both arms inherit the same lexical
   environment. Each arm's final block branches to a shared merge block.
   These are structural SSA operations, not renamed Cmm computations.
3. **Expression result.** A value-producing `Cifthenelse` emits one `phi` in
   its merge block. Its incoming operands are paired with the **actual final
   blocks** of the arms. A nested arm can finish at an inner merge, so using
   the arm's initial block as the incoming predecessor would be wrong.
   Subsequent operations or `Clet` uses receive this phi value.
4. **Machine-type join.** Use the compiler's `Cmm.lub_component`, restricted
   here to scalar `Int` and `Val`: Int/Int → Int, Val/Val → Val,
   Int/Val → Val. A parameter-returning branch and an arithmetic branch can
   therefore merge as `Val`, without a cast or semantic-type inference.
5. **Discarded context.** `discard` lowers the condition and both arm bodies
   into separate blocks, retaining their computations, then joins control
   without a phi. `Ctuple []` is accepted only in discarded context. Case 13
   exercises an `if` without `else` inside a discarded binding; returning
   arbitrary void or supporting general effectful unit code is still outside
   the subset.
6. **Determinism and traceability.** The builder owns separate counters for
   temporary IDs and block labels. Blocks print in allocation order; that is
   not necessarily execution or dominance order. Phi edges can refer to
   labels printed later. Every `Cop` retains its opcode payload, debug info
   and path. `Cifthenelse` paths use children 0/1/2 for condition/then/else;
   branch, arm-block and phi records retain the original three debug payloads.
7. **Validation.** `Ssa_validate` checks unique labels/definitions, valid
   targets, reachability, dominance, local definition-before-use, exact phi
   predecessor coverage, incoming values at predecessor exits, machine-type
   joins and return/condition types. A fixed-point dominance check validates
   the CFG; lowering does not use dominance frontiers or reconstruct SSA from
   arbitrary assignments. Structured Cmm directly identifies each join.

The original right-to-left operand traversal still applies when operands
contain conditionals. Case 08 proves the right conditional finishes before
the left one starts. The translator performs no dead-code elimination or
branch folding: case 10's constant branch disappears in the compiler, whereas
case 12's identical branches survive in Cmm and remain separate in SSA.

Code responsibilities: [IR](../../lib/ssa.ml), [builder](../../lib/ssa_builder.ml),
[lowering](../../lib/cmm_to_ssa.ml), [operation rules](../../lib/cmm_subset.ml),
[validator](../../lib/ssa_validate.ml), [printer](../../lib/ssa_printer.ml).
The compact Cmm printer now renders nested `Cifthenelse` and `Ccmpi` predicates;
the Typedtree inspector recognizes conditionals and the observed boolean/unit
constructors, only for human inspection.

## Validation results and limits

`dune build`, `dune runtest`, all 14 supported generation workflows and the
boundary workflow passed. Each supported fixture checked 100 boundary pairs
and 1,000 seeded random pairs: **15,400 native/Cmm/SSA comparisons**. Tests
compare full 64-bit machine results and executed operation/branch traces,
exercise both outcomes of every retained conditional, and verify complete
static operation/predicate/debug/path correspondence. Additional checks reject
16 malformed CFG/unsupported-branch inputs and test four raw truth values
(0, 1, 2, -1). The actual `Ccatch` boundary has a separate rejection test.

Previous tests still pass (19,600 comparisons), for **35,000 total** across
Experiments 01–04. At completion of the CFG extension, all 17 older fixtures produced byte-identical
SSA. The subsequent `{mach_type: ...}` presentation change updates every
fixture consistently while preserving its computation. Sampling and traces give substantial evidence, not
an exhaustive or whole-module proof.

Only the selected computational function is translated; static closures, module
initialization, data, GC and linking remain outside SSA. Calls, effects,
floats, heap structures, multi-component results, exception handlers and
static transfers (`Ccatch`/`Cexit`) remain unsupported. In particular,
[the nested boolean-condition boundary](boundaries/boolean_condition/README.md)
is retained with its actual compiler output and explicit diagnostic. Some
source conditionals need more than `Cifthenelse`; coverage is deliberately
stated in terms of actual Cmm forms. Source annotations specialize the comparison
in cases 01/02 to integers; unrestricted polymorphic comparison can emit an
unsupported external call.

Potential source correspondences (the condition, branch results and merge)
are explained here but are not projected from Typedtree onto SSA. No semantic
type enrichment, boolean-value/short-circuit experiment, embedding generation,
or next feature has been implemented. Stop after Experiment 04 for review.
