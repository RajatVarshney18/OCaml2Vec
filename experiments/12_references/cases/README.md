# Integer reference cases

- [01_create](01_create/README.md): Allocate and return a reference
- [02_read](02_read/README.md): Read without mutation
- [03_unit_result](03_unit_result/README.md): Assignment returns source unit after a void store
- [04_alias](04_alias/README.md): Two names share one cell
- [05_sequence](05_sequence/README.md): Ordered updates and distinct reads
- [06_branch](06_branch/README.md): Conditional effect with an empty else branch
- [07_operand_effects](07_operand_effects/README.md): Effects inside arithmetic operands
- [08_call](08_call/README.md): A direct call mutates the shared cell
- [09_fresh_escape](09_fresh_escape/README.md): Heap-backed local reference returned to the caller
- [10_swap](10_swap/README.md): Swap with distinct and aliased arguments
- [11_selected_ref](11_selected_ref/README.md): A phi selects which cell is updated
