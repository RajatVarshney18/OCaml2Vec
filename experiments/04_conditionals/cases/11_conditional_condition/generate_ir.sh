#!/bin/sh
set -eu
exec sh "$(dirname "$0")/../../../../tools/generate_ir.sh" "$(dirname "$0")" \
  camlExample__compute_267 test_conditionals native_conditional_cases_harness.ml 11_conditional_condition
