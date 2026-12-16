#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")/../.." && pwd)
suite="$root/experiments/13_local_references"
test "$(ocamlopt -version)" = 4.14.2
(cd "$root" && dune build)
cd "$suite/boundaries/while_loop"
cmp example.ml "$root/experiments/21_loops/cases/08_old_boundary/example.ml"
mkdir -p dumps/compiled/extracted dumps/cmm/raw dumps/ssa
ocamlopt -dcmm -dcmm-invariants -c example.ml -o dumps/compiled/example.cmx 2> dumps/cmm/raw/example.txt
symbol=$(sed -n 's/.*\(camlExample__compute_[0-9]*\).*/\1/p' dumps/cmm/raw/example.txt | head -1)
"$root/_build/default/bin/main.exe" example.ml dumps/compiled/extracted/example "$symbol" dumps/cmm/raw/extracted.txt > dumps/ssa/example.ssa
diff -u dumps/cmm/raw/example.txt dumps/cmm/raw/extracted.txt
diff -u "$root/experiments/21_loops/cases/08_old_boundary/dumps/ssa/example.ssa" dumps/ssa/example.ssa
