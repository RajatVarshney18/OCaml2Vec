# List cases

Each case tests empty, singleton and longer inputs, tagged integer boundaries,
and seeded random contents. Lengths reach 128; recursive evaluation is bounded.

- [01_list_literal](01_list_literal/README.md): Dynamic list literal: two linked allocations
- [02_head_default](02_head_default/README.md): Safe head access with an empty-list default
- [03_tail](03_tail/README.md): Tail access returns the existing tail
- [04_length](04_length/README.md): Recursive length, with no allocation
- [05_sum](05_sum/README.md): Recursive sum and tagged arithmetic
- [06_map](06_map/README.md): Rebuild a list with a direct recursive function
- [07_reverse](07_reverse/README.md): Accumulator-based reversal
- [08_append](08_append/README.md): Append copies its left spine and shares its right list
- [09_filter](09_filter/README.md): Filter: allocation depends on the selected branch
- [10_nested_pattern](10_nested_pattern/README.md): Empty, singleton and two-or-more-element patterns
- [11_exists](11_exists/README.md): Short-circuit search through a list
