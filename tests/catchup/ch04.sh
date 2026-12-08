#!/usr/bin/env bash
# Chapter 4 starts from the Chapter 3 project and runs its script.
# shellcheck source=tests/catchup/_lib.sh
source "$(dirname "$0")/_lib.sh"
step "md5sum -c in data/raw"
(cd data/raw && md5sum -c checksums.md5)
step "data/raw is read-only (Ch 3)"
cannot_write data/raw
step "data/ref links to the shared reference"
[[ -L data/ref ]] && (cd data/ref && md5sum -c checksums.md5)
step "src/01_count_reads.sh is Chapter 3's, and it runs"
has_md5 src/01_count_reads.sh 76fa8eb6a7b90f212042cfbe6d95cfcc
pixi run bash src/01_count_reads.sh
[[ $(wc -l < results/read_counts.tsv) -eq 3 ]]
