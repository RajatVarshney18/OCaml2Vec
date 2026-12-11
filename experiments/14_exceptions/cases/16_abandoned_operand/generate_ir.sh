#!/bin/sh
set -eu
here=$(CDPATH= cd "$(dirname "$0")" && pwd)
exec sh "$here/../../../../tools/generate_exceptions_ir.sh" "$here" 16_abandoned_operand
