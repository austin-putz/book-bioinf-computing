#!/usr/bin/env Rscript
# 06_run_table.R: check the run tables against each other and against the
# read counts, then write one row per run.
# Run from the project folder:  pixi run Rscript --vanilla src/06_run_table.R
# Output: results/run_table.tsv (run, sample, geo_sample, condition,
#   replicate, reads_1, reads_2), sorted by run; NA marks a missing value.
# Every check stops with a message and exit status 1, and leaves the
# previous output as it was. src/06_run_table.py does the same in Python.
suppressPackageStartupMessages({
  library(readr); library(dplyr); library(tidyr)
})

# ---- settings: edit these ----
reads_file   <- "data/meta/reads.tsv"
samples_file <- "data/meta/samples.tsv"
counts_file  <- "results/read_counts.tsv"
out_file     <- "results/run_table.tsv"

fail <- function(...) {
  message("run_table: ", ...)
  quit(save = "no", status = 1)
}
listed <- function(x) if (length(x) > 0) paste(unique(x), collapse = ", ") else "none"

read_text <- function(path, needed) {
  lines <- readLines(path, warn = FALSE)
  if (length(lines) < 2) fail(path, ": no data rows")
  if (any(grepl("\"", lines))) fail(path, ": quote character in the file")
  header <- strsplit(lines[1], "\t", fixed = TRUE)[[1]]
  if (anyDuplicated(header)) fail(path, ": column name repeated: ", listed(header[duplicated(header)]))
  n_fields <- nchar(gsub("[^\t]", "", lines)) + 1
  ragged <- which(n_fields != n_fields[1])
  if (length(ragged) > 0) fail(path, ": line(s) ", listed(ragged), " do not have ", n_fields[1], " fields")
  df <- read_tsv(path, col_types = cols(.default = col_character()),
                 na = character(), trim_ws = FALSE, progress = FALSE)
  missing <- setdiff(needed, names(df))
  if (length(missing) > 0) fail(path, ": missing column(s) ", listed(missing))
  for (col in needed) {
    x <- df[[col]]
    if (any(is.na(x) | trimws(x) == "" | x == "NA")) fail(path, ": empty or NA value in column ", col)
    spaced <- x[x != trimws(x)]
    if (length(spaced) > 0) fail(path, ": spaces around a value in column ", col, ": ",
                                 paste0('"', unique(spaced), '"', collapse = ", "))
  }
  df[needed]
}

reads   <- read_text(reads_file, c("run", "sample", "fastq_1", "fastq_2"))
samples <- read_text(samples_file, c("run", "sample", "geo_sample", "condition", "replicate"))
counts  <- read_text(counts_file, c("file", "num_seqs"))
if (anyDuplicated(reads$run)) fail(reads_file, ": run repeated: ", listed(reads$run[duplicated(reads$run)]))
if (anyDuplicated(samples$run)) fail(samples_file, ": run repeated: ", listed(samples$run[duplicated(samples$run)]))
bad <- samples$replicate[!grepl("^[0-9]{1,9}$", samples$replicate)]
if (length(bad) > 0) fail(samples_file, ": replicate is not a whole number of up to 9 digits: ", listed(bad))

# Read counts: one row per (run, mate), both mates for every run.
pattern <- "^(SRR[0-9]+)_([12])\\.fastq\\.gz$"
name <- basename(counts$file)
if (!all(grepl(pattern, name))) fail(counts_file, ": file not named like SRR..._1.fastq.gz: ",
                                     listed(counts$file[!grepl(pattern, name)]))
bad <- counts$num_seqs[!grepl("^[0-9]{1,15}$", counts$num_seqs)]
if (length(bad) > 0) fail(counts_file, ": num_seqs is not a whole number of up to 15 digits: ", listed(bad))
counts <- mutate(counts, run = sub(pattern, "\\1", name), mate = sub(pattern, "\\2", name),
                 num_seqs = as.numeric(num_seqs))
twice <- filter(count(counts, run, mate), n > 1)
if (nrow(twice) > 0) fail(counts_file, ": counted more than once: ", listed(paste0(twice$run, "_", twice$mate)))
gap <- filter(complete(counts, run, mate = c("1", "2")), is.na(num_seqs))
if (nrow(gap) > 0) fail(paste0(gap$run, ": read ", gap$mate, " count missing", collapse = "; "))
wide <- pivot_wider(counts, id_cols = run, names_from = mate, values_from = c(file, num_seqs))

# The two metadata tables: the same runs, and the same sample label for each.
only_reads   <- anti_join(reads, samples, by = "run")$run
only_samples <- anti_join(samples, reads, by = "run")$run
if (length(only_reads) + length(only_samples) > 0)
  fail("runs differ between the metadata tables\n  only in ", reads_file, ": ", listed(only_reads),
       "\n  only in ", samples_file, ": ", listed(only_samples))
meta <- inner_join(reads, samples, by = "run", suffix = c("_reads", "_samples"),
                   relationship = "one-to-one", unmatched = "error")
if (any(meta$sample_reads != meta$sample_samples))
  fail("sample labels differ between the metadata tables for run(s) ",
       listed(meta$run[meta$sample_reads != meta$sample_samples]))

# The read counts: exactly the metadata's runs, from the files reads.tsv lists.
no_counts <- anti_join(meta, wide, by = "run")$run
if (length(no_counts) > 0)
  fail("runs without read counts in ", counts_file, ": ", listed(no_counts),
       "\n  If you downloaded Chapter 10's runs: update src/01_count_reads.sh to Chapter 10's",
       "\n  version (section \"Job arrays\"), then run: pixi run bash src/01_count_reads.sh")
extra <- anti_join(wide, meta, by = "run")$run
if (length(extra) > 0) fail(counts_file, ": runs not in the metadata: ", listed(extra))
table <- inner_join(meta, wide, by = "run", relationship = "one-to-one", unmatched = "error")
wrong <- table$file_1 != table$fastq_1 | table$file_2 != table$fastq_2
if (any(wrong)) fail("read counts come from other files than ", reads_file, " lists, for run(s) ",
                     listed(table$run[wrong]))
fastqs <- c(table$fastq_1, table$fastq_2)
if (!all(file.exists(fastqs))) fail("FASTQ files in ", reads_file, " not found: ", listed(fastqs[!file.exists(fastqs)]))
if (any(table$num_seqs_1 != table$num_seqs_2))
  fail("read 1 and read 2 counts differ for run(s) ", listed(table$run[table$num_seqs_1 != table$num_seqs_2]))

# Write through a temporary name; report only when the file is in place.
out <- table |>
  transmute(run, sample = sample_samples, geo_sample, condition, replicate = as.integer(replicate),
            reads_1 = sprintf("%.0f", num_seqs_1), reads_2 = sprintf("%.0f", num_seqs_2)) |>
  arrange(run)
dir.create(dirname(out_file), showWarnings = FALSE, recursive = TRUE)
tmp <- sprintf("%s.%d.tmp", out_file, Sys.getpid())
write_tsv(out, tmp, na = "NA")
if (!suppressWarnings(file.rename(tmp, out_file))) {
  unlink(tmp)
  fail("could not replace ", out_file)
}
n <- nrow(out)
k <- n_distinct(out$sample)
cat(sprintf("run table: %d run%s, %d sample label%s; every run has metadata and read counts; read 1 = read 2 for every run\n",
            n, if (n == 1) "" else "s", k, if (k == 1) "" else "s"))
cat(sprintf("wrote %s\n", out_file))
