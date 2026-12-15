#!/bin/sh
set -eu
here=$(CDPATH= cd "$(dirname "$0")" && pwd)
exec sh "$here/../../../../tools/generate_closures_ir.sh" "$here" partial_11_argument_raise
