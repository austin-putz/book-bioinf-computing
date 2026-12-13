#!/usr/bin/env bash
# The request: sbatch reads these #SBATCH lines; bash skips them
#SBATCH --job-name=ch10_staging
#SBATCH --account=<project>       # SCINet; Nova: delete this line
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=1G
#SBATCH --time=00:05:00
#SBATCH --output=logs/%x_%j.out
# Strict mode: stop at an error, an unset variable, a failed pipe
set -euo pipefail
# A job starts in the folder you submitted from: the project
project=$PWD
# Output paths are absolute, set before anything changes folder
out="$project/results/sorted_counts.tsv"
# ${TMPDIR:?message}: TMPDIR's value, or stop with this message
tmp_root=${TMPDIR:?TMPDIR is not set}
# This job's own folder, named by job ID ("local" outside a job);
# mktemp -d fills in XXXX, so two jobs never collide
work=$(mktemp -d "$tmp_root/ch10_${SLURM_JOB_ID:-local}_XXXX")
echo "work folder: $work on $(hostname)"
cp "$project/results/read_counts.tsv" "$work/"
# LC_ALL=C: byte order; -T: sort's temporary files go in $work;
# -t $'\t': tabs; -k4,4n: sort on column 4 (num_seqs), as numbers
LC_ALL=C sort -T "$work" -t $'\t' -k4,4n "$work/read_counts.tsv" > "$work/sorted.tsv"
# Disk checks stay inside the job's own folder
du -sh "$work"
# Back to project storage through a .tmp name, then renamed
cp "$work/sorted.tsv" "$out.tmp" && mv "$out.tmp" "$out"
# Remove only the folder this job made, never all of $TMPDIR
rm -rf "$work"
# Prove it is gone; || true: ls's error does not stop the job
ls "$work" || true
echo "done: $(wc -l < "$out") lines in $out"
