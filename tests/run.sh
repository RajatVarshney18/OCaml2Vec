#!/bin/sh
set -eu
test_exe=$(realpath "$1")
source_file=$(realpath "$2")
harness_file=$(realpath "$3")
shift 3
test_dir=$(mktemp -d)
trap 'rm -rf "$test_dir"' EXIT HUP INT TERM
cd "$test_dir"
cp "$source_file" example.ml
cp "$harness_file" native_harness.ml
ocamlopt -dcmm -dcmm-invariants -c example.ml 2> stock.cmm
ocamlopt example.cmx native_harness.ml -o native_harness
mkdir extraction
"$test_exe" example.ml extraction/example ./native_harness stock.cmm "$@"
