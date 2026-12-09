#!/usr/bin/env Rscript
# 04_count_summary.R: per-sample summary of the gene count table.
#   Inputs:  data/counts/gene_counts.tsv  genes x samples, whole-number counts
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

# --- Settings: change these, not the code below ------------------------------
counts_file <- "data/counts/gene_counts.tsv"  # count table: gene_id, then samples
meta_file   <- "data/meta/count_samples.tsv"  # one row per count column
min_count   <- 10                             # count genes with at least this many
out_table   <- "results/library_sizes.tsv"    # summary table
out_plot    <- "results/library_sizes.png"    # bar chart

# An optional argument replaces the count table's path.
args <- commandArgs(trailingOnly = TRUE)
if (length(args) >= 1) counts_file <- args[1]

# --- Read and check -----------------------------------------------------------
counts <- read_tsv(counts_file, show_col_types = FALSE)
cat("read", nrow(counts), "genes x", ncol(counts) - 1, "samples\n")
if (nrow(counts) == 0 || ncol(counts) < 2) stop("no counts in ", counts_file)
if (!all(vapply(counts[-1], is.numeric, logical(1)))) {
  stop("every column after gene_id must be numeric: ", counts_file)
}
m <- counts |> column_to_rownames("gene_id") |> as.matrix()
if (anyNA(m) || !all(is.finite(m)) || any(m < 0) || any(m != round(m))) {
  stop("counts must be whole numbers, 0 or more, with no NA: ", counts_file)
}
cat("counts: numeric, finite, non-negative, whole: OK\n")

meta <- read_tsv(meta_file, show_col_types = FALSE)
missing <- setdiff(colnames(m), meta[["sample"]])
if (length(missing) > 0) {
  stop("count columns with no row in ", meta_file, ": ", paste(missing, collapse = ", "))
}
if (anyNA(meta[["sample"]]) || anyDuplicated(meta[["sample"]]) > 0) {
  stop("missing or duplicated sample labels in ", meta_file)
}
cat("count columns found in ", meta_file, ": ", ncol(m), " of ", ncol(m),
    ", no duplicates: OK\n", sep = "")

# --- Summarize ----------------------------------------------------------------
totals <- colSums(m)
summary_df <- tibble(
  sample = names(totals),
  total_counts = unname(totals),
  min_count = min_count,
  genes_ge_min_count = unname(colSums(m >= min_count))
)
print(summary_df)

p <- ggplot(summary_df, aes(x = sample, y = total_counts / 1e3)) +
  geom_col() +
  labs(x = NULL, y = "Sum of gene counts (thousands)") +
  theme_minimal()

# --- Write: to a temporary file in the same folder, then rename ---------------
tmp <- tempfile(tmpdir = dirname(out_table), fileext = ".tsv")
write_tsv(summary_df, tmp)
if (!file.rename(tmp, out_table)) stop("could not write ", out_table)
message("wrote ", out_table)

tmp <- tempfile(tmpdir = dirname(out_plot), fileext = ".png")
ggsave(tmp, plot = p, width = 7, height = 4, dpi = 150)
if (!file.rename(tmp, out_plot)) stop("could not write ", out_plot)
message("wrote ", out_plot)
