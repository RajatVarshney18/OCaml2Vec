# Exception cases

Every folder contains a small `example.ml`, a native harness, a generator, and actual dumps.

| Case | Read the source | Actual lowering |
|---|---|---|
| 01 multiple handlers | [example](01_multiple_handlers/example.ml) | [Cmm → SSA](01_multiple_handlers/WALKTHROUGH.md) |
| 02 payload | [example](02_payload/example.ml) | [Cmm → SSA](02_payload/WALKTHROUGH.md) |
| 03 nested | [example](03_nested/example.ml) | [Cmm → SSA](03_nested/WALKTHROUGH.md) |
| 04 reraise | [example](04_reraise/example.ml) | [Cmm → SSA](04_reraise/WALKTHROUGH.md) |
| 05 unmatched | [example](05_unmatched/example.ml) | [Cmm → SSA](05_unmatched/WALKTHROUGH.md) |
| 06 call | [example](06_call/example.ml) | [Cmm → SSA](06_call/WALKTHROUGH.md) |
| 07 always raise | [example](07_always_raise/example.ml) | [Cmm → SSA](07_always_raise/WALKTHROUGH.md) |
| 08 local state | [example](08_local_state/example.ml) | [Cmm → SSA](08_local_state/WALKTHROUGH.md) |
| 09 call argument state | [example](09_call_argument_state/example.ml) | [Cmm → SSA](09_call_argument_state/WALKTHROUGH.md) |
| 10 heap state | [example](10_heap_state/example.ml) | [Cmm → SSA](10_heap_state/WALKTHROUGH.md) |
| 11 effect only | [example](11_effect_only/example.ml) | [Cmm → SSA](11_effect_only/WALKTHROUGH.md) |
| 12 guard | [example](12_guard/example.ml) | [Cmm → SSA](12_guard/WALKTHROUGH.md) |
| 13 notrace | [example](13_notrace/example.ml) | [Cmm → SSA](13_notrace/WALKTHROUGH.md) |
| 14 recursive call | [example](14_recursive_call/example.ml) | [Cmm → SSA](14_recursive_call/WALKTHROUGH.md) |
| 15 payload propagation | [example](15_payload_propagation/example.ml) | [Cmm → SSA](15_payload_propagation/WALKTHROUGH.md) |
| 16 abandoned operand | [example](16_abandoned_operand/example.ml) | [Cmm → SSA](16_abandoned_operand/WALKTHROUGH.md) |
| 17 custom constant | [example](17_custom_constant/example.ml) | [Cmm → SSA](17_custom_constant/WALKTHROUGH.md) |
| 18 handler raises | [example](18_handler_raises/example.ml) | [Cmm → SSA](18_handler_raises/WALKTHROUGH.md) |
| 19 payload evaluation | [example](19_payload_evaluation/example.ml) | [Cmm → SSA](19_payload_evaluation/WALKTHROUGH.md) |
