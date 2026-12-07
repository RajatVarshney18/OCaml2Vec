#!/bin/sh
set -eu
test_exe=$(realpath "$1")
source_file=$(realpath "$2")
scratch_dir=$(mktemp -d)
trap 'rm -rf "$scratch_dir"' EXIT HUP INT TERM
cd "$scratch_dir"
cp "$source_file" example.ml
mkdir extraction
"$test_exe" example.ml extraction/example
