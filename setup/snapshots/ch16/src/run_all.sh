#!/usr/bin/env bash
# run_all.sh: run the pipeline steps listed below in order; stop at the
# first failure. (04-07 are analyses you run by themselves, not steps.)
# Run from the project folder:  pixi run bash src/run_all.sh
# Log: logs/run_all_<date>_XXXX.log (01 also keeps its own log)
set -euo pipefail
# Stop unless run from the project folder (it holds pixi.toml)
[[ -f pixi.toml ]] || { echo "run from the project folder" >&2; exit 1; }
mkdir -p logs
# A new log file, named with the date and time (mktemp: unique)
log="$(mktemp "logs/run_all_$(date +%Y-%m-%dT%H%M%S)_XXXX.log")"
# Each step in order; 2>&1 | tee: all output to screen and log
{
  bash src/01_count_reads.sh
  bash src/02_gtf_summary.sh
  bash src/08_align.sh
} 2>&1 | tee "$log"
