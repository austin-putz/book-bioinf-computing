#!/usr/bin/env bash
# Chapter 9 (laptop) starts from the Chapter 8 project and repository.
# shellcheck source=tests/catchup/_lib.sh
source "$(dirname "$0")/_lib.sh"
step "Chapter 8's scripts, and run_all gives the MD5s Chapter 9 prints (L1527-1528)"
has_md5 src/01_count_reads.sh f28575917774e7916b14362989eeed68
pixi run bash src/run_all.sh
has_md5 results/gtf_feature_counts.tsv 3b9c2b4c499d85a7e70aaf3faaef3c99
has_md5 results/read_counts.tsv e1d81de77934f7ab7b44bf72b7520b32
step "a git repository; with a git identity, one commit and a clean tree"
test -d .git
if [[ -n $(git config user.email) ]]; then
  git log --oneline -1
  [[ -z $(git status --porcelain) ]]
fi
