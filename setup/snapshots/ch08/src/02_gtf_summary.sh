#!/usr/bin/env bash
# 02_gtf_summary.sh: count the feature types in the reference annotation.
# Run from the project folder:  pixi run bash src/02_gtf_summary.sh
# Input:  data/ref/genes.gtf.gz
# Output: results/gtf_feature_counts.tsv (feature, count; most common first)
set -euo pipefail

log() { printf '[%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$*" >&2; }
die() { log "ERROR: $*"; exit 1; }

[[ -f pixi.toml ]] || die "run from the project folder"

gtf="data/ref/genes.gtf.gz"
out="results/gtf_feature_counts.tsv"
[[ -s "$gtf" ]] || die "missing or empty: $gtf"

mkdir -p results
log "start; input md5: $(md5sum "$gtf")"
{
  printf 'feature\tcount\n'
  gunzip -c "$gtf" | cut -f3 | sort | uniq -c | sort -k1,1nr \
    | awk -v OFS='\t' '{print $2, $1}'
} > "$out.tmp"
mv "$out.tmp" "$out"
log "wrote $out ($(( $(wc -l < "$out") - 1 )) feature types)"
log "output md5: $(md5sum "$out")"
