#!/usr/bin/env bash
#SBATCH --job-name=01_count_reads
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
# seqkit's threads = the CPUs asked for (1 outside a job)
export SEQKIT_THREADS=${SLURM_CPUS_PER_TASK:-1}
echo "job $job_id on $(hostname), started $(date)"
# Chapter 8's script, run in the book environment
pixi run bash src/01_count_reads.sh
echo "job $job_id finished $(date)"
