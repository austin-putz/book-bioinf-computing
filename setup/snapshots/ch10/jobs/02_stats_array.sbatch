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
# Test without SLURM:  SLURM_ARRAY_TASK_ID=1 bash jobs/02_stats_array.sbatch --dry-run
set -euo pipefail
task=${SLURM_ARRAY_TASK_ID:?run with sbatch --array, or set it to test}
threads=${SLURM_CPUS_PER_TASK:-1}
row=$(awk -F '\t' -v n="$task" 'NR == n + 1' data/meta/reads.tsv)
[ -n "$row" ] || { echo "no row $task in data/meta/reads.tsv" >&2; exit 1; }
run=$(cut -f 2 <<< "$row")
fq=$(cut -f 3 <<< "$row")
[ -r "$fq" ] || { echo "cannot read $fq" >&2; exit 1; }
echo "task $task: run $run, file $fq, $threads threads, on $(hostname)"
if [ "${1:-}" = "--dry-run" ]; then exit 0; fi
mkdir -p results
pixi run seqkit stats -j "$threads" -T "$fq" > "results/stats_${run}.tsv.tmp"
[[ $(wc -l < "results/stats_${run}.tsv.tmp") -eq 2 ]] || { echo "expected one stats row for $run" >&2; exit 1; }
mv "results/stats_${run}.tsv.tmp" "results/stats_${run}.tsv"
echo "task $task finished $(date)"
