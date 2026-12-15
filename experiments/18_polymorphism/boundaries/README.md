# Two distinct polymorphism boundaries

[Generic comparison](generic_comparison/example.ml) is valid OCaml. With no
integer constraint, the comparison uses caml_lessthan in [stock Cmm](dumps/stock.txt).
The [translator diagnostic](dumps/diagnostic.txt) rejects Cextcall.

[The value restriction](value_restriction.ml.in) prevents one mutable cell
from holding both integers and booleans at different uses. The integer store
fixes its element type. OCaml [rejects the boolean store](dumps/restricted.txt)
before Cmm exists. The .in suffix keeps this deliberately invalid input out of
normal compilation. Run the parent generate_boundaries.sh to reproduce both.
