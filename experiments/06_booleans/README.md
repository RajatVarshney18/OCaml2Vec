# Experiment 06 — Booleans and short circuiting

This milestone uses the existing **OCaml 4.14.2, non-Flambda, amd64** compiler.
It adds boolean values and short-circuit evaluation, staying within the existing
scalar arithmetic/direct-call subset. No source semantic types or embeddings
are generated. The authoritative project specification remains unchanged.

## Reproduce

```sh
dune build
./experiments/06_booleans/generate_ir.sh
dune runtest
```

The script generates compiler environment details, parse/typed trees, Lambda,
Clambda, stock Cmm, Linear, assembly and `.cmt`. Structured extraction matches
the full stock Cmm dump; each selected function has independently repeated SSA
and a compact nested Cmm file. The Dune library supports editing `example.ml`.

Read [example.ml](example.ml), the [complete walkthrough](WALKTHROUGH.md), and
[validation results](dumps/validation/results.txt). Static closures, module
initialization and data remain outside the translated functions.

## Cases

| Functions | Coverage |
|---|---|
| `conjunction`, `disjunction` | Boolean `&&`, `||`, including every input combination |
| `negate`, `choose` | `not`, boolean condition and boolean-valued branches |
| `nested` | `(a && b) || c`; nested static handlers; all eight combinations |
| `bound` | A short-circuit result bound once and reused by `not` |
| `equal`, `unequal`, `less`, `less_equal`, `greater`, `greater_equal` | All six integer comparisons returned as boolean values |
| `positive` | Non-inlined helper returning a boolean |
| `and_call`, `or_call` | RHS helper call executed only when required |
| `compare_and`, `compare_or` | Comparisons combined using short circuiting |
| `constant_false`, `constant_true` | Compiler-folded conditions; no invented branch |
| `boolean_condition` | The former Experiment 04 nested-condition boundary, now supported |

Twenty functions are translated. Input types of integer comparisons are explicit
in the source to avoid unsupported polymorphic comparison calls. The helper's
`[@inline never]` keeps an actual call visible for short-circuit validation.

## Two different boolean representations

An OCaml boolean value is tagged: **false = 1, true = 3**. A Cmm comparison
`Ccmpi` produces an untagged condition: **false = 0, true = 1**.

For `x < y` returned as a value, actual Cmm first compares the tagged integers,
then converts the raw result to a tagged boolean using `Clsl` and `Caddi`:

```text
define @camlExample__less_300(%x_302 {mach_type: val}, %y_303 {mach_type: val}) -> {mach_type: int} {
entry:
    %t0 {mach_type: int} = Ccmpi [predicate=Clt] %x_302, %y_303
    %t1 {mach_type: int} = Clsl %t0, 1
    %t2 {mach_type: int} = Caddi %t1, 1
    ret %t2
}
```

The conversion is `(raw << 1) + 1`. We preserve it exactly. `Clsl` is the original
Cmm logical-left-shift constructor, not a renamed LLVM opcode. The current subset
requires a literal shift count in 0..63. A left shift retains the low 64 bits.

For `not a`, the compiler uses `4 - a`: 4−1 = 3 and 4−3 = 1.

```text
define @camlExample__negate_275(%a_277 {mach_type: val}) -> {mach_type: int} {
entry:
    %t0 {mach_type: int} = Csubi 4, %a_277
    ret %t0
}
```

Thus `Csubi` is the second new computational opcode. It performs machine-word
subtraction modulo 2^64. Neither operation attaches a semantic `bool` type:
its result still prints `{mach_type: int}` according to Cmm.

When branching on a boolean parameter, the compiler emits `Ccmpi Cne a 1`.
Testing the tagged parameter directly for nonzero would be wrong: both false
and true are nonzero. The existing SSA `condbr` retains raw zero/nonzero semantics;
we preserve the compiler's explicit comparison to false.

## Short circuiting requires static exits

For `let conjunction a b = a && b`, the stock Cmm is essentially:

```text
Ccatch (Nonrecursive, [(id, [], Cconst_int (1, dbg), dbg)],
  Cifthenelse (
    Cop (Ccmpi Cne, [Cvar a; Cconst_int (1, dbg)], dbg),
    dbg, Cvar b,
    dbg, Cexit (id, []),
    dbg))
```

`id` abbreviates the compiler's actual static-handler identity. This is an
explanation of the structure; the exact IDs and debug-abbreviated constructor
trees are in the walkthrough. A static exit is a compiler-generated jump,
not an OCaml runtime exception.

New lowering rules:

1. `Ccatch (Nonrecursive, [(id, [], handler, dbg)], body)` allocates a handler
   block and associates it with the original identity while lowering `body`.
   The handler sees the lexical environment at the catch, not locals created
   inside its body. Nested catches can exit to an enclosing handler.
2. `Cexit (id, [])` terminates the current block with `br handler`. It has
   **no result and no fallthrough**. A local lowering control signal propagates
   this fact through bindings, sequences and operation operands.
3. Conditional arms are lowered independently. Only arms that actually return
   a value jump to their merge. With two returning arms, emit a phi as before;
   with one, reuse that operand; with none, remove the untouched reserved merge
   and propagate no-fallthrough. Discarded arms follow the same control rule
   without creating values or phis.
4. The catch joins the ordinary body result and handler result, considering only
   paths that return. Joined machine types use the existing compiler lattice:
   Int/Val → Val. A zero-result path is not represented by a fictitious constant.
5. The existing CFG validator checks targets, reachability, dominance, actual
   phi predecessors and machine types. No new structural opcode is necessary:
   `br`, `condbr`, `phi` and `ret` already express this control flow.

Actual conjunction SSA:

```text
define @camlExample__conjunction_267(%a_269 {mach_type: val}, %b_270 {mach_type: val}) -> {mach_type: val} {
entry:
    %t0 {mach_type: int} = Ccmpi [predicate=Cne] %a_269, 1
    condbr %t0, b2, b3
b1:
    br b5
b2:
    br b4
b3:
    br b1
b4:
    br b5
b5:
    %t1 {mach_type: val} = phi [b4: %b_270], [b1: 1]
    ret %t1
}
```

Here `b1` is the false handler. When `a` is true, the normal path supplies `b`;
when false, the handler supplies 1. The catch merge selects the arriving result.
The simple translator retains intermediate jump blocks rather than optimizing
them away. Blocks print in allocation order; removed empty merges can leave
label-number gaps. Control follows the explicit edges, not printed order.

`a && positive x` uses the same structure, but the true path contains `Capply`.
For false `a`, no call executes. Conversely, `a || positive x` calls the helper
only when `a` is false. We do not replace either operator with eager bitwise
operations, and add no source-named `and`, `or` or `not` opcode.

## Traceability, validation and limits

New child-path convention: supported `Ccatch` body = child 0, handler = child 1.
Operations retain original payloads, debug information and paths; `Cexit` IDs
are resolved lexically to CFG targets. The original IDs remain inspectable in
Cmm. The handler block and catch phi preserve handler debug information.

The suite passes **14,980 native/Cmm/SSA comparisons**, including all boolean-only
truth-table combinations, integer boundary inputs and seeded random samples.
Operation and branch traces match between the Cmm interpreter (static exits
modeled independently by interpreter exceptions) and the SSA CFG interpreter.
Every retained conditional edge is exercised. Call counts explicitly prove
that short-circuit RHS calls execute exactly when required. Static checks cover
every original operation's payload, debug information and path. Eight rejection
checks and four left-shift boundary checks also pass.

Earlier tests pass, bringing total native comparisons to **57,680**. All 39
earlier primary SSA files remain byte-identical when newly lowered. The former
Experiment 04 boundary additionally passes 25 Cmm/SSA checks and is saved with
its newly generated SSA. This extends the earlier limitation rather than changing
the source example to avoid it.

The static-handler subset deliberately supports one nonrecursive, argument-free
handler per catch (nesting is supported), plus empty handler lists. Recursive,
parameterized, multiple and unreferenced handlers fail explicitly; exit arguments
and unknown targets fail too. General loops, runtime exceptions, side effects,
void-result calls, floats, polymorphic comparisons and heap structures remain
unsupported. This is not complete support for every boolean-containing OCaml
program. Native sampling is not an exhaustive machine-word or whole-module proof.

Stop after Experiment 06 for review; tuples are the next roadmap feature.
