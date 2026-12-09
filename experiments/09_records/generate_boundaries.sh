#!/bin/sh
set -eu
root=$(CDPATH= cd "$(dirname "$0")/../.." && pwd)
suite="$root/experiments/09_records"
test "$(ocamlopt -version)" = 4.14.2
(cd "$root" && dune build)
for dir in "$suite"/boundaries/*; do
  test -d "$dir" || continue
  (
    cd "$dir"
    mkdir -p dumps/compiled/extracted dumps/cmm/raw dumps/validation
    ocamlopt -dcmm -dcmm-invariants -c example.ml -o dumps/compiled/example.cmx 2> dumps/cmm/raw/example.txt
    symbol=$(sed -n 's/.*\(camlExample__compute_[0-9]*\).*/\1/p' dumps/cmm/raw/example.txt | head -1)
    if [ "$(basename "$dir")" = mutable_assignment ]; then
      mkdir -p dumps/ssa
      "$root/_build/default/bin/main.exe" example.ml dumps/compiled/extracted/example "$symbol" dumps/cmm/raw/extracted.txt > dumps/ssa/example.ssa
      diff -u dumps/cmm/raw/example.txt dumps/cmm/raw/extracted.txt
      printf 'Supported since Experiment 12: Cstore Word_val Assignment.\n' > dumps/validation/results.txt
      continue
    fi
    if "$root/_build/default/bin/main.exe" example.ml dumps/compiled/extracted/example "$symbol" dumps/cmm/raw/extracted.txt > dumps/validation/stdout.txt 2> dumps/validation/diagnostic.txt; then
      echo "Unexpected boundary success: $dir" >&2; exit 1
    fi
    test ! -s dumps/validation/stdout.txt
    diff -u dumps/cmm/raw/example.txt dumps/cmm/raw/extracted.txt
    case "$(basename "$dir")" in
      mutable_assignment) expected='unsupported operation Cstore' ;;
      float_record) expected='unsupported operation Cload' ;;
      static_constant) expected='unsupported expression Cconst_symbol' ;;
      *) exit 2 ;;
    esac
    grep -F "$expected" dumps/validation/diagnostic.txt
  )
done
