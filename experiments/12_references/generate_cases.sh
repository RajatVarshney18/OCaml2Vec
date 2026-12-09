#!/bin/sh
set -eu
suite=$(CDPATH= cd "$(dirname "$0")" && pwd)
case "${1-}" in
  '') for case_dir in "$suite"/cases/*; do
        if [ -f "$case_dir/generate_ir.sh" ]; then sh "$case_dir/generate_ir.sh"; fi
      done ;;
  --report-only) ;;
  *) echo 'Usage: generate_cases.sh [--report-only]' >&2; exit 2 ;;
esac

{
  printf '# Experiment 12 — all additional cases\n\nSee [coverage](README.md).\n'
  for case_dir in "$suite"/cases/*; do
    if [ -f "$case_dir/example.ml" ]; then
      printf '\n## %s\n\nSource:\n\n```ocaml\n' "$(basename "$case_dir")"
      cat "$case_dir/example.ml"
      printf '```\n\n'
      case_name=$(basename "$case_dir")
      sed "s|(README.md)|($case_name/README.md)|g;s|(example.ml)|($case_name/example.ml)|g" "$case_dir/WALKTHROUGH.md"
      printf '\nValidation:\n\n```text\n'
      cat "$case_dir/dumps/validation/results.txt"
      printf '```\n'
    fi
  done
} > "$suite/cases/WALKTHROUGH.md"
