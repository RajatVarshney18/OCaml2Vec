# Experiment 09 — separate record cases

The [main example](../example.ml) contains only a point type and its constructor.
Each folder below has an independent source, native harness, Dune target,
generation script, compiler dumps, readable Cmm/Typedtree, SSA and validation log.

| Case | What to observe |
|---|---|
| [01_field_access](01_field_access/README.md) | Field projection: Read p.y using Cadda by 8 bytes and Cload Word_val. The input record is supplied by the harness. |
| [02_record_pattern](02_record_pattern/README.md) | Record destructuring: The record pattern becomes field loads and arithmetic. No record-pattern opcode is needed. |
| [03_functional_update](03_functional_update/README.md) | Functional record update: Read the original fields and allocate a fresh record with an incremented x. The original record must remain unchanged. |
| [04_nested_record](04_nested_record/README.md) | Nested record and boolean field: Allocate the inner point and outer box, preserving the tagged boolean calculation and field order. |
| [05_single_field](05_single_field/README.md) | Boxed one-field record: Allocate a one-field tag-0 block with header 1024. This is the core allocation-rule extension. |
| [06_field_order](06_field_order/README.md) | Source field order versus layout: The source lists y before x, but the compiler stores fields at their declared layout positions. Preserve actual Cmm operand positions. |
| [07_record_branches](07_record_branches/README.md) | Record results from branches: Allocate only in the selected branch, then merge the resulting Val pointer with the existing phi rule. |
| [08_polymorphic_record](08_polymorphic_record/README.md) | Parameterized record type: Instantiate a parameterized record with an integer pair and an integer count. This tests its runtime layout, not semantic type enrichment or arbitrary polymorphic operations. |
| [09_call_and_sharing](09_call_and_sharing/README.md) | Record returned by a call: A non-inlined helper returns one allocated point. Bind its pointer once and preserve the repeated field reads. |
| [10_local_binding](10_local_binding/README.md) | Local immutable record binding: The compiler retains this allocation and both field reads. The translator does not eliminate them. |
| [11_unboxed_record](11_unboxed_record/README.md) | Explicitly unboxed record: With [@@unboxed], this single-field record is represented by its payload. Actual Cmm contains addition only and no allocation. |

Run `./experiments/09_records/generate_cases.sh` to regenerate the suite, or add
`--report-only` to refresh the [combined walkthrough](WALKTHROUGH.md) from saved
artifacts. Three [boundary examples](../boundaries/README.md) show unsupported
mutation, floating-point layout and static data, with actual diagnostics.
