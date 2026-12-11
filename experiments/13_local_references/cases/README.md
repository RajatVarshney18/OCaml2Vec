# Optimized local reference cases

- [01_snapshot](01_snapshot/README.md): Immutable snapshot survives later assignments
- [02_both_branches](02_both_branches/README.md): Both branches assign different values
- [03_one_branch](03_one_branch/README.md): The unchanged path contributes its old value
- [04_nested](04_nested/README.md): Nested branch merges
- [05_two_locals](05_two_locals/README.md): Merge two mutable locals independently
- [06_shadow](06_shadow/README.md): Lexical shadowing uses original compiler identities
- [07_rhs_branch](07_rhs_branch/README.md): Assignment receives a value-producing conditional
- [08_operand_order](08_operand_order/README.md): Operand effects and captured values preserve evaluation order
- [09_switch](09_switch/README.md): Discarded switch arms carry updated local state
- [10_short_circuit](10_short_circuit/README.md): Short-circuit static exits preserve mutable state
- [11_initializer](11_initializer/README.md): Initializer effects persist in the outer mutable local
- [12_call](12_call/README.md): A direct call supplies the next local value

- [13_condition_effect](13_condition_effect/README.md): Mutation in the condition is visible on both edges

- [14_same_value](14_same_value/README.md): Equal incoming values can reuse an operand

- [15_inner_scope_effect](15_inner_scope_effect/README.md): Discarded inner scope retains updates to outer locals

- [16_mixed_heap](16_mixed_heap/README.md): promoted local updates followed by a heap store
