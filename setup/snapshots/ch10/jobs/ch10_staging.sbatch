#!/usr/bin/env bash
#SBATCH --job-name=ch10_staging
#SBATCH --account=<project>       # SCINet; Nova: delete this line
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=1G
#SBATCH --time=00:05:00
#SBATCH --output=logs/%x_%j.out
set -euo pipefail
project=$PWD
out="$project/results/sorted_counts.tsv"
tmp_root=${TMPDIR:?TMPDIR is not set}
work=$(mktemp -d "$tmp_root/ch10_${SLURM_JOB_ID:-local}_XXXX")
echo "work folder: $work on $(hostname)"
cp "$project/results/read_counts.tsv" "$work/"
LC_ALL=C sort -T "$work" -t $'\t' -k4,4n "$work/read_counts.tsv" > "$work/sorted.tsv"
du -sh "$work"
cp "$work/sorted.tsv" "$out.tmp" && mv "$out.tmp" "$out"
rm -rf "$work"
ls "$work" || true
echo "done: $(wc -l < "$out") lines in $out"
