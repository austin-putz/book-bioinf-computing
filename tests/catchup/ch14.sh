#!/usr/bin/env bash
# After Chapter 13: its Python packages in the book environment, the
# supplied script (run as the chapter's Outcome check), the VS Code
# settings, and the job script; then Chapter 14's first command.
# shellcheck source=tests/catchup/_lib.sh
source "$(dirname "$0")/_lib.sh"
step "the book environment has Chapter 13's Python packages"
pixi run python -c 'import pandas, matplotlib, seaborn, Bio, pysam, ipykernel'
step "Chapter 13's files are in place"
grep -q '"python.defaultInterpreterPath"' .vscode/settings.json
grep -q 'pixi run python src/05_read_quality.py' jobs/05_read_quality.sbatch
step "Chapter 13's check: the script in a fresh Python, from the project folder"
out=$(pixi run python src/05_read_quality.py 2>&1)
grep -qx 'SRR6357070_1.fastq.gz: 50000 reads; mean of per-read mean base quality 35.21 (Phred); mean per-read GC 40.25%' <<<"$out"
[[ -s results/read_quality_SRR6357070_1.png ]]
[[ $(wc -l < results/read_quality_SRR6357070_1.tsv) -eq 50001 ]]
has_md5 results/read_quality_SRR6357070_1.tsv 9400ad7be7e0fde59c7e5bb06804b10b
rm -f results/read_quality_SRR6357070_1.tsv results/read_quality_SRR6357070_1.png
step "Chapter 14's first command: samples.tsv read in R and in Python (four runs, five columns)"
[[ $(pixi run Rscript --vanilla -e 'cat(dim(readr::read_tsv("data/meta/samples.tsv", show_col_types = FALSE)))') == "4 5" ]]
[[ $(pixi run python -c 'import pandas as pd; print(pd.read_csv("data/meta/samples.tsv", sep="\t").shape)') == "(4, 5)" ]]
