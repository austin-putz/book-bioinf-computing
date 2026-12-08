#!/usr/bin/env bash
# After Chapter 10: eight FASTQs, four runs in the tables, the job scripts.
# shellcheck source=tests/catchup/_lib.sh
source "$(dirname "$0")/_lib.sh"
step "all eight FASTQs pass md5sum -c"
(cd data/raw && md5sum -c checksums.md5)
[[ $(wc -l < data/raw/checksums.md5) -eq 8 ]]
step "four runs in data/meta/reads.tsv; the array job's dry run finds row 4"
[[ $(wc -l < data/meta/reads.tsv) -eq 5 ]]
SLURM_ARRAY_TASK_ID=4 bash jobs/02_stats_array.sbatch --dry-run
step "src/01_count_reads.sh is Chapter 10's and counts all eight files"
has_md5 src/01_count_reads.sh 8398b37e869d0d823558dcac1721c122
pixi run bash src/01_count_reads.sh
[[ $(wc -l < results/read_counts.tsv) -eq 9 ]]
