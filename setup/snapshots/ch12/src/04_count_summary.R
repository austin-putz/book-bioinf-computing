#!/usr/bin/env Rscript
# 04_count_summary.R: per-sample summary of the gene count table.
#   Inputs:  data/counts/gene_counts.tsv  genes x samples, whole counts
#            data/meta/count_samples.tsv  one row per count column
#   Outputs: results/library_sizes.tsv    one row per sample
#            results/library_sizes.png    bar chart of the totals
#   Run from the project folder:
#     pixi run Rscript --vanilla src/04_count_summary.R [count_table.tsv]

suppressPackageStartupMessages({
  library(readr)
  library(dplyr)
  library(tibble)
  library(ggplot2)
})

# --- Settings: change these, not the code below ---------------------
# The count table: gene_id, then one column per sample
counts_file <- "data/counts/gene_counts.tsv"
# One row per count column
meta_file   <- "data/meta/count_samples.tsv"
# Count the genes with at least this many counts
min_count   <- 10
# The summary table, and its bar chart
out_table   <- "results/library_sizes.tsv"
out_plot    <- "results/library_sizes.png"

# An optional argument replaces the count table's path.
# commandArgs(trailingOnly = TRUE): the words after the script's name
args <- commandArgs(trailingOnly = TRUE)
if (length(args) >= 1) counts_file <- args[1]

# --- Read and check -------------------------------------------------
# read_tsv() (readr): read the tab-separated count table
counts <- read_tsv(counts_file, show_col_types = FALSE)
cat("read", nrow(counts), "genes x", ncol(counts) - 1, "samples\n")
# stop() ends the script with this message. || means "or", for
# single values: no rows, or no sample column
if (nrow(counts) == 0 || ncol(counts) < 2) stop("no counts in ", counts_file)
# Every column after gene_id (counts[-1]) must be numeric: vapply()
# runs is.numeric on each column, one TRUE or FALSE per column
if (!all(vapply(counts[-1], is.numeric, logical(1)))) {
  stop("every column after gene_id must be numeric: ", counts_file)
}
# column_to_rownames() (tibble): gene IDs become row names, so the
# matrix holds only numbers
m <- counts |> column_to_rownames("gene_id") |> as.matrix()
# No NA, nothing infinite, nothing below 0, every value whole
if (anyNA(m) || !all(is.finite(m)) || any(m < 0) || any(m != round(m))) {
  stop("counts must be whole numbers, 0 or more, with no NA: ", counts_file)
}
cat("counts: numeric, finite, non-negative, whole: OK\n")

# Every count column needs a row in the metadata. setdiff(a, b):
# what is in a but not in b
meta <- read_tsv(meta_file, show_col_types = FALSE)
missing <- setdiff(colnames(m), meta[["sample"]])
if (length(missing) > 0) {
  stop("count columns with no row in ", meta_file, ": ", paste(missing, collapse = ", "))
}
# No missing and no repeated labels
if (anyNA(meta[["sample"]]) || anyDuplicated(meta[["sample"]]) > 0) {
  stop("missing or duplicated sample labels in ", meta_file)
}
# sep = "": no spaces added between the pieces
cat("count columns found in ", meta_file, ": ", ncol(m), " of ", ncol(m),
    ", no duplicates: OK\n", sep = "")

# --- Summarize ------------------------------------------------------
# colSums(): one total per sample (column)
totals <- colSums(m)
summary_df <- tibble(
  # tibble() (tibble): one row per sample. unname() drops the names
  # colSums() added; m >= min_count is TRUE where a gene has enough
  sample = names(totals),
  total_counts = unname(totals),
  min_count = min_count,
  genes_ge_min_count = unname(colSums(m >= min_count))
)
print(summary_df)

# ggplot() (ggplot2): one bar per sample, its total in thousands
p <- ggplot(summary_df, aes(x = sample, y = total_counts / 1e3)) +
  geom_col() +
  labs(x = NULL, y = "Sum of gene counts (thousands)") +
  theme_minimal()

# --- Write: to a temporary file in the same folder, then rename -----
# tempfile(): an unused name, in the output's folder (dirname())
tmp <- tempfile(tmpdir = dirname(out_table), fileext = ".tsv")
# write_tsv() (readr): write the table as a TSV
write_tsv(summary_df, tmp)
# file.rename() returns FALSE if it failed: then stop
if (!file.rename(tmp, out_table)) stop("could not write ", out_table)
# message(): a note on standard error
message("wrote ", out_table)

tmp <- tempfile(tmpdir = dirname(out_plot), fileext = ".png")
# ggsave() (ggplot2): save the plot; .png picks the format
ggsave(tmp, plot = p, width = 7, height = 4, dpi = 150)
if (!file.rename(tmp, out_plot)) stop("could not write ", out_plot)
message("wrote ", out_plot)
