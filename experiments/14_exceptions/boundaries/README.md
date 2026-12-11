# Explicit exception boundaries

- [No modeled edge](no_exception_edge/example.ml): retained `try x+y with _ -> y`
  rejects with `Ctrywith has no modeled exceptional edge`. This conservative
  subset does not remove the handler or model asynchronous/runtime failures.
- [Static string payload](static_string_payload/example.ml): `invalid_arg
  "negative"` needs static data objects, so it rejects `Cconst_symbol` outside
  the declared module roots.

Run `../generate_boundaries.sh` from the repository workflow. Each fixture saves
stock/extracted Cmm, the exact diagnostic, and empty SSA stdout under `dumps`.
