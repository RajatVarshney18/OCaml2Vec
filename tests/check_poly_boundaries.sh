#!/bin/sh
set -eu
cli=$(realpath "$1")
src=$(realpath "$2")
invalid=$(realpath "$3")
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT HUP INT TERM
cd "$scratch"
mkdir compiled extracted
cp "$src" example.ml
ocamlopt -dcmm -dcmm-invariants -c example.ml -o compiled/example.cmx 2>stock.txt
symbol=$(sed -n 's/.*\(camlExample__compute_[0-9]*\).*/\1/p' stock.txt | head -1)
grep -q 'extcall "caml_lessthan"' stock.txt
if "$cli" example.ml extracted/example "$symbol" extracted.txt >stdout.txt 2>diagnostic.txt; then exit 1; fi
cmp stock.txt extracted.txt
test ! -s stdout.txt
grep -F 'unsupported operation Cextcall' diagnostic.txt
cp "$invalid" restricted.ml
if ocamlc -i restricted.ml > /dev/null 2>restricted.txt; then exit 1; fi
grep -q 'bool' restricted.txt
grep -q 'int' restricted.txt
if [ "$#" -eq 4 ]; then
  mkdir -p "$4"
  cp stock.txt extracted.txt diagnostic.txt restricted.txt "$4/"
fi
