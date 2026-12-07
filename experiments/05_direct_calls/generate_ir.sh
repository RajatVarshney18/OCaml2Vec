#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")/../.." && pwd)
cd "$(dirname "$0")"
test "$(ocamlopt -version)" = 4.14.2
mkdir -p dumps/compiled/extracted dumps/cmm/raw dumps/cmm/pretty dumps/ssa dumps/validation dumps/environment dumps/typedtree dumps/lambda dumps/clambda dumps/linear dumps/assembly dumps/parsetree
ocamlopt -config > dumps/environment/config.txt
ocamlopt -version > dumps/environment/version.txt
ocamlc -i example.ml > dumps/typedtree/inferred.txt
for pair in 'dparsetree parsetree' 'dtypedtree typedtree' 'dlambda lambda' 'dclambda clambda' 'dlinear linear'; do
  set -- $pair
  ocamlopt -"$1" -c example.ml -o dumps/compiled/example.cmx 2> "dumps/$2/example.txt"
done
ocamlopt -bin-annot -S -dcmm -dcmm-invariants -c example.ml -o dumps/compiled/example.cmx 2> dumps/cmm/raw/example.txt
cp dumps/compiled/example.s dumps/assembly/example.s
ocamlopt -I dumps/compiled dumps/compiled/example.cmx native_harness.ml -o dumps/compiled/native
(cd "$root" && dune build)
"$root/_build/default/tests/test_calls.exe" > dumps/validation/results.txt
for file in dumps/ssa/*.ssa; do
  symbol=$(basename "$file" .ssa)
  "$root/_build/default/bin/main.exe" example.ml dumps/compiled/extracted/example "$symbol" dumps/cmm/raw/extracted.txt > dumps/ssa/repeat.txt
  cmp "$file" dumps/ssa/repeat.txt
  "$root/_build/default/tools/print_cmm_expression.exe" example.ml dumps/compiled/extracted/example "$symbol" > "dumps/cmm/pretty/$symbol.txt"
done
rm dumps/ssa/repeat.txt
cat dumps/validation/results.txt
