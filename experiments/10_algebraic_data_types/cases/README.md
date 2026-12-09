# Ordinary variant cases

- [01_constant_constructors](01_constant_constructors/README.md): Immediate constructors, no allocation
- [02_block_tags](02_block_tags/README.md): Nonzero block tags and multiple fields
- [03_mixed_match](03_mixed_match/README.md): Immediate/block discrimination, header tag switch and payload reads
- [04_option](04_option/README.md): Option: immediate None and tag-zero Some
- [05_result](05_result/README.md): Result: distinguish two payload constructor tags
- [06_nested_payload](06_nested_payload/README.md): Nested constructor allocations
- [07_guard_and_or_pattern](07_guard_and_or_pattern/README.md): Guard fallthrough and shared payload patterns
- [08_inline_record](08_inline_record/README.md): Inline-record payload fields are in the constructor block
- [09_unboxed_variant](09_unboxed_variant/README.md): Explicit unboxed variant has no block
