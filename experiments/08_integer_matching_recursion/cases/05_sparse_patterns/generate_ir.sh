#!/bin/sh
set -eu
exec sh "$(dirname "$0")/../../../../tools/generate_matching_ir.sh" "$(dirname "$0")" 05_sparse_patterns
