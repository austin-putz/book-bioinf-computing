#!/usr/bin/env bash
#SBATCH --job-name=04_count_summary
#SBATCH --account=<project>       # SCINet; Nova: delete this line
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=2G
#SBATCH --time=00:10:00
#SBATCH --output=logs/%x_%j.out   # %x job name, %j job ID
# Strict mode: stop at an error, an unset variable, a failed pipe
set -euo pipefail
# Set by SLURM in a job; "local" with plain bash (:- gives a default)
job_id=${SLURM_JOB_ID:-local}
echo "job $job_id on $(hostname), started $(date)"
# The supplied R script, in a fresh R, in the book environment
pixi run Rscript --vanilla src/04_count_summary.R
echo "job $job_id finished $(date)"
