#!/usr/bin/env bash
# After Chapter 15: its supplied script, src/07_check_fastq.sh, passes on
# the four-run project (a fresh catch-up home is always in that state),
# and the shared reference holds the indexed genome as one checked unit:
# genome.fa and genome.fa.fai with the book's MD5s, a four-entry
# checksums.md5 that md5sum -c passes, read-only. Then a region query.
# shellcheck source=tests/catchup/_lib.sh
source "$(dirname "$0")/_lib.sh"
step "Chapter 15's check: src/07_check_fastq.sh on the four-run project"
out=$(pixi run bash src/07_check_fastq.sh 2>&1)
grep -qxF "fastq checks: 4 runs (8 files): all passed" <<<"$out"
[[ $(wc -l < results/fastq_checks.tsv) -eq 5 ]]
grep -qxF "$(printf 'SRR6357070\tok\tok\t50000\t50000\tphred+33 (declared)\t#\tF\tmatch')" results/fastq_checks.tsv

step "The indexed reference in the shared folder"
has_md5 data/ref/genome.fa e050100d0a9a7d06a8accf8424ad0d98
has_md5 data/ref/genome.fa.fai 2cd76d936cbfa386b14154506c2041b2
[[ $(wc -l < data/ref/checksums.md5) -eq 4 ]]
(cd data/ref && md5sum -c --quiet checksums.md5)
cannot_write data/ref/
[[ $(pixi run seqkit faidx data/ref/genome.fa I:121-130 | tail -n 1) == ACCCTCCATT ]]
# Chapter 16's first command (pixi run samtools --version) needs samtools in
# the default environment, which Chapter 16 adds: append it when Chapter 16
# is drafted.
