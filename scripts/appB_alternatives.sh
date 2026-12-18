#!/usr/bin/env bash
# appB_alternatives.sh -------------------------------------------------------
# Checks the Alternatives box "checking read quality" in Appendix B
# (tbl-alt-read-qc) and its "If you swap" line, on read 1 of SRR6357070:
#   - fastp's Q30 for read 1: 91.682% before filtering, 93.9377% after;
#   - NanoPlot's mean read quality, 26.9, equals seqkit's AvgQual, 26.89
#     (both average error probabilities, Chapter 15's second average);
#   - NanoPlot skips its length-against-quality plots on reads of one
#     length;
#   - FastQC's "Per sequence quality scores" (a mean of the scores per
#     read) peaks at 36.
# Stops at the first value that differs.
#
# Run from the reader's project folder (~/bioinf-computing), which has
# data/raw/SRR6357070_*.fastq.gz:
#
#   pixi run --manifest-path <book repo>/scripts/alternatives/pixi.toml \
#     bash <book repo>/scripts/appB_alternatives.sh
#
# NanoPlot and seqkit come from scripts/alternatives/pixi.toml (STYLE-GUIDE
# §3: alternatives are read-only). FastQC and fastp come from the book's
# own tools environment (setup/pixi.toml, -e tools), as in the cards.
# Everything is written to a temporary folder, deleted at the end.
#
# Run 2026-12-18 on osx-64: FastQC 0.13.0 and fastp 1.4.0 (book tools
# environment), NanoPlot 1.48.0, seqkit 2.14.0. Code: MIT (LICENSE-CODE).
set -euo pipefail
[[ -f pixi.toml && -f data/raw/SRR6357070_1.fastq.gz ]] || {
  echo "run from ~/bioinf-computing, which has data/raw/SRR6357070_1.fastq.gz" >&2; exit 1; }

expect() {   # what want got: print, and stop if they differ
  if [[ $2 == "$3" ]]; then echo "ok  $1: $3"
  else echo "DIFFERS  $1: want '$2', got '$3'" >&2; exit 1; fi
}

REPO=$(cd "$(dirname "$0")/.." && pwd)
tools() { pixi run --manifest-path "$REPO/setup/pixi.toml" -e tools "$@"; }
R1=$PWD/data/raw/SRR6357070_1.fastq.gz
R2=$PWD/data/raw/SRR6357070_2.fastq.gz
T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT
cd "$T"

echo "fastp: $(tools fastp --version 2>&1)"
echo "FastQC: $(tools fastqc --version)"
echo "NanoPlot: $(NanoPlot --version)"
echo "seqkit: $(seqkit version)"

# fastp, as on its card: Q30 of read 1 before and after filtering
tools fastp --thread 2 -i "$R1" -I "$R2" -o t1.fq.gz -O t2.fq.gz \
  --json fp.json --html fp.html 2> fp.log
q30=$(grep -A4 '^Read1 before' fp.log | grep '^Q30' | sed 's/.*(//; s/).*//')
expect "fastp read 1 Q30 before filtering" "91.682%" "$q30"
q30=$(grep -A4 '^Read1 after' fp.log | grep '^Q30' | sed 's/.*(//; s/).*//')
expect "fastp read 1 Q30 after filtering" "93.9377%" "$q30"

# seqkit AvgQual and NanoPlot's mean read quality: the same average
avg=$(seqkit stats -a -T "$R1" | cut -f 17 | tail -1)
expect "seqkit AvgQual" "26.89" "$avg"
NanoPlot --fastq "$R1" -o nano -t 2 > nano.log 2>&1
mean=$(grep '^Mean read quality' nano/NanoStats.txt | tr -s ' ' | cut -d ' ' -f 4)
expect "NanoPlot mean read quality" "26.9" "$mean"
skip=$(grep -c "No variation in 'read lengths', skipping bivariate plots" nano.log)
expect "NanoPlot skips length-against-quality plots" "1" "$skip"

# FastQC: the per-read quality table (mean of the scores) peaks at 36
mkdir fqc
tools fastqc -q --outdir fqc "$R1"
peak=$(unzip -p fqc/SRR6357070_1_fastqc.zip SRR6357070_1_fastqc/fastqc_data.txt |
  awk '/^>>Per sequence quality scores/ {f = 1; next} /^>>END/ {f = 0}
       f && !/^#/ && $2 > max {max = $2; q = $1} END {print q}')
expect "FastQC per sequence quality peak" "36" "$peak"

echo "All values match the box."
