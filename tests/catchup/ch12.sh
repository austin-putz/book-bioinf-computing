#!/usr/bin/env bash
# shellcheck disable=SC2016  # $(...) in single quotes runs in pixi's bash, on purpose
# After Chapter 11: the same state as Chapter 11's start (Chapter 11
# adds nothing to the project); its commands, and R and Python on the data.
# shellcheck source=tests/catchup/_lib.sh
source "$(dirname "$0")/_lib.sh"
fq=data/raw/SRR6357070_1.fastq.gz
step "Chapter 11's check: file sees the environment's programs and Chapter 8's script"
pixi run bash -c 'file -L "$(command -v seqkit)" "$(command -v R)" "$(command -v python)"'
pixi run bash -c 'file -L "$(command -v R)"' | grep -q 'shell script'
file src/01_count_reads.sh | grep -q 'shell script'
[[ $(head -n 1 src/01_count_reads.sh) == '#!/usr/bin/env bash' ]]
step "the read count in AWK, R, and Python is 50000"
[[ $(zcat < "$fq" | awk 'END { print NR / 4 }') == 50000 ]]
[[ $(pixi run Rscript -e "cat(length(readLines(gzfile(\"$fq\"))) / 4, \"\n\")") == '50000 ' ]]
[[ $(pixi run python -c "import gzip; print(sum(1 for _ in gzip.open(\"$fq\", \"rt\")) / 4)") == 50000.0 ]]
step "R reads the project's sample sheet"
pixi run Rscript -e 'x <- read.delim("data/meta/samples.tsv"); stopifnot(nrow(x) >= 1)'
