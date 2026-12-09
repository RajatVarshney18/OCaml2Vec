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

## Update in Experiment 12

The mutable integer assignment is now supported by the Cstore Assignment rule.
Its original diagnostic above is historical evidence from Experiment 09; the
current generator saves [successful SSA](mutable_assignment/dumps/ssa/example.ssa)
and [status](mutable_assignment/dumps/validation/results.txt). Dune tests check
five boundary values against Cmm and SSA heaps. The other two boundaries remain
rejected. This does not add pointer write barriers or floating stores.
