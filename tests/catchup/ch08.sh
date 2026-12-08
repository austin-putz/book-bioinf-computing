#!/usr/bin/env bash
# Chapter 8 reads the practice folder as Chapter 5 left it, Chapter 7's
# script, and Chapter 3's src/01_count_reads.sh; it uses shellcheck.
# shellcheck source=tests/catchup/_lib.sh
source "$(dirname "$0")/_lib.sh"
step "the stray .tmp file and the dangling ref link (Ch 8 L62-66)"
test -f practice/share/run2/sample_B_R1.fastq.gz.tmp
[[ -L practice/share/ref && ! -e practice/share/ref ]]
step "practice/where.sh fails from ~ as Ch 8 L152-162 shows, and works from the book folder"
if (cd ~ && bash ~/bioinf-computing/practice/where.sh) >/dev/null 2>&1; then echo "FAIL: where.sh worked from ~" >&2; exit 1; fi
bash practice/where.sh >/dev/null
step "ch07/bin/count_lines.sh runs (Ch 8 L988-995)"
ch07/bin/count_lines.sh practice/share/meta/samples.tsv | grep -q 'samples.tsv: 7 lines'
step "Chapter 3's script, and shellcheck in the environment"
has_md5 src/01_count_reads.sh 76fa8eb6a7b90f212042cfbe6d95cfcc
pixi run shellcheck --version
