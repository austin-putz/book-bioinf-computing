#!/usr/bin/env bash
# ch15_values.sh -------------------------------------------------------------
# Rebuilds every shell value Chapter 15 (FASTA and FASTQ) shows: seqkit
# outputs, the .fai index and its byte offsets, the stale index, the name
# check, the quality alphabet and both averages, the mate-ID check, the
# false passes of section 9, the install into the shared folder, and the
# supplied src/07_check_fastq.sh in every state and on every breakage.
# Then runs scripts/ch15_values.R and scripts/ch15_values.py (the tabs).
#
#   bash scripts/ch15_values.sh [workdir]      (from the book repo)
#
# In [workdir] (default: a new temporary folder) it builds a stand-in
# home: ~/bioinf-computing in the four-run state (Chapter 10's eight FASTQ
# files from the pinned test data, data/meta/reads.tsv from the setup
# snapshots, results/read_counts.tsv from seqkit) and the stand-in shared
# reference (genome.fa.gz, genes.gtf.gz, Chapter 3's checksums.md5,
# read-only), linked as data/ref. Commands run with the repository's
# environment (setup/pixi.toml; Biostrings needs its post-link setting,
# Chapter 15 section 2). Every step runs under set -euo pipefail:
# deliberate failures sit inside if ... then ... else, and previews come
# from files, never from gzip -dc | head (status 141).
#
# Run 2026-12-10 on osx-64: seqkit 2.14.0, pixi 0.84.2.
# Inputs and checksums: data/README.md. Code: MIT (LICENSE-CODE).
set -euo pipefail
BOOK=$(cd "$(dirname "$0")/.." && pwd)
W=${1:-$(mktemp -d)}
TESTDATA="https://raw.githubusercontent.com/nf-core/test-datasets/9dd6d014f560e182047992834a8d267214fbccd1"
px() { pixi run --frozen --manifest-path "$BOOK/setup/pixi.toml" "$@"; }
h() { printf '\n=== %s\n' "$*"; }
status() { if "$@"; then echo "status 0"; else echo "status $?"; fi; }

# --- The stand-in home ---------------------------------------------------------
P="$W/bioinf-computing"; S="$W/bioinf-computing-shared/references/yeast_R64-1-1_test"
mkdir -p "$P/data/raw" "$P/data/meta" "$P/results" "$P/src" "$P/ch15" "$S"
fetch() {   # url dest md5
  [[ -f $2 && $(md5sum < "$2" | cut -c1-32) == "$3" ]] && return
  curl -fsSL --retry 2 -o "$2" "$1"
  [[ $(md5sum < "$2" | cut -c1-32) == "$3" ]] || { echo "checksum: $2" >&2; exit 1; }
}
grep -v '^#' "$BOOK/setup/manifest.tsv" | tail -n +2 | while IFS=$'\t' read -r path _ url md5 from; do
  case $path in
    data/raw/*) fetch "$TESTDATA/$url" "$P/$path" "$md5" ;;
    @shared/*) fetch "$TESTDATA/$url" "$S/${path#@shared/}" "$md5" ;;
  esac
done
cp "$BOOK/setup/snapshots/ch03/_shared/checksums.md5" "$S/"
cp "$BOOK/setup/snapshots/ch10/data/meta/reads.tsv" "$P/data/meta/"
cp "$BOOK/setup/snapshots/ch15/src/07_check_fastq.sh" "$P/src/"
cp "$BOOK/setup/pixi.toml" "$P/"   # the check script wants a project folder
[[ -e $P/data/ref ]] || ln -s "$S" "$P/data/ref"
chmod a-w "$S"/* "$S" "$P"/data/raw/* 2>/dev/null || true
cd "$P"
px seqkit stats --quiet -T data/raw/*.fastq.gz > results/read_counts.tsv
px seqkit version

# --- Section 1 ---------------------------------------------------------------------
h "1. seqkit stats on both formats"
px seqkit stats -T data/raw/SRR6357070_1.fastq.gz data/ref/genome.fa.gz

# --- Section 2 ---------------------------------------------------------------------
h "2. toy.fa"
printf '>s1 some description\nACGTNNacgt\nAC\n>s2\nGG\n' > ch15/toy.fa
px seqkit fx2tab -n -l -g ch15/toy.fa
px seqkit seq -i ch15/toy.fa
px seqkit stats -T ch15/toy.fa
h "2. the genome's first lines and line count"
gzip -dc data/ref/genome.fa.gz > ch15/genome.fa
head -n 2 ch15/genome.fa
wc -l < ch15/genome.fa
awk 'NR > 1 { n[length($0)]++ } END { for (k in n) print k, n[k] }' ch15/genome.fa | sort -n
grep -v '^>' ch15/genome.fa | grep -c '[Nacgtn]' || true

# --- Section 3 ---------------------------------------------------------------------
h "3. faidx on the compressed file"
status px seqkit faidx data/ref/genome.fa.gz I:1-60 2>&1
file data/ref/genome.fa.gz
h "3. faidx on the copy"
wc -c < ch15/genome.fa
px seqkit faidx ch15/genome.fa I:1-60
cat ch15/genome.fa.fai
px seqkit faidx ch15/genome.fa I:121-130
h "3. exercise 1: the same bases by byte offset"
head -c 135 ch15/genome.fa | tail -c 10; echo
h "3. uneven line and CRLF"
printf '>u\nACGT\nAC\nACGT\n' > ch15/uneven.fa
status px seqkit faidx ch15/uneven.fa 2>&1
wc -c < ch15/uneven.fa.fai
printf '>a\r\nACGT\r\nACGT\r\n' > ch15/crlf.fa
px seqkit faidx ch15/crlf.fa >/dev/null 2>&1; cat ch15/crlf.fa.fai
h "3. stale index"
printf '>a\nAAAA\nTTTT\n' > ch15/stale.fa
px seqkit faidx ch15/stale.fa
printf '>a changed header\nAAAA\nTTTT\n' > ch15/stale.fa
status px seqkit faidx ch15/stale.fa a:5-8
px seqkit faidx -U ch15/stale.fa a:5-8
h "3. the install into the stand-in shared folder"
SHARED=$S
mkdir -p ch15/stage
gzip -dc data/ref/genome.fa.gz > ch15/stage/genome.fa
px seqkit faidx ch15/stage/genome.fa
(cd ch15/stage && md5sum genome.fa genome.fa.fai) > ch15/stage/new.md5
cat ch15/stage/new.md5
install_block() {   # the chapter's block, as printed
if (cd "$SHARED" && grep -q '  genome\.fa\.fai$' checksums.md5 &&
    md5sum -c --quiet checksums.md5 > /dev/null 2>&1); then
  echo "already installed and checked: nothing to do"
else
  chmod u+w "$SHARED" "$SHARED/checksums.md5"
  cp -f ch15/stage/genome.fa ch15/stage/genome.fa.fai "$SHARED"/
  grep -v -E '  genome\.fa(\.fai)?$' "$SHARED/checksums.md5" > ch15/stage/old.md5
  cat ch15/stage/old.md5 ch15/stage/new.md5 > "$SHARED/checksums.md5"
  chmod a-w "$SHARED" "$SHARED"/*
fi
(cd "$SHARED" && md5sum -c checksums.md5)
}
install_block
h "3. second paste"
install_block
h "3. the append that fails without chmod (on a second copy)"
cp -a "$S" "$W/shared-copy2"
if cat ch15/stage/new.md5 >> "$W/shared-copy2/checksums.md5"; then echo "status 0"; else echo "status $?"; fi 2>&1 | sed "s#$W#<scratch>#"
(cd "$W/shared-copy2" && md5sum -c checksums.md5)
ls -l "$SHARED" | sed "s#$W#<scratch>#"
h "3. an install cut short (genome.fa only, two-entry list), then a stale .fai: the block repairs both (copies)"
cp -a "$SHARED" "$W/shared-copy3"; chmod u+w "$W/shared-copy3" "$W/shared-copy3/checksums.md5"
rm -f "$W/shared-copy3/genome.fa.fai"
head -n 2 "$W/shared-copy3/checksums.md5" > "$W/two.md5"; cat "$W/two.md5" > "$W/shared-copy3/checksums.md5"
chmod a-w "$W/shared-copy3" "$W/shared-copy3"/*
SHARED=$W/shared-copy3 install_block | sed "s#$W#<scratch>#"
chmod u+w "$W/shared-copy3" "$W/shared-copy3/genome.fa.fai"; printf 'I\t230218\t9\t60\t61\n' > "$W/shared-copy3/genome.fa.fai"; chmod a-w "$W/shared-copy3" "$W/shared-copy3"/*
SHARED=$W/shared-copy3 install_block | sed "s#$W#<scratch>#"

# --- Section 4 ---------------------------------------------------------------------
h "4. names missing from the genome"
cut -f1 ch15/genome.fa.fai | LC_ALL=C sort -u > ch15/fa_names.txt
gzip -dc data/ref/genes.gtf.gz | grep -v '^#' | cut -f1 | LC_ALL=C sort -u > ch15/gtf_names.txt
LC_ALL=C comm -13 ch15/fa_names.txt ch15/gtf_names.txt
gzip -dc data/ref/genes.gtf.gz | grep -v '^#' | cut -f1 | sort | uniq -c
h "4. same name, same length, different sequence"
printf '>I\nACGTACGTAC\n' > ch15/same_length_a.fa
printf '>I\nACGTACCTAC\n' > ch15/same_length_b.fa
px seqkit fx2tab -n -l ch15/same_length_a.fa ch15/same_length_b.fa
px seqkit sum ch15/same_length_a.fa ch15/same_length_b.fa
px seqkit fx2tab -n -i -s -I ch15/same_length_a.fa ch15/same_length_b.fa
h "4. seqkit sum leaves names out: two sequences swapped between names"
printf '>I\nACGTACGTAC\n>II\nTTTTTTTTTT\n' > ch15/swap_a.fa
printf '>I\nTTTTTTTTTT\n>II\nACGTACGTAC\n' > ch15/swap_b.fa
px seqkit sum ch15/swap_a.fa ch15/swap_b.fa 2>/dev/null
px seqkit fx2tab -n -i -s -I ch15/swap_a.fa ch15/swap_b.fa
h "4. exercise 3: a BED with chrI"
printf 'chrI\t100\t200\tfeature1\nchrI\t230000\t230218\tfeature2\n' > ch15/toy_chr.bed
cut -f1 ch15/toy_chr.bed | LC_ALL=C sort -u | LC_ALL=C comm -23 - ch15/fa_names.txt
sed 's/^chrI\t/I\t/' ch15/toy_chr.bed > ch15/toy.bed
cut -f1 ch15/toy.bed | LC_ALL=C sort -u | LC_ALL=C comm -23 - ch15/fa_names.txt | wc -l
awk -F'\t' 'NR == FNR { len[$1] = $2; next } !($1 in len) || $2 < 0 || $2 >= $3 || $3 > len[$1] { bad++ } END { print bad + 0, "intervals out of bounds" }' ch15/genome.fa.fai ch15/toy.bed

# --- Section 5 ---------------------------------------------------------------------
h "5. the first record"
gzip -dc data/raw/SRR6357070_1.fastq.gz > "$W/r1.fastq"
head -n 4 "$W/r1.fastq"
h "5. pipefail status of gzip -dc | head"
( set -o pipefail; gzip -dc data/raw/SRR6357070_1.fastq.gz | head -n 4 > /dev/null; echo "status $?" ) || true
h "5. wrapped and @ toys"
printf '@r1\nACGT\nAC\n+\nIIII\nII\n@r2\nTTGA\n+\nIIII\n' > ch15/multi.fastq
printf '@r1\nACGT\n+\n@III\n@r2\nTTGA\n+\nIIII\n' > ch15/at_quality.fastq
wc -l ch15/multi.fastq ch15/at_quality.fastq
grep -c '^@' ch15/multi.fastq ch15/at_quality.fastq
px seqkit stats -T ch15/multi.fastq ch15/at_quality.fastq
px seqkit fx2tab -i ch15/multi.fastq

# --- Section 6 ---------------------------------------------------------------------
h "6. character codes"
printf '%d\n' "'B" "'F"
printf '%d %d %d %d\n' "'+" "'5" "'?" "'I"
h "6. the quality alphabet of R1 and R2 (character, count)"
for r in 1 2; do
  echo "R$r"
  px seqkit fx2tab -i "data/raw/SRR6357070_$r.fastq.gz" | cut -f3 | LC_ALL=C fold -w1 | LC_ALL=C sort | uniq -c
done
h "6. N bases and # qualities (R1, R2)"
for r in 1 2; do
  px seqkit fx2tab -i "data/raw/SRR6357070_$r.fastq.gz" | awk -F'\t' '
    { for (i = 1; i <= length($2); i++) { b = substr($2, i, 1); q = substr($3, i, 1)
        if (b == "N") n++; if (q == "#") h++; if (b == "N" && q == "#") both++ } }
    END { print "N", n, "#", h, "both", both }'
done
h "6. second read, first ten quality characters"
px seqkit fx2tab -i data/raw/SRR6357070_1.fastq.gz | awk -F'\t' 'NR == 2 { print $1, substr($3, 1, 10) }'
h "6. seqkit's encoding guess"
status px seqkit convert -d data/raw/SRR6357070_1.fastq.gz 2>&1 | tail -n 2

# --- Section 7 ---------------------------------------------------------------------
h "7. toy read FF7F#"
printf '@toy\nACGTN\n+\nFF7F#\n' > ch15/toyq.fastq
px seqkit fx2tab -q -n ch15/toyq.fastq
px seqkit stats -a -T ch15/toyq.fastq | cut -f1,15-18
h "7. AvgQual and Q30 of R1, R2"
px seqkit stats -a -T data/raw/SRR6357070_1.fastq.gz data/raw/SRR6357070_2.fastq.gz | cut -f1,15-18
h "7. both averages by awk (check on the R and Python tabs)"
for r in 1 2; do
  px seqkit fx2tab -i "data/raw/SRR6357070_$r.fastq.gz" | cut -f3 | awk '
    BEGIN { for (i = 33; i < 127; i++) ord[sprintf("%c", i)] = i }
    { for (i = 1; i <= length($0); i++) { q = ord[substr($0, i, 1)] - 33; s += q; p += 10 ^ (-q / 10); n++; if (q >= 30) q30++ } }
    END { printf "mean of scores %.2f  score of mean probability %.2f  Q30 %.3f%%\n", s / n, -10 * log(p / n) / log(10), 100 * q30 / n }'
done
h "7. the first read, per read"
px seqkit fx2tab -i -q data/raw/SRR6357070_1.fastq.gz | awk -F'\t' 'NR == 1 { print $1, $NF }'

# --- Section 8 ---------------------------------------------------------------------
h "8. mate IDs"
px seqkit seq -n -i data/raw/SRR6357070_1.fastq.gz | md5sum
px seqkit seq -n -i data/raw/SRR6357070_2.fastq.gz | md5sum
px seqkit seq -n -i data/raw/SRR6357070_1.fastq.gz > "$W/ids1"; head -n 2 "$W/ids1"
h "8. four runs"
for run in SRR6357070 SRR6357071 SRR6357072 SRR6357076; do
  if cmp -s <(px seqkit seq -n -i "data/raw/${run}_1.fastq.gz") <(px seqkit seq -n -i "data/raw/${run}_2.fastq.gz"); then echo "$run same IDs"; else echo "$run differ"; fi
done
h "8. single-end rows in the upstream sheet"
fetch "$TESTDATA/samplesheet/v3.10/samplesheet_test.csv" "$W/samplesheet.csv" fb28ab0a8cda268b2befd974804b2925
awk -F, 'NR > 1 && $3 == ""' "$W/samplesheet.csv" | cut -d, -f1,2 | sed 's#.*/##'
h "8. /1 /2 toys"
printf '@read7/1\nACGT\n+\nIIII\n@read8/1\nACGT\n+\nIIII\n' > ch15/slash_1.fastq
printf '@read7/2\nTTTT\n+\nIIII\n@read8/2\nTTTT\n+\nIIII\n' > ch15/slash_2.fastq
px seqkit seq -n -i ch15/slash_1.fastq > ch15/slash_1.ids &&
  px seqkit seq -n -i ch15/slash_2.fastq > ch15/slash_2.ids && echo "both read"
grep -cv '/1$' ch15/slash_1.ids || true
grep -cv '/2$' ch15/slash_2.ids || true
cmp <(sed 's#/1$##' ch15/slash_1.ids) <(sed 's#/2$##' ch15/slash_2.ids) && echo "same IDs"
h "8. broken pair and seqkit pair"
printf '@r1\nAAAA\n+\nIIII\n@r2\nCCCC\n+\nIIII\n' > ch15/p_1.fastq
printf '@r2\nGGGG\n+\nIIII\n@r1\nTTTT\n+\nIIII\n' > ch15/p_2.fastq
rm -rf ch15/paired
px seqkit pair -1 ch15/p_1.fastq -2 ch15/p_2.fastq -O ch15/paired 2>&1
px seqkit seq -n -i ch15/paired/p_1.fastq > ch15/paired/p_1.ids &&
  px seqkit seq -n -i ch15/paired/p_2.fastq > ch15/paired/p_2.ids && echo "both read"
cat ch15/paired/p_1.ids ch15/paired/p_2.ids
cmp ch15/paired/p_1.ids ch15/paired/p_2.ids && echo "in step"

# --- Section 9 ---------------------------------------------------------------------
h "9a. a download cut short"
head -c 150000 data/raw/SRR6357070_1.fastq.gz > ch15/cut.fastq.gz
if px seqkit stats -T ch15/cut.fastq.gz; then echo "status 0"; else echo "status $?"; fi 2>&1
if gzip -t ch15/cut.fastq.gz; then echo "status 0"; else echo "status $?"; fi 2>&1
if px seqkit seq -n -i ch15/cut.fastq.gz | wc -l; then echo "pipeline status 0"; else echo "pipeline status $?"; fi 2>&1
h "9b. well-formed gzip, not good FASTQ"
printf '' | gzip > ch15/empty.fastq.gz
printf '>a\nACGT\n' | gzip > ch15/fasta.fastq.gz
printf '@r1\nACGT\n+\nII I\n' | gzip > ch15/space.fastq.gz
printf '@r1\nACGT\n+\nIIII\n@r2\n' | gzip > ch15/dangling.fastq.gz
printf '@r1\nACGT\n+r9\nIIII\n' | gzip > ch15/caption.fastq.gz
printf '@r1\nACGT\n+\nIII\n' | gzip > ch15/short.fastq.gz
for f in empty fasta space dangling caption short; do
  printf '%s: ' "$f"
  if px seqkit seq -n -i "ch15/$f.fastq.gz" > "$W/ids" 2> "$W/err"; then echo "status 0, $(wc -l < "$W/ids") IDs"; else echo "status $?: $(tail -n 1 "$W/err")"; fi
done
px seqkit stats -T ch15/empty.fastq.gz ch15/fasta.fastq.gz ch15/dangling.fastq.gz ch15/space.fastq.gz 2>/dev/null | cut -f1,2,4,6
for f in space; do px seqkit seq -q "ch15/$f.fastq.gz" | LC_ALL=C tr -d '!-~\n' | wc -c; done

h "9. the check script, four-run state"
status px bash src/07_check_fastq.sh | grep -v '^started\|^finished\|^script\|^seqkit\|^output'
cat results/fastq_checks.tsv
h "9. one-run state"
head -n 2 data/meta/reads.tsv > "$W/one.tsv"
status px bash src/07_check_fastq.sh "$W/one.tsv" "$W/one" | tail -n 2
h "9. mixed state: four runs, Chapter 8's two-row counts"
cp results/read_counts.tsv "$W/read_counts.full"
head -n 3 "$W/read_counts.full" > results/read_counts.tsv
status px bash src/07_check_fastq.sh data/meta/reads.tsv "$W/mixed" | tail -n 5
h "9. no counts table at all"
rm results/read_counts.tsv
status px bash src/07_check_fastq.sh "$W/one.tsv" "$W/nocounts" | tail -n 4
cp "$W/read_counts.full" results/read_counts.tsv
h "9. exercise 5 breakages (one-row tables in ch15/)"
mkdir -p ch15/breaks
px seqkit seq -n -i data/raw/SRR6357070_2.fastq.gz > /dev/null
gzip -dc data/raw/SRR6357070_2.fastq.gz | awk 'NR <= 4 { a[NR] = $0; next } NR <= 8 { print; next } NR == 9 { for (i = 1; i <= 4; i++) print a[i] } { print }' | gzip > ch15/shuffled_2.fastq.gz
gzip -dc data/raw/SRR6357070_1.fastq.gz | awk 'NR == 8 { $0 = substr($0, 2) } { print }' | gzip > ch15/short_1.fastq.gz
row() { printf 'sample\trun\tfastq_1\tfastq_2\nWT_REP1\tSRR6357070\t%s\t%s\n' "$1" "$2" > "ch15/breaks/$3.tsv"; }
row ch15/cut.fastq.gz data/raw/SRR6357070_2.fastq.gz truncated
row ch15/short_1.fastq.gz data/raw/SRR6357070_2.fastq.gz short
row data/raw/SRR6357070_1.fastq.gz ch15/shuffled_2.fastq.gz shuffled
row data/raw/SRR6357070_1.fastq.gz data/raw/SRR6357070_1.fastq.gz twice
for b in truncated short shuffled twice; do
  echo "-- $b"
  status px bash src/07_check_fastq.sh "ch15/breaks/$b.tsv" ch15/checks 2>&1 | grep -v '^started\|^finished\|^script\|^seqkit\|^output\|^table'
done
h "9. a + caption the script misses"
row ch15/caption.fastq.gz ch15/caption.fastq.gz caption_twice
printf '@r1\nTTTT\n+\nIIII\n' | gzip > ch15/caption_2.fastq.gz
row ch15/caption.fastq.gz ch15/caption_2.fastq.gz caption
status px bash src/07_check_fastq.sh ch15/breaks/caption.tsv ch15/checks | tail -n 1
h "9. table checks"
printf 'sample,run,fastq_1,fastq_2\n' > ch15/breaks/header.tsv
{ cat ch15/breaks/caption.tsv; tail -n 1 ch15/breaks/caption.tsv; } > ch15/breaks/dup.tsv
for b in header dup; do status px bash src/07_check_fastq.sh "ch15/breaks/$b.tsv" ch15/checks 2>&1 | tail -n 2; done
h "9. runtime, four-run state"
time (px bash src/07_check_fastq.sh > /dev/null)

h "R and Python tabs"
cd "$BOOK"
px Rscript --vanilla scripts/ch15_values.R "$P"
px python -I scripts/ch15_values.py "$P"
