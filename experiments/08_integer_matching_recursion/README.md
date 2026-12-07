# Experiment 08 — Integer pattern matching and recursion

This milestone follows the researcher's revised order after tuples. It does
not implement records or algebraic data types from the original roadmap slots.
The authoritative specification is unchanged. Compiler: existing **OCaml 4.14.2,
non-Flambda, amd64**, with Dune 3.24.2.

## One simple main example

```ocaml
let rec factorial n =
  match n with
  | 0 -> 1
  | n -> n * factorial (n - 1)
```

`example.ml` contains only factorial. The [ten additional cases](cases/README.md)
live in separate folders, each with its own source and artifacts. This example
is intended for nonnegative inputs. Tests use 0..25, including source-int
multiplication overflow; negative inputs are not evaluated. The guarded case
shows a terminating rule for nonpositive inputs.

## Reproduce and inspect

```sh
dune build
./experiments/08_integer_matching_recursion/generate_ir.sh
./experiments/08_integer_matching_recursion/generate_cases.sh
dune runtest
```

The common `tools/generate_matching_ir.sh` produces actual parse/typed trees,
Lambda, Clambda, Cmm, Linear, assembly and `.cmt`. It validates all selected
function bodies as a closed call group, compares extracted Cmm to the entire
stock compiler dump, and verifies each SSA file in a second process.
Native harness compilation explicitly puts `.cmi`, `.cmx` and `.o` files under
`dumps/compiled/`, alongside the executable, rather than beside source files.

- [Main compact Cmm](dumps/cmm/pretty/example_expression.txt)
- [Main SSA](dumps/ssa/example.ssa)
- [Main walkthrough](WALKTHROUGH.md)
- [Main validation](dumps/validation/results.txt)
- [Combined edge-case walkthrough](cases/WALKTHROUGH.md)

## Actual factorial computation

The compiler turns the zero pattern into a comparison with tagged zero, **1**.
The base case returns tagged one, **3**. The recursive case calls the original
factorial symbol with `n - 2`, which is tagged source `n - 1`, then performs the
existing tagged multiplication sequence.

```text
define @camlExample__factorial_267(%n_268 {mach_type: val}) -> {mach_type: int} {
entry:
    %t0 {mach_type: int} = Ccmpi [predicate=Cne] %n_268, 1
    condbr %t0, b1, b2
b1:
    %t1 {mach_type: int} = Caddi %n_268, -2
    %t2 {mach_type: val} = Capply @camlExample__factorial_267, %t1
    %t3 {mach_type: int} = Casr %t2, 1
    %t4 {mach_type: int} = Caddi %n_268, -1
    %t5 {mach_type: int} = Cmuli %t4, %t3
    %t6 {mach_type: int} = Caddi %t5, 1
    br b3
b2:
    br b3
b3:
    %t7 {mach_type: int} = phi [b1: %t6], [b2: 3]
    ret %t7
}
```

For source `factorial 3`, the call chain uses source values 3, 2, 1, 0 and returns
1, 1, 2, 6. Their machine representations are preserved by Cmm's arithmetic.
The recursive call has machine result Val, while the multiplication has Int;
the translator retains both descriptions without an invented cast or semantic
annotation. Machine types are printed once as `{mach_type: ...}`.

## New rules and generalizations

### Recursive calls reuse Capply

A self-recursive call is still `Cop (Capply result_type, symbol :: arguments, dbg)`.
Mutual recursion uses two original symbols referring to one another. There is
no computational `rec` opcode, no inlining/unrolling, and no artificial loop.
The lowering is unchanged for these calls. The test evaluators resolve the full
function group and create a fresh parameter environment and temporary table for
each invocation. They compare complete executed operation traces as well as results.

New `Ssa_program.check_closed` registers every selected definition first, checks
unique symbols, then resolves each direct call and checks its machine argument
count. Cyclic references are therefore allowed. This is an optional group-level
check used by the new generation/tests; the single-function CLI remains available.
It is not a full ABI/type-compatibility checker: the Capply result payload need
not equal the machine type inferred from the callee's final arithmetic operation.
No source signature is inferred from that mismatch.

Tail recursion is represented using the same Capply and return/control-flow rules.
This research SSA does not yet encode a tail-call guarantee or implement a
constant-stack backend/interpreter. The accumulator case checks values and call
flow, not constant-space execution. Interpreter call budgets prevent accidental
unbounded test execution; they do not alter the emitted SSA.

### Unsigned comparison: Ccmpa

Dense and grouped integer patterns can use `Ccmpa`, whose original constructor
must not be replaced by Ccmpi. `Ccmpa` compares machine words **unsigned**, while
Ccmpi compares them signed; both return raw 0/1 of machine type Int. The original
predicate remains an attribute (`[predicate=Clt]`, etc.).

In the dense 0..4 case, Cmm tests unsigned `9 < tagged_n`. That single check
rejects values above 4 and negative source integers: a negative tagged word is
large when read unsigned. Replacing it with a signed comparison could send a
negative selector into a switch table. Native tests include min_int/max_int,
negative values and all table entries.

### Indexed control flow: Cswitch

The original form is `Cswitch (selector, index, cases, dbg)`. `index` maps selector
positions to entries in the cases array. It is not necessarily an identity map.

1. Lower the selector once; require machine Int.
2. Allocate one block per distinct case-array entry, retaining its debug info.
3. Emit structural `switch` with `targets[k] = block_of_case[index[k]]`.
4. Lower each case once. Only its actual returning exit jumps to the merge;
   static exits continue to their existing Ccatch handlers.
5. Join returning results using the existing generalized phi/machine-type rules.
   Repeated switch destinations do not duplicate case computations or phi edges.

For shared actions, an actual table is:

```text
switch %t2 [0: b6, 1: b7, 2: b6, 3: b7, 4: b8, 5: b9]
```

Cmm Cswitch has no default arm. The surrounding compiler decision tree handles
out-of-range inputs. We preserve it rather than invent a fallback or modulo
indexing. The interpreter rejects an out-of-range selector. The validator
checks selector type, nonempty targets, valid labels, reachability, dominance
and exact phi predecessors; it does not prove the preceding range check.
Empty/malformed input tables and unreferenced case-array entries are rejected.
The implemented switch cases produce scalar values or static exits; arbitrary
void-producing switches remain outside the validated subset.

Trace paths use child 0 for the selector and child N+1 for case-array entry N.
The switch record retains the original debug/path; case blocks retain case debug.
The printers show nested Cswitch and both comparison constructors. The human-only
Typedtree inspector now handles integer constants, aliases, or-patterns, match
cases, guards and function syntax; this is not semantic enrichment.

## Validation

All eleven generation workflows, `dune build`, and `dune runtest` passed.
**6,474 new native/Cmm/SSA comparisons** cover bounded terminating recursion,
mutual calls, multiple recursive calls, six full-range matching suites, integer
boundaries and seeded random samples. Static checks cover every operation's
opcode/debug/path, switch table shape and destination-sharing relation. Runtime
checks compare recursive frame counts and operation traces. Negative checks
reject duplicate/unresolved symbols, wrong call arity, malformed Cmm tables,
empty or dangling SSA switch targets and a Val selector.

All 71 earlier primary SSA files remain byte-identical when newly lowered.
Total native comparisons across milestones: **76,254**. Sampling is not a proof
for every input or recursion depth. The factorial and Fibonacci-like cases are
intentionally tested only in their terminating nonnegative domains; the negative
guard case includes min_int. Arithmetic uses target-width modular semantics.

## Limits and stopping point

No nonexhaustive-match exception handling, recursive closures with captured
environments, indirect calls, general static-handler extensions, algebraic data
type/list patterns, runtime exceptions or tail-call backend is implemented.
Static closures and module initialization remain omitted from selected SSA.
No semantic type enrichment or embeddings were added. Stop here for researcher
review before proceeding to another feature.
