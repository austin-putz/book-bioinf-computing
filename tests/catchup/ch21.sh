#!/usr/bin/env bash
# After Chapter 20: the SRA Toolkit in its own environment, NCBI's
# datasets and jq in the book environment, and the second shared
# reference (whole yeast genome and genes, Ensembl release 116), checked
# and read-only. The first reference and the data/ref link are unchanged.
# No calls to Ensembl's, NCBI's, or ENA's services: the script has already
# downloaded the four pinned files. Then Chapter 21's first command.
# shellcheck source=tests/catchup/_lib.sh
source "$(dirname "$0")/_lib.sh"
shared=$(cd -P data/ref && cd .. && pwd)
new=$shared/yeast_R64-1-1_ensembl116
fa=$new/Saccharomyces_cerevisiae.R64-1-1.dna.toplevel.fa.gz

step "Chapter 20's tools start"
pixi run -e sra prefetch --version | grep -q ': 3\.4\.'
pixi run -e sra fasterq-dump --version > /dev/null
pixi run datasets --version | grep -q 'version: 18\.'
pixi run jq --version > /dev/null
pixi run Rscript --vanilla -e 'stopifnot(jsonlite::fromJSON("[1,2]") == 1:2)'

step "The Ensembl reference: four checksums, README, read-only"
[[ $(cd "$new" && md5sum -c checksums.md5 2> /dev/null | wc -l) -eq 4 ]]
(cd "$new" && md5sum -c --quiet checksums.md5)
grep -q '^# Yeast reference, Ensembl release 116' "$new/README.md"
cannot_write "$new"

step "Section 3: its chromosome I is the book's genome"
digest() { pixi run seqkit fx2tab -n -i -s -I "$1" | awk '$1 == "I" { print $2 }'; }
[[ $(digest "$fa") == 6681ac2f62509cfc220d78751b8dc524 ]]
[[ $(digest data/ref/genome.fa) == 6681ac2f62509cfc220d78751b8dc524 ]]
[[ $(pixi run seqkit seq -n -i "$fa" | wc -l) -eq 17 ]]

step "The project still uses the test reference"
[[ $(basename "$(cd -P data/ref && pwd)") == yeast_R64-1-1_test ]]
(cd data/ref && md5sum -c --quiet checksums.md5)

step "Chapter 21's first command: the project's repository"
git status --short > /dev/null
