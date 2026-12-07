#!/bin/sh
# Run from any directory. Every dump is produced by the installed compiler.
set -eu
if [ "$#" -lt 4 ] || [ "$#" -gt 5 ]; then
  echo 'Usage: generate_ir.sh EXPERIMENT_DIR CMM_SYMBOL TEST_NAME HARNESS_NAME [TEST_CASE]' >&2
  exit 2
fi
project_root=$(CDPATH= cd "$(dirname "$0")/.." && pwd)
symbol=$2
test_name=$3
harness_name=$4
experiment_dir=$1
shift 4
cd "$experiment_dir"
test "$(ocamlopt -version)" = 4.14.2 || {
  echo 'Experiments require OCaml 4.14.2' >&2; exit 1;
}
test "$(ocamlc -version)" = 4.14.2 || exit 1
mkdir -p dumps/environment dumps/parsetree dumps/typedtree/raw \
  dumps/typedtree/pretty dumps/lambda dumps/clambda dumps/cmm/raw \
  dumps/cmm/pretty dumps/linear dumps/assembly dumps/compiled dumps/ssa
ocamlopt -version > dumps/environment/version.txt
ocamlopt -config > dumps/environment/config.txt
ocamlopt -help > dumps/environment/help.txt
for flag in -dparsetree -dtypedtree -drawlambda -dlambda -dclambda -dcmm -dlinear -bin-annot -S; do
  grep -q -- " $flag " dumps/environment/help.txt || {
    echo "Compiler flag unavailable: $flag" >&2; exit 1;
  }
done
ocamlc -i example.ml > dumps/typedtree/inferred_types.txt
ocamlopt -dparsetree -c example.ml -o dumps/compiled/example.cmx 2> dumps/parsetree/example.txt
ocamlopt -dtypedtree -c example.ml -o dumps/compiled/example.cmx 2> dumps/typedtree/raw/example.txt
ocamlopt -drawlambda -c example.ml -o dumps/compiled/example.cmx 2> dumps/lambda/raw.txt
ocamlopt -dlambda -c example.ml -o dumps/compiled/example.cmx 2> dumps/lambda/simplified.txt
ocamlopt -dclambda -c example.ml -o dumps/compiled/example.cmx 2> dumps/clambda/example.txt
ocamlopt -dcmm -dcmm-invariants -c example.ml -o dumps/compiled/example.cmx 2> dumps/cmm/raw/example.txt
ocamlopt -dlinear -c example.ml -o dumps/compiled/example.cmx 2> dumps/linear/example.txt
ocamlopt -bin-annot -S -c example.ml -o dumps/compiled/example.cmx
cp dumps/compiled/example.s dumps/assembly/example.s

# Use separate output prefixes so inspection cannot overwrite native artifacts.
mkdir -p dumps/compiled/extracted dumps/compiled/inspected dumps/validation
(cd "$project_root" && dune build)
"$project_root/_build/default/bin/main.exe" example.ml dumps/compiled/extracted/example \
  "$symbol" dumps/cmm/raw/extracted.txt > dumps/ssa/example.ssa
diff -u dumps/cmm/raw/example.txt dumps/cmm/raw/extracted.txt
"$project_root/_build/default/tools/print_cmm.exe" example.ml dumps/compiled/inspected/example \
  "$symbol" > dumps/cmm/pretty/example.txt
"$project_root/_build/default/tools/print_cmm_expression.exe" example.ml dumps/compiled/inspected/example \
  "$symbol" > dumps/cmm/pretty/example_expression.txt
"$project_root/_build/default/tools/print_typedtree.exe" dumps/compiled/example.cmt \
  > dumps/typedtree/pretty/example.txt

# A second process verifies stable compiler identities and SSA rendering.
"$project_root/_build/default/bin/main.exe" example.ml dumps/compiled/extracted/example \
  "$symbol" dumps/cmm/raw/extracted_repeat.txt > dumps/ssa/repeat.ssa
cmp dumps/ssa/example.ssa dumps/ssa/repeat.ssa
cmp dumps/cmm/raw/extracted.txt dumps/cmm/raw/extracted_repeat.txt
sh "$project_root/tests/run.sh" "$project_root/_build/default/tests/$test_name.exe" \
  example.ml "$project_root/tests/$harness_name" "$@" > dumps/validation/results.txt
cat dumps/validation/results.txt
