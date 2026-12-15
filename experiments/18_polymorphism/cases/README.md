# Additional cases

- [01 bool](01_bool/WALKTHROUGH.md) — Use identity at bool and int in one expression.
- [02 const](02_const/WALKTHROUGH.md) — The second argument is ignored at different instantiations.
- [03 swap](03_swap/WALKTHROUGH.md) — Two independent type variables exchange positions.
- [04 option](04_option/WALKTHROUGH.md) — One option eliminator handles immediate and heap payloads.
- [05 lists](05_lists/WALKTHROUGH.md) — The head function handles empty lists, integer elements and pairs.
- [06 record](06_record/WALKTHROUGH.md) — The same accessor loads different payload representations.
- [07 variant](07_variant/WALKTHROUGH.md) — Use a parameterized variant with an empty constructor and a payload.
- [08 map](08_map/WALKTHROUGH.md) — Map changes element representation from integers to pairs and back.
- [09 function](09_function/WALKTHROUGH.md) — Pass a closure and an integer through the same identity.
- [10 let](10_let/WALKTHROUGH.md) — A local let-bound identity is generalized and used twice.
- [11 ref](11_ref/WALKTHROUGH.md) — Allocate separate integer and pair cells through one generic function.
- [12 tree](12_tree/WALKTHROUGH.md) — Recursive traversal uses only the tree shape for two payload types.
- [13 polymorphic field](13_polymorphic_field/WALKTHROUGH.md) — One explicitly polymorphic record field is invoked at two types.
- [14 explicit identity](14_explicit_identity/WALKTHROUGH.md) — An explicitly quantified identity receives an option and an integer.
