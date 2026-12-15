#!/bin/sh
set -eu
here=$(CDPATH= cd "$(dirname "$0")" && pwd)
for script in "$here"/cases/*/generate_ir.sh; do sh "$script"; done
