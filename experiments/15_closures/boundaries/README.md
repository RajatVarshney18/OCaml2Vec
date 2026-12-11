# Closure boundaries

- [Multi-argument closure](multi_argument/example.ml) requires a curry entry and
  the arity-2 closure layout. Its maker rejects the unrecognized curry symbol.
- [Mutual recursion](mutual_recursion/example.ml) requires a shared closure group
  with infix headers and a later environment start. Its maker rejects the layout.

Both are valid OCaml programs. `generate_boundaries.sh` saves stock/extracted Cmm,
empty SSA stdout and the exact diagnostic under each folder's dumps/validation.
These failures delimit this unary-closure milestone; they are not compiler errors.
