# Experiment 08 — separate cases

The main [factorial example](../example.ml) stays small. Each additional folder
contains one focused source, native harness, Dune target, generation script,
compiler dumps, entry SSA, all helper SSA, readable Cmm, validation results and
a walkthrough. Native harness build artifacts live under `dumps/compiled/`.

| Case | Focus | Tested input domain |
|---|---|---|
| [01_tail_recursive](01_tail_recursive/README.md) | Accumulator recursion | 0..100 and 1000 |
| [02_negative_guard](02_negative_guard/README.md) | Guarded recursive match | min_int, min_int+1, -100, -1, and 0..100 |
| [03_mutual_recursion](03_mutual_recursion/README.md) | Mutual recursion | 0..100 and 1000 |
| [04_multiple_recursive_calls](04_multiple_recursive_calls/README.md) | Two recursive calls and an or-pattern | 0..18 |
| [05_sparse_patterns](05_sparse_patterns/README.md) | Sparse and negative integer patterns | 20 explicit edge inputs plus 1000 seeded full-range samples |
| [06_dense_switch](06_dense_switch/README.md) | Dense integer patterns | 20 explicit edge inputs plus 1000 seeded full-range samples |
| [07_guards_and_alias](07_guards_and_alias/README.md) | Or-pattern, alias and ordered guards | 20 explicit edge inputs plus 1000 seeded full-range samples |
| [08_match_in_binding](08_match_in_binding/README.md) | Match result reused in a let binding | 20 explicit edge inputs plus 1000 seeded full-range samples |
| [09_function_syntax](09_function_syntax/README.md) | function syntax | 20 explicit edge inputs plus 1000 seeded full-range samples |
| [10_shared_switch](10_shared_switch/README.md) | Shared switch actions and static exits | 20 explicit edge inputs plus 1000 seeded full-range samples |

Run `./experiments/08_integer_matching_recursion/generate_cases.sh` to regenerate
all cases. The [combined walkthrough](WALKTHROUGH.md) collects their sources,
actual nested Cmm and SSA. All source matches are exhaustive; nonexhaustive
matching can introduce unsupported runtime exception/allocation paths.
