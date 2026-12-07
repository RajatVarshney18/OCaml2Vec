#!/bin/sh
set -eu
test_exe=$(realpath "$1")
source_file=$(realpath "$2")
test_dir=$(mktemp -d)
trap 'rm -rf "$test_dir"' EXIT HUP INT TERM
cd "$test_dir"
cp "$source_file" example.ml
mkdir extraction
"$test_exe" example.ml extraction/example
