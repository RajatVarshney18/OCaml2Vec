#!/bin/sh
set -eu
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
cat "$1" > "$scratch/client.ml"
printf '\nlet invalid = Box.read 42\n' >> "$scratch/client.ml"
if (cd "$scratch" && ocamlc -i client.ml) > /dev/null 2>"$scratch/error.txt"; then
  echo "An integer escaped the abstraction boundary" >&2
  exit 1
fi
grep -q 'type int' "$scratch/error.txt"
grep -q 'Box.t' "$scratch/error.txt"
if [ "$#" -eq 2 ]; then cat "$scratch/error.txt" > "$2"; else echo "PASS abstract client rejection"; fi
