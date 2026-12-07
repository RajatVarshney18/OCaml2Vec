#!/bin/sh
set -eu
exec sh "$(dirname "$0")/../../tools/generate_ir.sh" "$(dirname "$0")" \
  camlExample__square_sum_267 test_local_let native_local_let_harness.ml
