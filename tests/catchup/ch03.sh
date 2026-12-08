#!/usr/bin/env bash
# Chapter 3 starts with the book environment and both reads in ch01/.
# shellcheck source=tests/catchup/_lib.sh
source "$(dirname "$0")/_lib.sh"
step "pixi run seqkit version (Ch 3 runs seqkit through pixi)"
pixi run seqkit version
step "the two FASTQs in ch01/ (Ch 3 L284 moves them)"
has_md5 ch01/SRR6357070_1.fastq.gz d19f3c7a8b4016fa641458257b99a1a1
has_md5 ch01/SRR6357070_2.fastq.gz d126cc66ed169f69af2c07da0dd73e02
