#!/bin/sh
set -eu
exec sh "$(dirname "$0")/../../../../tools/generate_matching_ir.sh" "$(dirname "$0")" 07_guards_and_alias
