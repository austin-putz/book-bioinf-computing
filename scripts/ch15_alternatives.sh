#!/usr/bin/env bash
# ch15_alternatives.sh -------------------------------------------------------
# Checks the Alternatives box "working with FASTA and FASTQ files" in
# Chapter 15 (tbl-alt-seqkit): each row's seqkit command and the seqtk
# or samtools command beside it give the same output on the chapter's
# files, and `-r` means reverse complement in seqtk but only reverse in
# seqkit. Also checks the sentence on pysam's FastxFile (name and
# comment), using the book environment's pysam if it is there. Stops at
# the first value that differs.
#
# Run from the reader's project folder (~/bioinf-computing), after
# Chapter 15's §2 has made ch15/toy.fa and ch15/genome.fa:
#
#   pixi run --manifest-path <book repo>/scripts/alternatives/pixi.toml \
#     bash <book repo>/scripts/ch15_alternatives.sh
#
# seqtk is not in the book environment (STYLE-GUIDE §3: alternatives are
# read-only); it comes from scripts/alternatives/pixi.toml. The files are
# copied to a temporary folder, deleted at the end, so no index is
# written beside the reader's files.
#
# Run 2026-12-17 on osx-64: seqkit 2.14.0, seqtk 1.5-r133, samtools 1.24;
# pysam 0.24.1 (book environment). Code: MIT (LICENSE-CODE).
set -euo pipefail
[[ -f pixi.toml && -f ch15/toy.fa && -f ch15/genome.fa ]] || {
  echo "run from ~/bioinf-computing, after Chapter 15's ch15/toy.fa" >&2; exit 1; }

expect() {   # what want got: print, and stop if they differ
  if [[ $2 == "$3" ]]; then echo "ok  $1: $3"
  else echo "DIFFERS  $1: want '$2', got '$3'" >&2; exit 1; fi
}

T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT
cp ch15/toy.fa ch15/genome.fa "$T"/
R1=$PWD/data/raw/SRR6357070_1.fastq.gz
BOOK=$PWD

echo "seqkit: $(seqkit version)"
echo "seqtk: $(seqtk 2>&1 | grep Version)"
echo "samtools: $(samtools --version | head -1)"
cd "$T"

# Row 1, take a region: the same header and bases
a=$(seqkit faidx genome.fa I:121-130 2> /dev/null | tr '\n' ' ')
b=$(samtools faidx genome.fa I:121-130 | tr '\n' ' ')
expect "seqkit faidx I:121-130" ">I:121-130 ACCCTCCATT " "$a"
expect "samtools faidx I:121-130" "$a" "$b"

# Row 2, keep the sequences in a list: both match the ID (up to the
# first space) and keep the whole header
printf 's1\n' > ids.txt
a=$(seqkit grep -f ids.txt toy.fa 2> /dev/null | tr '\n' ' ')
b=$(seqtk subseq toy.fa ids.txt | tr '\n' ' ')
expect "seqkit grep -f (s1)" ">s1 some description ACGTNNacgtAC " "$a"
expect "seqtk subseq (s1)" "$a" "$b"
printf 's2\n' > ids.txt
a=$(seqkit grep -f ids.txt toy.fa 2> /dev/null | tr '\n' ' ')
b=$(seqtk subseq toy.fa ids.txt | tr '\n' ' ')
expect "seqkit grep -f (s2)" ">s2 GG " "$a"
expect "seqtk subseq (s2)" "$a" "$b"

# Row 3, FASTQ to FASTA: byte for byte the same (101-base reads, one
# line each in both)
a=$(seqkit fq2fa "$R1" 2> /dev/null | md5sum | cut -d ' ' -f 1)
b=$(seqtk seq -A "$R1" | md5sum | cut -d ' ' -f 1)
expect "seqtk seq -A = seqkit fq2fa" "$a" "$b"
expect "FASTA lines" "100000" "$(seqtk seq -A "$R1" | wc -l | tr -d ' ')"

# Row 4, reverse complement; and the If-you-swap line: seqkit's -r alone
# only reverses. (seqkit -p prints a [WARN] on stderr recommending -t;
# -t dna swaps it for an [INFO]. Neither changes the output.)
a=$(seqkit seq -r -p toy.fa 2> /dev/null | tr '\n' ' ')
b=$(seqtk seq -r toy.fa | tr '\n' ' ')
expect "seqkit seq -r -p" ">s1 some description GTacgtNNACGT >s2 CC " "$a"
expect "seqtk seq -r" "$a" "$b"
expect "seqkit seq -r (reverse only)" ">s1 some description CAtgcaNNTGCA >s2 GG " \
  "$(seqkit seq -r toy.fa 2> /dev/null | tr '\n' ' ')"

# Row 5, count reads and bases
a=$(seqkit stats -T "$R1" | tail -1 | cut -f 4,5 | tr '\t' ' ')
b=$(seqtk size "$R1" | tr '\t' ' ')
expect "seqkit stats (reads, bases)" "50000 5050000" "$a"
expect "seqtk size" "$a" "$b"

# The sentence after the tabs: pysam's FastxFile splits the header as
# Biopython does. pysam is in the book environment, not this one.
cd "$BOOK"
if pixi run --manifest-path "$BOOK/pixi.toml" python -c 'import pysam' 2> /dev/null; then
  got=$(pixi run --manifest-path "$BOOK/pixi.toml" python -c '
import pysam
with pysam.FastxFile("ch15/toy.fa") as f:
    print(";".join(f"{r.name}|{r.comment}|{len(r.sequence)}" for r in f))')
  expect "pysam FastxFile name|comment|length" \
    "s1|some description|12;s2|None|2" "$got"
else
  echo "skipped  pysam (not in the book environment here)"
fi

echo "All values match the box."
