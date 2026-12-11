#!/usr/bin/env bash
# After Chapter 15: its supplied script, src/07_check_fastq.sh, passes on
# the four-run project (a fresh catch-up home is always in that state),
# and the shared reference holds the indexed genome as one checked unit:
# genome.fa and genome.fa.fai with the book's MD5s, a four-entry
# checksums.md5 that md5sum -c passes, read-only. Then a region query.
# Between them, the check script's refusals: odd quality bytes, a broken
# table, the same reads twice, bad count rows, an output path in the way.
# shellcheck source=tests/catchup/_lib.sh
source "$(dirname "$0")/_lib.sh"
step "Chapter 15's check: src/07_check_fastq.sh on the four-run project"
out=$(pixi run bash src/07_check_fastq.sh 2>&1)
grep -qxF "fastq checks: 4 runs (8 files): all passed" <<<"$out"
[[ $(wc -l < results/fastq_checks.tsv) -eq 5 ]]
grep -qxF "$(printf 'SRR6357070\tok\tok\t50000\t50000\tphred+33 (declared)\t#\tF\tmatch')" results/fastq_checks.tsv

step "Chapter 15's check refuses bad inputs (exit 1, its message, no passing summary)"
t=ch15/ci; mkdir -p "$t"
good=data/raw/SRR6357070_2.fastq.gz
printf '@r1\nACGT\n+\nII\tI\n' | gzip -n > "$t/tab.fastq.gz"
printf '@r1\nACGT\n+\nII\0I\n' | gzip -n > "$t/nul.fastq.gz"
gzip -dc data/raw/SRR6357070_1.fastq.gz | gzip -1 > "$t/recompressed_1.fastq.gz"
head1=$'sample\trun\tfastq_1\tfastq_2'
expect_fail() {   # name, message; the table is $t/<name>.tsv, output folder $t/out
  local out
  if out=$(pixi run bash src/07_check_fastq.sh "$t/$1.tsv" "$t/out" 2>&1); then
    echo "FAIL: $1 exited 0" >&2; exit 1
  fi
  grep -qF "$2" <<<"$out" || { echo "FAIL: $1: $out" >&2; exit 1; }
  if grep -q 'all passed' <<<"$out"; then echo "FAIL: $1 printed all passed" >&2; exit 1; fi
  step "  $1: $2"
}
printf '%s\nX\tR\t%s\t%s\n' "$head1" "$t/tab.fastq.gz" "$good" > "$t/tab.tsv"
expect_fail tab "quality byte outside ASCII 33-126"
printf '%s\nX\tR\t%s\t%s\n' "$head1" "$t/nul.fastq.gz" "$good" > "$t/nul.tsv"
expect_fail nul "quality byte outside ASCII 33-126"
printf '%s\nX\tA\t%s\t%s\nX\tB\tmissing.fastq.gz\t%s' "$head1" data/raw/SRR6357070_1.fastq.gz "$good" "$good" > "$t/last_row.tsv"
expect_fail last_row "file not found"
printf '%s\n\tX\tR\t%s\t%s\n' "$head1" data/raw/SRR6357070_1.fastq.gz "$good" > "$t/empty_field.tsv"
expect_fail empty_field "needs four fields, none empty"
printf '%s\nX\tR\t%s\t%s\n' "$head1" data/raw/SRR6357070_1.fastq.gz "$t/recompressed_1.fastq.gz" > "$t/same_reads.tsv"
expect_fail same_reads "hold the same data once decompressed"
printf '%s\nX\tSRR6357070\t%s\t%s\n' "$head1" data/raw/SRR6357070_1.fastq.gz "$good" > "$t/one.tsv"
cp results/read_counts.tsv "$t/read_counts.tsv.bak"
{ cat "$t/read_counts.tsv.bak"; printf '%s\tFASTQ\tDNA\t\t\t\t\t\n' "$good"; } > results/read_counts.tsv
expect_fail one "duplicate rows for $good"
awk -F'\t' -v f="$good" 'BEGIN { OFS = "\t" } $1 == f { $4 = "" } { print }' "$t/read_counts.tsv.bak" > results/read_counts.tsv
expect_fail one "not a count for $good"
cp "$t/read_counts.tsv.bak" results/read_counts.tsv
rm -f "$t/out/fastq_checks.tsv"; mkdir "$t/out/fastq_checks.tsv"
expect_fail one "is a folder"
rm -rf "$t"

step "The indexed reference in the shared folder"
has_md5 data/ref/genome.fa e050100d0a9a7d06a8accf8424ad0d98
has_md5 data/ref/genome.fa.fai 2cd76d936cbfa386b14154506c2041b2
[[ $(wc -l < data/ref/checksums.md5) -eq 4 ]]
(cd data/ref && md5sum -c --quiet checksums.md5)
cannot_write data/ref/
[[ $(pixi run seqkit faidx data/ref/genome.fa I:121-130 | tail -n 1) == ACCCTCCATT ]]

step "Chapter 16's first command: samtools in the book environment"
[[ $(pixi run samtools --version | head -n 1) == "samtools 1.24" ]]
[[ $(pixi run STAR --version) == 2.7.11b ]]
