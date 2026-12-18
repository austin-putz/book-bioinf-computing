#!/usr/bin/env Rscript
# ch14_alternatives.R ----------------------------------------------------------
# Checks the R rows of Chapter 14's Alternatives boxes (tbl-alt-read,
# tbl-alt-join) and prints the data.table transcript. It writes the
# chapter's toy files (the same lines as the chapter's printf) to a
# temporary folder, so it needs no project folder. Run it in the
# alternatives environment, not the book's:
#
#   pixi run --manifest-path scripts/alternatives/pixi.toml \
#     Rscript --vanilla scripts/ch14_alternatives.R
#
# Stops at the first value that differs from the box.
# Run 2026-12-17 on osx-64: R 4.4.3, data.table 1.18.6.1.
# Code: MIT (LICENSE-CODE).

suppressPackageStartupMessages(library(data.table))
dir <- tempfile("ch14alt-")
dir.create(file.path(dir, "ch14"), recursive = TRUE)
setwd(dir)
writeLines(c("id,WT-REP1", "00123,10", "00456,", "00789,30", "00456 ,n/a",
             "NA,12", ",7"), "ch14/ids.csv")
writeLines(c("id,WT-REP1", "00123,10", "00456,5", "00789,30"), "ch14/ids_num.csv")
tsv <- function(x) paste(x[c(TRUE, FALSE)], x[c(FALSE, TRUE)], sep = "\t")
writeLines(tsv(c("run", "sample", "run1", "WT_REP1", "run2", "WT_rep2",
                 "run3", "KO_REP1", "run4", "KO_REP2")), "ch14/runs.tsv")
writeLines(tsv(c("sample", "condition", "WT_REP1", "wild_type", "WT_REP1",
                 "wild_type", "WT_REP2", "wild_type", "KO_REP1", "knockout",
                 "KO_REP2", "knockout")), "ch14/conditions.tsv")

check <- function(what, got, want) {
  cat(sprintf("%-55s %s\n", what, paste(format(got), collapse = " ")))
  if (!identical(got, want)) stop("differs from the box: ", what, call. = FALSE)
}

cat("=== tbl-alt-read: base R\n")
b <- read.csv("ch14/ids.csv")
check("read.csv: id column type", class(b$id), "numeric")
check("read.csv: first id", b$id[1], 123)
check("read.csv: column names", names(b), c("id", "WT.REP1"))
check("read.csv: empty text field", b$WT.REP1[2], "")

cat("=== tbl-alt-read: data.table fread()\n")
f <- fread("ch14/ids.csv")
check("fread: id column type", class(f$id), "integer")
check("fread: ids (00456 with a space is 456)", f$id, c(123L, 456L, 789L, 456L, NA, NA))
check("fread: column names", names(f), c("id", "WT-REP1"))
check("fread: empty text field", f$`WT-REP1`[2], "")
check("fread: returns", class(f)[1], "data.table")
check("fread, all-numeric IDs: id type", class(fread("ch14/ids_num.csv")$id), "integer")

cat("=== tbl-alt-read: If you swap (colClasses)\n")
fc <- fread("ch14/ids.csv", colClasses = c(id = "character"))
check("fread colClasses: ids", fc$id, c("00123", "00456", "00789", "00456", NA, ""))
bc <- read.csv("ch14/ids.csv", colClasses = c(id = "character"))
check("read.csv colClasses: first id", bc$id[1], "00123")

cat("=== tbl-alt-join: base merge()\n")
r <- read.delim("ch14/runs.tsv")
cc <- read.delim("ch14/conditions.tsv")
m <- merge(r, cc, by = "sample")
check("merge: rows (inner)", nrow(m), 4L)
check("merge: order of sample", m$sample, c("KO_REP1", "KO_REP2", "WT_REP1", "WT_REP1"))
ml <- merge(r, cc, by = "sample", all.x = TRUE)
check("merge all.x: rows (left)", nrow(ml), 5L)
check("merge all.x: order of sample", ml$sample,
      c("KO_REP1", "KO_REP2", "WT_REP1", "WT_REP1", "WT_rep2"))

cat("=== tbl-alt-join: data.table transcript\n")
runs <- fread("ch14/runs.tsv")
conditions <- fread("ch14/conditions.tsv")
j <- conditions[runs, on = "sample"]
print(j)
check("X[Y]: rows", nrow(j), 5L)
check("X[Y]: column order", names(j), c("sample", "condition", "run"))
check("X[Y]: run", j$run, c("run1", "run1", "run2", "run3", "run4"))
check("X[Y]: condition", j$condition,
      c("wild_type", "wild_type", NA, "knockout", "knockout"))
check("X[Y, nomatch = NULL]: rows (inner)",
      nrow(conditions[runs, on = "sample", nomatch = NULL]), 4L)

cat("\nAll R values match the boxes.\n")
