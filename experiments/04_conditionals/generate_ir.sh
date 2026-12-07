#!/bin/sh
set -eu
exec sh "$(dirname "$0")/../../tools/generate_ir.sh" "$(dirname "$0")" \
  camlExample__choose_267 test_conditionals native_conditional_harness.ml main
