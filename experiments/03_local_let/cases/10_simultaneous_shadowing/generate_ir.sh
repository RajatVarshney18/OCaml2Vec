#!/bin/sh
set -eu
exec sh "$(dirname "$0")/../../../../tools/generate_ir.sh" "$(dirname "$0")" \
  camlExample__compute_267 test_let_cases native_let_cases_harness.ml 10_simultaneous_shadowing
