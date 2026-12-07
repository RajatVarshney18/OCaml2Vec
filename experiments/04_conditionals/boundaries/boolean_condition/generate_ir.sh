#!/bin/sh
# Former Experiment 04 boundary, supported since Experiment 06.
set -eu
project_root=$(CDPATH= cd "$(dirname "$0")/../../../.." && pwd)
cd "$(dirname "$0")"
test "$(ocamlopt -version)" = 4.14.2
mkdir -p dumps/compiled/extracted dumps/cmm/raw dumps/validation
ocamlopt -dcmm -dcmm-invariants -c example.ml -o dumps/compiled/example.cmx 2> dumps/cmm/raw/example.txt
(cd "$project_root" && dune build)
mkdir -p dumps/ssa dumps/cmm/pretty
"$project_root/_build/default/bin/main.exe" example.ml dumps/compiled/extracted/example \
  camlExample__compute_267 dumps/cmm/raw/extracted.txt > dumps/ssa/example.ssa
"$project_root/_build/default/tools/print_cmm_expression.exe" example.ml dumps/compiled/extracted/example \
  camlExample__compute_267 > dumps/cmm/pretty/example_expression.txt
diff -u dumps/cmm/raw/example.txt dumps/cmm/raw/extracted.txt
sh "$project_root/tests/run_conditional_boundary.sh" \
  "$project_root/_build/default/tests/test_conditional_boundary.exe" example.ml \
  > dumps/validation/results.txt
cat dumps/validation/results.txt
