#!/usr/bin/env bash
# After Chapter 12: its count tables (checked, read-only), the count
# metadata, the summary script, the report and the project's _quarto.yml;
# the R packages in the book environment; and Chapter 13's first command.
# shellcheck source=tests/catchup/_lib.sh
source "$(dirname "$0")/_lib.sh"
step "the book environment has Chapter 12's R packages"
pixi run Rscript -e 'for (p in c("readr", "dplyr", "tibble", "tidyr", "ggplot2", "knitr", "rmarkdown", "reprex", "languageserver", "httpgd", "later")) library(p, character.only = TRUE)'
pixi run quarto --version
step "data/counts/ is intact and read-only"
(cd data/counts && md5sum -c checksums.md5)
cannot_write data/counts
has_md5 data/meta/count_samples.tsv 990d7d9b1713976737678b4f2e839db6
step "Chapter 12's check: the script in a fresh R, then the report"
out=$(pixi run Rscript --vanilla src/04_count_summary.R 2>&1)
grep -qx 'read 124 genes x 5 samples' <<<"$out"
grep -qx 'count columns found in data/meta/count_samples.tsv: 5 of 5, no duplicates: OK' <<<"$out"
has_md5 results/library_sizes.tsv 0e7923422ad761de39352a9176ed1630
[[ $(awk -F'\t' 'NR > 1 {s += $2} END {print s}' data/counts/gene_counts.tsv) == 84365 ]]
pixi run quarto render reports/count_summary.qmd
grep -q 'data:image/png;base64' reports/count_summary.html
rm -rf results/library_sizes.tsv results/library_sizes.png reports/count_summary.html reports/count_summary_files .quarto
step "Chapter 13's first command"
pixi run python --version
