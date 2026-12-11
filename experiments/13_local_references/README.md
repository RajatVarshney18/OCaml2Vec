# Experiment 13 — Optimized local references

This milestone fills the promoted-local-reference gap from Experiment 12 before
starting exceptions, as requested. The existing OCaml 4.14.2, non-Flambda, amd64
Linux setup is retained (64-bit words, 63-bit integers). The authoritative project
specification is unchanged. No exceptions, closures, semantic enrichment or
embeddings are implemented here. Scope: scalar Int/Val mutable locals in the
supported acyclic structured control flow; loops remain an explicit boundary.

## Small main example

[example.ml](example.ml):

```ocaml
let compute x y =
  let r = ref x in
  r := !r + y;
  !r
```

The compiler sees that the reference does not escape and removes its heap cell.
The actual readable Cmm is:

```ocaml
Clet_mut (r/271, int,
  Cvar x/269,
  Csequence (
    Cassign (r/271,
      Cop (Caddi,
        [Cop (Caddi,
           [Cvar r/271; Cvar y/270],
           dbg);
         Cconst_int (-1, dbg)],
        dbg)),
    Cvar r/271))
```

Read it as: initialize mutable local r with x, compute tagged x+y, assign the
result to r, then read r. There is no Calloc, Cload or Cstore in this body.
We must translate what Cmm actually contains rather than rebuild a heap cell.

Actual SSA:

```text
define @camlExample__compute_267(%x_269 {mach_type: val}, %y_270 {mach_type: val}) -> {mach_type: int} {
entry:
    %t0 {mach_type: int} = Caddi %x_269, %y_270
    %t1 {mach_type: int} = Caddi %t0, -1
    ret %t1
}
```

The compiler performs reference elimination; our translator performs SSA value
tracking. We do not introduce a second optimization pass that guesses whether
source references should be on the heap.

## The translation rules, simply

1. **Clet_mut starts a mutable binding.** Lower its initializer before installing
   the new binding. Map the original Backend_var identity to the resulting SSA
   operand and actual machine type, in a table separate from immutable bindings.
   The body can update that mapping. Remove only this binding on leaving scope;
   changes to outer mutable bindings must survive.
2. **Cassign updates the mapping.** Lower the RHS using the current state, then
   replace the local's current operand. No assignment opcode, move, heap store,
   or fictitious unit temporary is emitted. Cassign is void and is accepted only
   in effect context. Assignments to immutable or out-of-scope identities fail.
3. **Cvar reads the current operand.** An earlier immutable binding such as
   `let old = !r` retains its old SSA operand when r changes later.
4. **Branches snapshot state.** Lower the condition first, then start both arms
   with the state after that condition. Save each actual returning predecessor's
   state. At the merge, reuse a value if all incoming operand/type pairs agree;
   otherwise emit one phi for that mutable binding. A path without assignment
   contributes the old value. Nonreturning paths contribute no merge edge.
5. **Switches and static handlers merge the same way.** Discarded switches still
   have mutable-state effects. Cexit captures state before scope unwinding, and
   the handler merges only identities visible at its lexical scope. Handler
   arguments keep their existing independent phis. Both value and discarded
   Ccatch forms are supported for a single nonrecursive handler.
6. **Evaluation order is unchanged.** RHSs, condition effects, initializers and
   operation/call arguments retain actual Cmm order, including right-to-left
   argument evaluation. Heap effects remain ordered instructions as before.

Mutable-state phis precede any instructions and use the enclosing join's
path/debug metadata. Clet_mut children use definition/body paths 0/1; Cassign's
RHS is child 0. All computational opcodes, attributes, literals and debug paths
remain those of the original Cop nodes. This adds no computational opcode.

## A branch needs a phi

Case 03:

```ocaml
let compute x y =
  let r = ref x in
  (if y > 0 then r := x + y);
  !r
```

Its actual SSA is:

```text
entry:
    %t0 {mach_type: int} = Ccmpi [predicate=Cgt] %y_270, 1
    condbr %t0, b1, b2
b1:
    %t1 {mach_type: int} = Caddi %x_269, %y_270
    %t2 {mach_type: int} = Caddi %t1, -1
    br b3
b2:
    br b3
b3:
    %t3 {mach_type: val} = phi [b1: %t2], [b2: %x_269]
    ret %t3
```

The then edge supplies the new r; the else edge supplies the old x. The phi
selects the operand corresponding to the edge actually taken. Every temporary
still has only one definition.

The local's declared Cmm machine type is Int, but its initial operand x is a
Val parameter in this actual compiler output. We retain operand machine types
without inventing conversions. Int/Val incoming values use Cmm.lub_component,
so the phi above has Val. These are machine annotations, not source int/ref types.
The supported declared local types are scalar Int and Val; Addr, Float, void and
multi-component local declarations are rejected. Actual assigned values must
also be scalar Int/Val.

## Cases and code organization

[Sixteen separate cases](cases/README.md) cover immutable snapshots, two-sided and
one-sided updates, nested branches, multiple locals, shadowing, branching RHSs,
operand evaluation order, a discarded switch, short-circuit static exits,
initializer effects, direct calls, condition effects, identical incoming values,
discarded inner scopes, and composition with existing heap effects.

The last case retains one heap reference returned by make, while promoting a
second local reference. Its local phi feeds a real Cstore to the heap cell. All
other selected fixtures are fully promoted and have no heap operations.

The lowering state is per function. Persistent edge snapshots are keyed by
predecessor labels; merges project them onto the currently visible mutable
identities. This keeps structured lowering simple and avoids global dominance-
frontier reconstruction. It is not a minimal/pruned SSA pass: a mutable-state
phi can be emitted even if that state is overwritten later. The existing SSA
validator checks dominance, definitions, predecessor coverage and machine joins.

The independent Cmm evaluator represents mutable locals with actual test-time
cells. The SSA evaluator remains the normal immutable-definition/phi evaluator;
it does not simulate mutable locals. Test heap support is used only by the mixed
case. Human-readable Cmm printers now display Clet_mut types and Cassign RHSs.

## Validation and saved artifacts

**18,700 native/Cmm/SSA comparisons passed**: 17 examples × 1,100 boundary/seeded
random pairs, including min_int/max_int and tagged arithmetic wraparound.
Checks cover native results, operation/branch traces, exact Cop attributes,
literal kinds, debug/path mapping, absence of heap operations in fully promoted
fixtures, and allocation/final-heap agreement in the mixed case.

A separate synthetic Cmm suite adds 20 interpreter comparisons for effect-only
handlers, multiple exit states, handler arguments, scope unwinding, exits to
outer handlers and immutable snapshots. Ten negative checks reject invalid
binding scopes, duplicate identities, unsupported local types, address values,
and assignment in scalar context. These are explicitly synthetic checks, not
claimed compiler dumps. The old promoted-local boundary adds 25 Cmm/SSA checks.

The project total is **145,554 native comparisons**. Dune build/runtest pass.
All **204 earlier saved SSA files**, including aliases and the previously
promoted record fixture, remain byte-identical when freshly lowered. The newly
promoted Experiment 12 local-reference fixture is excluded from that count.

Stock ocamlopt Cmm and structured extraction match. Every supported source has
independently regenerated SSA, full compiler artifacts, .cmt and readable Cmm
under dumps/cmm/pretty. Native harness build artifacts stay in dumps/compiled.

- [Main walkthrough](WALKTHROUGH.md)
- [Combined case walkthrough](cases/WALKTHROUGH.md)
- [Main validation log](dumps/validation/results.txt)
- [Boundary example](boundaries/README.md)

## Limits and next step

A while loop emits recursive Ccatch and needs loop-carried state phis/backedges.
It remains explicitly rejected; this milestone handles acyclic local updates,
not all imperative control flow. Pointer write barriers, floating operations,
multiple/recursive static handlers and unsupported runtime effects remain outside
the tested subset. Original source polymorphism is not semantically enriched.

Existing Ccatch/Cexit are local control transfers, not runtime exceptions.
Craise/Ctrywith support is the next requested milestone and has not been started.
Stop here for review before implementing exceptions.

## Reproduce

```sh
dune build
./experiments/13_local_references/generate_ir.sh
./experiments/13_local_references/generate_cases.sh
./experiments/13_local_references/generate_boundaries.sh
./experiments/12_references/generate_boundaries.sh
dune runtest
```

Pinned source grounding is recorded in
[compiler_sources.md](../../docs/compiler_sources.md): lambda/simplif.ml
eliminate_ref, cmm.mli Clet_mut/Cassign, and selectgen.ml mutable-register binding,
assignment and operand-order rules. No compiler modifications were made.
