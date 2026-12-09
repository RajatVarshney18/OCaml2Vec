#!/bin/sh
set -eu
here=$(CDPATH= cd "$(dirname "$0")" && pwd)
exec sh "$here/../../../../tools/generate_refs_ir.sh" "$here" 07_operand_effects
