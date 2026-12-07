#!/bin/sh
set -eu
suite_dir=$(CDPATH= cd "$(dirname "$0")" && pwd)
case "${1-}" in
  '')
    for case_dir in "$suite_dir"/cases/*; do
      if [ -f "$case_dir/generate_ir.sh" ]; then
        sh "$case_dir/generate_ir.sh"
      fi
    done ;;
  --report-only) ;; # Refresh the walkthrough from existing generated artifacts.
  *) echo 'Usage: generate_cases.sh [--report-only]' >&2; exit 2 ;;
esac

{
  printf '# Experiment 03 — let-binding walkthrough\n\n'
  printf 'Generated from the actual source and compiler-derived files by `generate_cases.sh`.\n\n'
  printf 'See [README.md](README.md) for coverage, interpretation, validation and limitations.\n'
  for case_dir in "$suite_dir"/cases/*; do
    if [ -f "$case_dir/example.ml" ]; then
      name=$(basename "$case_dir")
      printf '\n## %s\n\nSource:\n\n```ocaml\n' "$name"
      cat "$case_dir/example.ml"
      printf '```\n\nActual compact Cmm (debug information abbreviated):\n\n```text\n'
      cat "$case_dir/dumps/cmm/pretty/example_expression.txt"
      printf '```\n\nGenerated SSA:\n\n```text\n'
      cat "$case_dir/dumps/ssa/example.ssa"
      printf '```\n\nValidation:\n\n```text\n'
      cat "$case_dir/dumps/validation/results.txt"
      printf '```\n'
    fi
  done
} > "$suite_dir/cases/WALKTHROUGH.md"
