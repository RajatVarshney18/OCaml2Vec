# Additional cases

- [01 read](01_read/WALKTHROUGH.md) — Both negative and too-large indices fail before loading.
- [02 write](02_write/WALKTHROUGH.md) — The store is the first checked operation. Read both slots to observe which one changed.
- [03 length](03_length/WALKTHROUGH.md) — Read the header of one of two arrays and restore the tagged length.
- [04 alias](04_alias/WALKTHROUGH.md) — Both names point to the same array.
- [05 index ref](05_index_ref/WALKTHROUGH.md) — Increment the index between two accesses.
- [06 catch](06_catch/WALKTHROUGH.md) — A failed bounds check enters a local handler. A failed store must leave the first slot unchanged.
- [07 swap](07_swap/WALKTHROUGH.md) — Read and exchange two distinct slots selected by the low bit.
- [08 call](08_call/WALKTHROUGH.md) — Array updates in a helper are visible after the call.
