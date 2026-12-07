#!/bin/sh
set -eu
exec sh "$(dirname "$0")/../../tools/generate_ir.sh" "$(dirname "$0")" \
  camlExample__product_of_sums_267 test_nested_arithmetic native_nested_harness.ml
