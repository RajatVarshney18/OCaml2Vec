#!/bin/sh
set -eu
here=$(CDPATH= cd "$(dirname "$0")" && pwd)
exec sh "$here/../../../../tools/generate_adt_ir.sh" "$here" 07_guard_and_or_pattern
