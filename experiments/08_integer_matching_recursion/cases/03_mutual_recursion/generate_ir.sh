#!/bin/sh
set -eu
exec sh "$(dirname "$0")/../../../../tools/generate_matching_ir.sh" "$(dirname "$0")" 03_mutual_recursion
