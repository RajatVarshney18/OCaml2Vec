# Loop boundary

[while_loop/example.ml](while_loop/example.ml) is a valid finite loop over local
references. The compiler emits recursive Ccatch. This requires loop-carried SSA
phis and is outside the current acyclic mutable-local lowering.

The generator saves actual stock/extracted Cmm, an empty SSA stdout file and the
exact diagnostic in [validation](while_loop/dumps/validation/diagnostic.txt).
This is not a runtime exception boundary and does not start exception support.
