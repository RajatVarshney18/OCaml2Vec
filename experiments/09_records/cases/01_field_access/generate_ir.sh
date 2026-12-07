#!/bin/sh
set -eu
exec sh "$(dirname "$0")/../../../../tools/generate_records_ir.sh" "$(dirname "$0")" 01_field_access
