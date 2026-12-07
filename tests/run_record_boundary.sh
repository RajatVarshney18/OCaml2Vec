#!/bin/sh
set -eu
exe=$(realpath "$1")
source_file=$(realpath "$2")
case_id=$3
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT HUP INT TERM
cd "$scratch"
cp "$source_file" example.ml
mkdir extracted compiled
ocamlopt -dcmm -dcmm-invariants -c example.ml -o compiled/example.cmx 2> stock.cmm
"$exe" example.ml "$case_id"
