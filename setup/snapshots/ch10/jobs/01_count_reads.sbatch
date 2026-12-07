#!/usr/bin/env bash
#SBATCH --job-name=01_count_reads
#SBATCH --account=<project>       # SCINet; Nova: delete this line
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=2G
#SBATCH --time=00:10:00
#SBATCH --output=logs/%x_%j.out   # %x job name, %j job ID
set -euo pipefail
job_id=${SLURM_JOB_ID:-local}     # set by SLURM in a job; "local" with plain bash
export SEQKIT_THREADS=${SLURM_CPUS_PER_TASK:-1}   # seqkit's threads = the CPUs asked for
echo "job $job_id on $(hostname), started $(date)"
pixi run bash src/01_count_reads.sh
echo "job $job_id finished $(date)"
