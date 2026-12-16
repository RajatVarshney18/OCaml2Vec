#!/bin/sh
set -eu
here=$(CDPATH= cd "$(dirname "$0")" && pwd)
(cd "$here/../.." && dune build)
for script in "$here"/cases/*/generate_ir.sh; do OCAML2VEC_BUILT=1 sh "$script"; done
