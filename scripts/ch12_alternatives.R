#!/usr/bin/env Rscript
# ch12_alternatives.R ----------------------------------------------------------
# Checks Chapter 12's Alternatives box (tbl-alt-datatable) and prints its
# data.table transcript. Run it from the book folder, in the alternatives
# environment, not the book's:
#
#   cd ~/bioinf-computing
#   pixi run --manifest-path <repo>/scripts/alternatives/pixi.toml \
#     Rscript --vanilla <repo>/scripts/ch12_alternatives.R
#
# Stops at the first value that differs from the box.
# Run 2026-12-17 on osx-64: R 4.4.3, data.table 1.18.6.1, dplyr 1.2.1.
# Code: MIT (LICENSE-CODE).

suppressPackageStartupMessages({
  library(data.table)
  library(dplyr)
  library(readr)
})

check <- function(what, got, want) {
  cat(sprintf("%-55s %s\n", what, paste(format(got), collapse = " ")))
  if (!identical(got, want)) stop("differs from the box: ", what, call. = FALSE)
}

f <- "data/counts/gene_counts.tsv"
if (!file.exists(f)) stop("run this from ~/bioinf-computing", call. = FALSE)
top4 <- c("YAR009C", "YAR010C", "YAL038W", "YAL005C")

cat("=== transcript\n")
x <- fread(f)
check("fread: returns", class(x)[1], "data.table")
r <- x[WT_REP2 > 1000][order(-WT_REP2), .(gene_id, WT_REP1, WT_REP2)]
print(r)
check("chained: genes", r$gene_id, top4)
tidy <- read_tsv(f, show_col_types = FALSE) |>
  filter(WT_REP2 > 1000) |> arrange(desc(WT_REP2))
check("same genes as the tidyverse code", tidy$gene_id, r$gene_id)
y <- x
y[, ratio := WT_REP1 / WT_REP2]
# At the top level, as typed at the console (capture.output() would print it)
out <- system2(file.path(R.home("bin"), "Rscript"), c("--vanilla", "-e",
  shQuote("suppressMessages(library(data.table)); x <- data.table(a = 1); x[, b := 2]")),
  stdout = TRUE)
check(":= at the top level prints nothing", length(out), 0L)
check("after y <- x, := on y: ratio in x", "ratio" %in% names(x), TRUE)

cat("=== table rows\n")
x <- fread(f)
check("keep rows: x[WT_REP2 > 1000]", x[WT_REP2 > 1000]$gene_id, x$gene_id[x$WT_REP2 > 1000])
check("keep rows with a comma: same", x[WT_REP2 > 1000, ]$gene_id, x$gene_id[x$WT_REP2 > 1000])
k <- x[, .(gene_id, WT_REP2)]
check("keep columns: .()", names(k), c("gene_id", "WT_REP2"))
check("keep columns: list() same", identical(k, x[, list(gene_id, WT_REP2)]), TRUE)
check("sort: x[order(-WT_REP2)]", head(x[order(-WT_REP2)]$gene_id, 4), top4)

cat("=== count per group (toy table)\n")
toy <- data.table(g = c("b", "a", "b", "c", "a", "b"))
check("dplyr group_by/summarize: group order",
      (as_tibble(toy) |> group_by(g) |> summarize(n = n()))$g, c("a", "b", "c"))
n1 <- toy[, .N, by = g]
check("by = g: groups in order of first appearance", n1$g, c("b", "a", "c"))
check("by = g: counts", n1$N, c(3L, 2L, 1L))
check("keyby = g: groups sorted", toy[, .N, keyby = g]$g, c("a", "b", "c"))

cat("=== If you swap\n")
x <- fread(f)
y <- copy(x)
y[, ratio := WT_REP1 / WT_REP2]
check("y <- copy(x): ratio in x", "ratio" %in% names(x), FALSE)
add_ratio <- function(d) d[, ratio := WT_REP1 / WT_REP2]
invisible(add_ratio(x))
check(":= inside a function: ratio in the caller's x", "ratio" %in% names(x), TRUE)

cat("All values match the box.\n")
