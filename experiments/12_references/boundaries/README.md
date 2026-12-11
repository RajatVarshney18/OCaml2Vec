# Reference boundaries

| Source | Actual unsupported Cmm | Why it is separate |
|---|---|---|
| [Promoted local](promoted_local/example.ml) | Clet_mut, with Cassign in its body | Compiler eliminates the heap reference; mutable register state needs separate lowering rules |
| [Pointer assignment](pointer_barrier/example.ml) | Cextcall caml_modify | A GC write barrier must not be replaced with an ordinary store |

Run `../generate_boundaries.sh`. Each folder saves exact stock/extracted Cmm,
empty SSA stdout and a diagnostic in dumps/validation. These valid source
programs are explicit limits of the current heap-backed integer-reference subset.

## Update in Experiment 13

Promoted locals are now supported for acyclic scalar control flow. The old
Clet_mut diagnostic is historical. The generator now saves
[successful SSA](promoted_local/dumps/ssa/example.ssa) and
[status](promoted_local/dumps/validation/results.txt); 25 Cmm/SSA comparisons
cover the original source. Pointer-barrier rejection remains unchanged.
