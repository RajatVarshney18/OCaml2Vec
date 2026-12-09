# Reference boundaries

| Source | Actual unsupported Cmm | Why it is separate |
|---|---|---|
| [Promoted local](promoted_local/example.ml) | Clet_mut, with Cassign in its body | Compiler eliminates the heap reference; mutable register state needs separate lowering rules |
| [Pointer assignment](pointer_barrier/example.ml) | Cextcall caml_modify | A GC write barrier must not be replaced with an ordinary store |

Run `../generate_boundaries.sh`. Each folder saves exact stock/extracted Cmm,
empty SSA stdout and a diagnostic in dumps/validation. These valid source
programs are explicit limits of the current heap-backed integer-reference subset.
