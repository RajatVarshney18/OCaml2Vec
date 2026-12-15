#!/bin/sh
set -eu
here=$(CDPATH= cd "$(dirname "$0")" && pwd)
cd "$here/../.."
dune build bin/main.exe
sh tests/check_poly_boundaries.sh _build/default/bin/main.exe \
  "$here/boundaries/generic_comparison/example.ml" \
  "$here/boundaries/value_restriction.ml.in" "$here/boundaries/dumps"
