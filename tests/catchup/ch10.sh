#!/usr/bin/env bash
# Chapter 10 (cluster) reads results/read_counts.tsv in its staging job
# (L447-470) and runs src/01_count_reads.sh in a job script.
# shellcheck source=tests/catchup/_lib.sh
source "$(dirname "$0")/_lib.sh"
step "the staging job's script, run without SLURM, reads results/read_counts.tsv"
TMPDIR=$(mktemp -d) bash "$BOOK_REPO/setup/snapshots/ch10/jobs/ch10_staging.sbatch"
[[ $(wc -l < results/sorted_counts.tsv) -eq 3 ]]
step "the job script's command: pixi run bash src/01_count_reads.sh"
pixi run bash src/01_count_reads.sh
