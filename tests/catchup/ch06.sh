#!/usr/bin/env bash
# Chapter 6 reads the raw data, the upstream sample sheet, and the reference.
# shellcheck source=tests/catchup/_lib.sh
source "$(dirname "$0")/_lib.sh"
step "writing into data/raw is refused (Ch 6 L338 shows Permission denied)"
cannot_write data/raw
step "the sample sheet and the reference files"
has_md5 data/meta/samplesheet_upstream.csv fb28ab0a8cda268b2befd974804b2925
gzip -t data/ref/genes.gtf.gz data/ref/genome.fa.gz
[[ $(gzip -dc data/ref/genome.fa.gz | head -n 1) == ">I" ]]
step "Chapter 5's practice files"
test -d "practice/share/Run 3 final"
