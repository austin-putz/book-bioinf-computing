#!/usr/bin/env bash
#SBATCH --job-name=05_read_quality
#SBATCH --account=<project>       # SCINet; Nova: delete this line
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=2G
#SBATCH --time=00:15:00
#SBATCH --output=logs/%x_%j.out   # %x job name, %j job ID
# Strict mode: stop at an error, an unset variable, a failed pipe
set -euo pipefail
# Plots without a screen: matplotlib draws straight to files
export MPLBACKEND=Agg
# Set by SLURM in a job; "local" with plain bash (:- gives a default)
job_id=${SLURM_JOB_ID:-local}
echo "job $job_id on $(hostname), started $(date)"
# The supplied script, with the book environment's Python
pixi run python src/05_read_quality.py
echo "job $job_id finished $(date)"
