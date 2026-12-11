# Explicit list boundaries

- [Static list](static_constant/example.ml): `[1; 2]` is emitted as a static data
  symbol. Returned `Cconst_symbol` values remain unsupported; we do not invent
  dynamic allocations to replace the compiler's static object.
- [Partial match](nonexhaustive_match/example.ml): missing `[]` requires a
  `Match_failure` exception path. Experiment 14 supports `Craise`, but the static location payload still rejects `Cconst_symbol`. Warning 8 is
  suppressed only in this deliberate negative fixture, allowing it to compile
  for inspection; the lowering rejection is still required.

Run `../generate_boundaries.sh`. Each folder contains stock/extracted Cmm and
`dumps/validation/diagnostic.txt`, with empty SSA stdout. These are explicit
limits, not successfully translated list cases. Standard-library callees also
need resolution: our positive cases use local direct recursive helpers, not
unresolved List.map/List.fold_left calls or higher-order function arguments.
