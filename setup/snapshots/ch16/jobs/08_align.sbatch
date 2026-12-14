#!/usr/bin/env bash
#SBATCH --job-name=08_align
#SBATCH --account=<project>       # SCINet; Nova: delete this line
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=4         # threads for STAR and samtools
#SBATCH --mem=4G                  # peak was 0.6 GB; sort -m is per thread
#SBATCH --time=00:30:00
#SBATCH --output=logs/%x_%j.out   # %x job name, %j job ID
# Strict mode: stop at an error, an unset variable, a failed pipe
set -euo pipefail
# Set by SLURM in a job; "local" with plain bash (:- gives a default)
job_id=${SLURM_JOB_ID:-local}
echo "job $job_id on $(hostname), started $(date)"
echo "temporary files in TMPDIR=${TMPDIR:-unset}"
# This chapter's script, run in the book environment
pixi run bash src/08_align.sh
echo "job $job_id finished $(date)"
