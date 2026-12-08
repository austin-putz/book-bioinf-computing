#!/usr/bin/env bash
# Chapter 7 reads Chapter 5's practice tables.
# shellcheck source=tests/catchup/_lib.sh
source "$(dirname "$0")/_lib.sh"
step "practice/share/meta: the TSV, and the CSV with Windows line endings"
test -f practice/share/meta/samples.tsv
grep -q $'\r$' practice/share/meta/samples_from_excel.csv
test -d practice/share/run1
