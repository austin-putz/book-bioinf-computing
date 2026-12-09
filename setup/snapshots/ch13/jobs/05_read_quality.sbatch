#!/usr/bin/env bash
#SBATCH --job-name=05_read_quality
#SBATCH --account=<project>       # SCINet; Nova: delete this line
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=2G
#SBATCH --time=00:15:00
#SBATCH --output=logs/%x_%j.out   # %x job name, %j job ID
set -euo pipefail
export MPLBACKEND=Agg             # plots without a screen
job_id=${SLURM_JOB_ID:-local}     # set by SLURM in a job; "local" with plain bash
echo "job $job_id on $(hostname), started $(date)"
pixi run python src/05_read_quality.py
echo "job $job_id finished $(date)"
