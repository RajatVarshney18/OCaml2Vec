#!/bin/sh
set -eu
exe=$(realpath "$1")
source_file=$(realpath "$2")
harness=$(realpath "$3")
case_id=$4
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT HUP INT TERM
cd "$scratch"
cp "$source_file" example.ml
cp "$harness" native_harness.ml
mkdir -p dumps/compiled/extracted dumps/cmm/raw dumps/ssa dumps/validation
ocamlopt -dcmm -dcmm-invariants -c example.ml -o dumps/compiled/example.cmx 2> dumps/cmm/raw/example.txt
ocamlopt -I dumps/compiled dumps/compiled/example.cmx native_harness.ml -o dumps/compiled/native
"$exe" "$case_id"
