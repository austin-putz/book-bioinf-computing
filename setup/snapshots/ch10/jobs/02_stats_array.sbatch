#!/usr/bin/env bash
#SBATCH --job-name=02_stats_array
#SBATCH --account=<project>       # SCINet; Nova: delete this line
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=2
#SBATCH --mem=2G
#SBATCH --time=00:10:00
#SBATCH --output=logs/%x_%A_%a.out   # %A array job ID, %a task number
# One task per run in data/meta/reads.tsv (line 1 is the header).
# Test without SLURM:
#   SLURM_ARRAY_TASK_ID=1 bash jobs/02_stats_array.sbatch --dry-run
# Strict mode: stop at an error, an unset variable, a failed pipe
set -euo pipefail
# SLURM sets the task number in each task; without it, :? stops
# the script with a message that says how to test
task=${SLURM_ARRAY_TASK_ID:?run with sbatch --array, or set it to test}
# The CPU request, passed to seqkit below; 1 when testing
threads=${SLURM_CPUS_PER_TASK:-1}
# Task n takes line n + 1, as line 1 is the header; -F '\t': fields
# split on tabs; -v n=: the task number; NR: the line number
row=$(awk -F '\t' -v n="$task" 'NR == n + 1' data/meta/reads.tsv)
# Past the last row awk prints nothing and exits 0; -n: not empty,
# else (||) print to standard error (>&2) and stop
[ -n "$row" ] || { echo "no row $task in data/meta/reads.tsv" >&2; exit 1; }
# <<< hands the row to cut; -f 2: the second tab-separated field
run=$(cut -f 2 <<< "$row")
fq=$(cut -f 3 <<< "$row")
# -r: the file in the table can be read; if not, stop early
[ -r "$fq" ] || { echo "cannot read $fq" >&2; exit 1; }
echo "task $task: run $run, file $fq, $threads threads, on $(hostname)"
# With --dry-run as the first argument ($1), stop after the checks
if [ "${1:-}" = "--dry-run" ]; then exit 0; fi
mkdir -p results
# Each task writes its own output, named by run, through a .tmp name;
# read 1 only, to keep the example small
pixi run seqkit stats -j "$threads" -T "$fq" > "results/stats_${run}.tsv.tmp"
# The result check: a header and one row, or stop
[[ $(wc -l < "results/stats_${run}.tsv.tmp") -eq 2 ]] || { echo "expected one stats row for $run" >&2; exit 1; }
mv "results/stats_${run}.tsv.tmp" "results/stats_${run}.tsv"
echo "task $task finished $(date)"
