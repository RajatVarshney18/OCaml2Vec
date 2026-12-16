# Additional cases

- [01 for](01_for/WALKTHROUGH.md) — The inclusive upper bound permits zero iterations when the start exceeds it.
- [02 down](02_down/WALKTHROUGH.md) — A descending loop decrements the tagged counter.
- [03 branch](03_branch/WALKTHROUGH.md) — Only one branch updates the accumulator. The branch join feeds the loop header.
- [04 nested](04_nested/WALKTHROUGH.md) — The inner loop restarts for each outer iteration.
- [05 swap](05_swap/WALKTHROUGH.md) — Simultaneous phi reads preserve two rotating values.
- [06 array](06_array/WALKTHROUGH.md) — A loop reads and writes checked array slots.
- [07 early exit](07_early_exit/WALKTHROUGH.md) — A raised exception leaves the loop with the current accumulator.
- [08 old boundary](08_old_boundary/WALKTHROUGH.md) — The original optimized-reference loop is now a positive regression.
- [09 widen](09_widen/WALKTHROUGH.md) — An integer literal is replaced by a parameter on the back edge.
- [10 extreme](10_extreme/WALKTHROUGH.md) — The final iteration at max_int must terminate despite tagged increment wraparound.
