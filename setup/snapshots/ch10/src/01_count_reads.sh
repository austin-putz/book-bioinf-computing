#!/usr/bin/env bash
# 01_count_reads.sh: check the raw FASTQ files, then count their reads.
# Run from the project folder:  pixi run bash src/01_count_reads.sh
set -euo pipefail
[[ -f pixi.toml ]] || { echo "run from the project folder" >&2; exit 1; }

mkdir -p results logs
log="$(mktemp "logs/01_count_reads_$(date +%Y-%m-%dT%H%M%S)_XXXX.log")"

{
  echo "started:  $(date "+%Y-%m-%d %H:%M:%S %z")"
  echo "host:     $(hostname)"
  echo "script:   $(md5sum src/01_count_reads.sh)"
  echo "seqkit:   $(seqkit version)"
  echo "checking inputs against data/raw/checksums.md5:"
  (cd data/raw && md5sum -c checksums.md5)
  echo "command:  seqkit stats -T data/raw/*.fastq.gz"
  fastqs=(data/raw/*.fastq.gz)
  seqkit stats --quiet -T "${fastqs[@]}" > results/read_counts.tsv.tmp
  [[ $(wc -l < results/read_counts.tsv.tmp) -eq $(( ${#fastqs[@]} + 1 )) ]] ||
    { echo "read_counts: expected a header and ${#fastqs[@]} rows" >&2; exit 1; }
  mv results/read_counts.tsv.tmp results/read_counts.tsv
  echo "output:   $(md5sum results/read_counts.tsv)"
  echo "finished: $(date "+%Y-%m-%d %H:%M:%S %z")"
} 2>&1 | tee "$log"
