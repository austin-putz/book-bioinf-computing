#!/usr/bin/env bash
#SBATCH --job-name=08_align
#SBATCH --account=<project>       # SCINet; Nova: delete this line
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=4         # STAR and samtools threads (the script reads it)
#SBATCH --mem=4G                  # peak was 0.6 GB; sort -m is per thread
#SBATCH --time=00:30:00
#SBATCH --output=logs/%x_%j.out   # %x job name, %j job ID
set -euo pipefail
job_id=${SLURM_JOB_ID:-local}     # set by SLURM in a job; "local" with plain bash
echo "job $job_id on $(hostname), started $(date)"
echo "temporary files in TMPDIR=${TMPDIR:-unset}"
pixi run bash src/08_align.sh
echo "job $job_id finished $(date)"
