# Additional cases

- [01 apply](01_apply/WALKTHROUGH.md) — Pass a named function through a parameter.
- [02 composition](02_composition/WALKTHROUGH.md) — The returned function captures both callbacks. The inner callback runs first.
- [03 return](03_return/WALKTHROUGH.md) — A returned function remembers an offset.
- [04 multiple](04_multiple/WALKTHROUGH.md) — Two callbacks operate on the same input. Subtraction distinguishes their results.
- [05 choice](05_choice/WALKTHROUGH.md) — The sign of x chooses a callback at runtime.
- [06 anonymous](06_anonymous/WALKTHROUGH.md) — An anonymous callback captures x.
- [07 map](07_map/WALKTHROUGH.md) — Recursive map calls the callback once per element. Empty inputs skip it.
- [08 filter](08_filter/WALKTHROUGH.md) — Test both branches of a callback predicate while rebuilding a list.
- [09 fold left](09_fold_left/WALKTHROUGH.md) — A binary callback updates the accumulator in list order.
- [10 tuple](10_tuple/WALKTHROUGH.md) — Load two function values from a pair and invoke them.
- [11 record](11_record/WALKTHROUGH.md) — Read a function from a record field before calling it.
- [12 list](12_list/WALKTHROUGH.md) — Apply callbacks from a list in sequence.
- [13 partial map](13_partial_map/WALKTHROUGH.md) — A partially applied function becomes the callback passed to map.
- [14 mutation](14_mutation/WALKTHROUGH.md) — Both calls update the same captured reference.
- [15 exception](15_exception/WALKTHROUGH.md) — A callback can exit a protected application by raising Exit.
