# Explicit boundaries

- `static_constant`: a constant payload constructor is emitted as a static data symbol; lowering rejects `Cconst_symbol` as a returned value.
- `float_payload`: boxed floating computation needs `Caddf` and float memory support; lowering rejects it explicitly.

Run `sh ../generate_boundaries.sh`. Each directory saves stock/extracted Cmm and an exact diagnostic, with no partial SSA.
