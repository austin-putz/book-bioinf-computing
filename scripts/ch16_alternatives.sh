#!/usr/bin/env bash
# ch16_alternatives.sh -------------------------------------------------------
# Reproduces the HISAT2 numbers Chapter 16 shows (the Alternatives box
# "aligning RNA-seq reads" and the MAPQ section): HISAT2's overall
# alignment rate on SRR6357070, the MAPQ it gives the chapter's read
# SRR6357070.25017281, its MAPQ values, and what `samtools view -c -q`
# keeps from STAR's BAM and from HISAT2's. Stops at the first value that
# differs from the one in the chapter.
#
# Run from the reader's project folder (~/bioinf-computing), after
# Chapter 16's src/08_align.sh has made results/align/SRR6357070.sorted.bam:
#
#   pixi run --manifest-path <book repo>/scripts/alternatives/pixi.toml \
#     bash <book repo>/scripts/ch16_alternatives.sh
#
# These aligners are not in the book environment (STYLE-GUIDE §3:
# alternatives are read-only); they come from scripts/alternatives/pixi.toml.
# Indexes, SAMs and BAMs go in a temporary folder, deleted at the end
# (about 10 seconds, Intel Mac). Default settings throughout: the point
# is what each aligner writes when run as most people run it.
#
# Run 2026-12-17 on osx-64: HISAT2 2.2.3, minimap2 2.31, BWA 0.7.19,
# Bowtie2 2.5.5, Picard 3.5.0, samtools 1.24, seqkit 2.14.0; sambamba
# 1.0.1 on linux-64 (Docker on the same Mac). STAR BAM from
# STAR 2.7.11b. Code: MIT (LICENSE-CODE).
set -euo pipefail
[[ -f pixi.toml && -f results/align/SRR6357070.sorted.bam ]] || {
  echo "run from ~/bioinf-computing, after src/08_align.sh" >&2; exit 1; }

expect() {   # what want got: print, and stop if they differ
  if [[ $2 == "$3" ]]; then echo "ok  $1: $3"
  else echo "DIFFERS  $1: want '$2', got '$3'" >&2; exit 1; fi
}

T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT
STAR_BAM=results/align/SRR6357070.sorted.bam

echo "hisat2: $(hisat2 --version | head -1)"
echo "samtools: $(samtools --version | head -1)"

# The index: HISAT2 builds its own from genome.fa (STAR's cannot be used)
hisat2-build -q data/ref/genome.fa "$T/genome"

# Align with the defaults; the summary goes to stderr
hisat2 -x "$T/genome" \
  -1 data/raw/SRR6357070_1.fastq.gz -2 data/raw/SRR6357070_2.fastq.gz \
  -S "$T/hisat2.sam" 2> "$T/summary.txt"
cat "$T/summary.txt"
samtools sort -o "$T/hisat2.bam" "$T/hisat2.sam" 2> /dev/null
samtools index "$T/hisat2.bam"

expect "overall alignment rate" "80.33% overall alignment rate" \
  "$(tail -1 "$T/summary.txt")"

# The chapter's read: first mate (flag 99), its position and MAPQ
star_rec=$(samtools view "$STAR_BAM" I:164478-164567 \
  | awk '$1 == "SRR6357070.25017281" && $2 == 99' | cut -f 1-6)
hisat_rec=$(samtools view "$T/hisat2.bam" I:164478-164567 \
  | awk '$1 == "SRR6357070.25017281" && $2 == 99' | cut -f 1-6)
echo "STAR:   $star_rec"
echo "HISAT2: $hisat_rec"
expect "STAR: position and MAPQ" "164478 255" "$(echo "$star_rec" | cut -f 4,5 | tr '\t' ' ')"
expect "HISAT2: position and MAPQ" "164478 60" "$(echo "$hisat_rec" | cut -f 4,5 | tr '\t' ' ')"

# HISAT2's MAPQ values (STAR's are 255, 3, 1, 0)
echo "HISAT2 MAPQ values (count, value):"
samtools view "$T/hisat2.bam" | cut -f 5 | sort | uniq -c | sort -k1,1nr
expect "HISAT2 MAPQ values" "0 1 60" \
  "$(samtools view "$T/hisat2.bam" | cut -f 5 | sort -n -u | tr '\n' ' ' | sed 's/ $//')"

# One filter, two BAMs
expect "STAR BAM, -q 255" 81790 "$(samtools view -c -q 255 "$STAR_BAM")"
expect "HISAT2 BAM, -q 255" 0 "$(samtools view -c -q 255 "$T/hisat2.bam")"
expect "HISAT2 BAM, -q 60" 79498 "$(samtools view -c -q 60 "$T/hisat2.bam")"

# minimap2: takes the genome FASTA itself; splice:sr is its preset for
# short RNA-seq reads (splice: long reads)
echo "minimap2: $(minimap2 --version)"
minimap2 -ax splice:sr data/ref/genome.fa \
  data/raw/SRR6357070_1.fastq.gz data/raw/SRR6357070_2.fastq.gz \
  2> /dev/null | samtools sort -o "$T/minimap2.bam" 2> /dev/null
samtools index "$T/minimap2.bam"
mm_rec=$(samtools view "$T/minimap2.bam" I:164478-164567 \
  | awk '$1 == "SRR6357070.25017281" && $2 == 99' | cut -f 1-6)
echo "minimap2: $mm_rec"
expect "minimap2: position and MAPQ" "164478 60" "$(echo "$mm_rec" | cut -f 4,5 | tr '\t' ' ')"
expect "minimap2: lowest and highest MAPQ" "0 60" \
  "$(samtools view "$T/minimap2.bam" | cut -f 5 | sort -n -u | sed -n '1p;$p' | tr '\n' ' ' | sed 's/ $//')"

# BWA and Bowtie2 on the spliced pair (both mates cross a 366-base intron)
read=SRR6357070.42692509
seqkit grep -p "$read" data/raw/SRR6357070_1.fastq.gz > "$T/r1.fq"
seqkit grep -p "$read" data/raw/SRR6357070_2.fastq.gz > "$T/r2.fq"
cp data/ref/genome.fa "$T/g.fa"
bwa index "$T/g.fa" 2> /dev/null
bowtie2-build -q "$T/g.fa" "$T/g"
echo "BWA $(bwa 2>&1 | grep Version), $(bowtie2 --version | head -1 | sed 's/.* version/Bowtie2/')"
bwa_recs=$(bwa mem "$T/g.fa" "$T/r1.fq" "$T/r2.fq" 2> /dev/null | grep -v '^@' | cut -f 1-6)
bt2_recs=$(bowtie2 -x "$T/g" -1 "$T/r1.fq" -2 "$T/r2.fq" 2> /dev/null | grep -v '^@' | cut -f 1-6)
printf 'BWA:\n%s\nBowtie2:\n%s\n' "$bwa_recs" "$bt2_recs"
expect "BWA: flag, position, CIGAR" "81 142619 49S52M|2129 142204 50M51H|161 142176 78M23S" \
  "$(echo "$bwa_recs" | awk '{printf "%s%s %s %s", (NR>1?"|":""), $2, $4, $6}')"
expect "Bowtie2: flags, CIGARs" "77 *|141 *" \
  "$(echo "$bt2_recs" | awk '{printf "%s%s %s", (NR>1?"|":""), $2, $6}')"

# The sort box. Input: a copy of the STAR BAM sorted by name
samtools sort -n -o "$T/byname.bam" "$STAR_BAM"
recs=$(samtools view -c "$STAR_BAM")
expect "STAR BAM records" 103232 "$recs"
sorted_set=$(samtools view "$STAR_BAM" | cut -f 1-4 | sort | md5sum)
check_sorted() {   # label bam: header, records, the same set, region count
  expect "$1: header" "SO:coordinate" \
    "$(samtools view -H "$2" | head -1 | tr '\t' '\n' | grep '^SO:')"
  expect "$1: records" "$recs" "$(samtools view -c "$2")"
  expect "$1: same records, same positions" "$sorted_set" \
    "$(samtools view "$2" | cut -f 1-4 | sort | md5sum)"
  expect "$1: I:164000-165000" 13267 "$(samtools view -c "$2" I:164000-165000)"
}
names() { samtools view "$1" | cut -f 1 | uniq | head -2 | tr '\n' ' ' | sed 's/ $//'; }
expect "samtools sort -n: first names (natural order)" \
  "SRR6357070.1097 SRR6357070.1367" "$(names "$T/byname.bam")"
samtools sort -N -o "$T/byname_N.bam" "$STAR_BAM"
expect "samtools sort -N: first names (as text)" \
  "SRR6357070.10000071 SRR6357070.1000054" "$(names "$T/byname_N.bam")"

# Picard: index only on request, named out.bai (not out.bam.bai)
echo "Picard $(picard SortSam --version 2>&1 | tail -1)"
picard SortSam -I "$T/byname.bam" -O "$T/picard.bam" \
  -SORT_ORDER coordinate -CREATE_INDEX true 2> /dev/null
expect "Picard: index files" "picard.bai" "$(cd "$T" && ls picard.ba*i)"
check_sorted Picard "$T/picard.bam"
picard SortSam -I "$T/picard.bam" -O "$T/picard_n.bam" -SORT_ORDER queryname 2> /dev/null
expect "Picard queryname: first names" \
  "SRR6357070.10000071 SRR6357070.1000054" "$(names "$T/picard_n.bam")"

# sambamba: writes the index itself, named out.bam.bai
SB=(pixi run --manifest-path "$(dirname "$0")/alternatives/pixi.toml" -e sambamba sambamba)
if "${SB[@]}" --version > /dev/null 2>&1; then
  "${SB[@]}" --version 2>&1 | grep -m1 '^sambamba'
  "${SB[@]}" sort -o "$T/sb.bam" "$T/byname.bam" > /dev/null 2>&1
  expect "sambamba: index files" "sb.bam.bai" "$(cd "$T" && ls sb.ba*i)"
  check_sorted sambamba "$T/sb.bam"
  "${SB[@]}" sort -n -o "$T/sb_n.bam" "$T/sb.bam" > /dev/null 2>&1
  expect "sambamba -n: first names" \
    "SRR6357070.10000071 SRR6357070.1000054" "$(names "$T/sb_n.bam")"
else
  echo "SKIP sambamba: it does not run here (Intel Mac); run on Linux, see the header"
fi

echo "All Chapter 16 alternatives values match."
