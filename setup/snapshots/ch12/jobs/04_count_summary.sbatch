#!/usr/bin/env bash
#SBATCH --job-name=04_count_summary
#SBATCH --account=<project>       # SCINet; Nova: delete this line
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=2G
#SBATCH --time=00:10:00
#SBATCH --output=logs/%x_%j.out   # %x job name, %j job ID
set -euo pipefail
job_id=${SLURM_JOB_ID:-local}     # set by SLURM in a job; "local" with plain bash
echo "job $job_id on $(hostname), started $(date)"
pixi run Rscript --vanilla src/04_count_summary.R
echo "job $job_id finished $(date)"
