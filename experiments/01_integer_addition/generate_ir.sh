#!/bin/sh
set -eu
exec sh "$(dirname "$0")/../../tools/generate_ir.sh" "$(dirname "$0")" \
  camlExample__add_267 test_integer_addition native_harness.ml
