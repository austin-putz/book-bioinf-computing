#!/usr/bin/env bash
# Chapter 5 reads the project's metadata and the reference README.
# shellcheck source=tests/catchup/_lib.sh
source "$(dirname "$0")/_lib.sh"
step "data/meta tables and the reference README (Ch 5 L1372, L1399)"
[[ $(wc -l < data/meta/reads.tsv) -eq 2 && $(wc -l < data/meta/samples.tsv) -eq 2 ]]
test -f data/ref/README.md
step "logs/ holds the Chapter 3 run's log"
ls logs/01_count_reads_*.log
