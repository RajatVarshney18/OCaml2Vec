#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")/../../../.." && pwd)
cd "$(dirname "$0")"
test "$(ocamlopt -version)" = 4.14.2
mkdir -p dumps/compiled/extracted dumps/cmm/raw dumps/validation
ocamlopt -dcmm -dcmm-invariants -c example.ml -o dumps/compiled/example.cmx 2> dumps/cmm/raw/example.txt
(cd "$root" && dune build)
if "$root/_build/default/bin/main.exe" example.ml dumps/compiled/extracted/example camlExample__constant_267 dumps/cmm/raw/extracted.txt > dumps/validation/stdout.txt 2> dumps/validation/diagnostic.txt; then
  echo 'Expected static data reference rejection' >&2; exit 1
fi
diff -u dumps/cmm/raw/example.txt dumps/cmm/raw/extracted.txt
test ! -s dumps/validation/stdout.txt
grep -Fx 'camlExample__constant_267: body: unsupported expression Cconst_symbol' dumps/validation/diagnostic.txt
