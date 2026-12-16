#!/bin/sh
set -eu
here=$(CDPATH= cd "$(dirname "$0")" && pwd)
sh "$here/../../tools/generate_closures_ir.sh" "$here" abstract_main
mkdir -p "$here/boundaries"
sh "$here/../../tests/check_abstract.sh" "$here/example.ml" "$here/boundaries/invalid_client.txt"
