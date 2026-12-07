# Explicit record boundaries

These valid OCaml sources expose features beyond the current tested record subset.
Run `./experiments/09_records/generate_boundaries.sh`; `dune runtest` also checks
the three exact diagnostic categories and stock/extracted Cmm equality.

| Source | Observed unsupported form | Saved evidence |
|---|---|---|
| [Mutable assignment](mutable_assignment/example.ml) | Cstore | [Cmm](mutable_assignment/dumps/cmm/raw/example.txt), [diagnostic](mutable_assignment/dumps/validation/diagnostic.txt) |
| [Float-only record](float_record/example.ml) | Cload with a floating-point chunk | [Cmm](float_record/dumps/cmm/raw/example.txt), [diagnostic](float_record/dumps/validation/diagnostic.txt) |
| [Constant record](static_constant/example.ml) | Cconst_symbol referring to static data | [Cmm](static_constant/dumps/cmm/raw/example.txt), [diagnostic](static_constant/dumps/validation/diagnostic.txt) |

No successful SSA is fabricated for these examples. Mutable declaration/read
support cannot be classified from the source keyword alone: lowering follows the
actual Cmm. The mutation operation in this fixture is what remains unsupported.
Likewise, the floating record requires a distinct representation and floating
operations; it must not be treated as the tested ordinary tag-0 value-field layout.
