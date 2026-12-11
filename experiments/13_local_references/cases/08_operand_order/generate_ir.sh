#!/bin/sh
set -eu
here=$(CDPATH= cd "$(dirname "$0")" && pwd)
exec sh "$here/../../../../tools/generate_local_refs_ir.sh" "$here" 08_operand_order
