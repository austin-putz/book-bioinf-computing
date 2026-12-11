#!/usr/bin/env Rscript
# ch14_values.R ----------------------------------------------------------------
# Prints the R tab of every tabset in Chapter 14 (Tabular data), run in the
# project folder that scripts/ch14_values.py builds (it runs this script
# last, with that folder as the argument):
#
#   Rscript --vanilla scripts/ch14_values.R <project folder>
#
# Errors and warnings are shown as the R console shows them: those calls
# run in a fresh R (console()), and "Execution halted" is left out.
# Run 2026-12-10 on osx-64: R 4.4.3, readr 2.2.0, dplyr 1.2.1, tidyr 1.3.2.
# Code: MIT (LICENSE-CODE).

setwd(commandArgs(trailingOnly = TRUE)[1])
suppressPackageStartupMessages({
  library(readr); library(dplyr); library(tidyr)
})
heading <- function(x) cat("\n=== R ", x, "\n", sep = "")
prelude <- 'suppressPackageStartupMessages({library(readr); library(dplyr); library(tidyr)})
samples <- read_tsv("data/meta/samples.tsv", show_col_types = FALSE)
reads <- read_tsv("data/meta/reads.tsv", show_col_types = FALSE)
rc <- read_tsv("results/read_counts.tsv", show_col_types = FALSE)
rc <- mutate(rc, run = sub("_[12][.]fastq[.]gz$", "", basename(file)),
             mate = sub("^.*_([12])[.]fastq[.]gz$", "\\\\1", file))
per_run <- pivot_wider(rc, id_cols = run, names_from = mate, names_prefix = "reads_", values_from = num_seqs)
one_count <- filter(per_run, run == "SRR6357070")
'
console <- function(code) {
  f <- tempfile(fileext = ".R")
  writeLines(c(prelude, code), f)
  out <- suppressWarnings(system2("Rscript", c("--vanilla", f), stdout = TRUE, stderr = TRUE))
  cat(out[out != "Execution halted"], sep = "\n")
}

heading("section 1")
samples <- read_tsv("data/meta/samples.tsv")
dim(samples)

heading("section 2")
quoted <- read_csv("ch14/quoted.csv", show_col_types = FALSE)
quoted
names(quoted)
quoted$sample
excel <- read_csv("practice/share/meta/samples_from_excel.csv", show_col_types = FALSE)
sum(excel$reads)
print(read.csv("ch14/quoted.csv"))

heading("section 4: defaults")
ids <- read_csv("ch14/ids.csv", show_col_types = FALSE)
ids
ids$id
ids_base <- read.csv("ch14/ids.csv")
ids_base
str(ids_base)
print(read.csv(text = "id,x\nnull,1\nn/a,2\n,3"))
str(read.csv(text = "id,x\nnull,1\nn/a,2\n,3"))
heading("section 4: a schema")
ids <- read_csv("ch14/ids.csv",
                col_types = cols(id = col_character(), "WT-REP1" = col_integer()),
                na = c("", "n/a"), trim_ws = FALSE)
ids
ids$id
heading("section 4: <5")
console('lt5 <- read_csv("ch14/counts_lt5.csv",
                col_types = cols(id = col_character(), "WT-REP1" = col_integer()))
select(problems(lt5), row, col, expected, actual)
lt5')
lt5 <- read_csv("ch14/counts_lt5.csv", col_types = cols(.default = col_character()))
x <- lt5$`WT-REP1`
x2 <- suppressWarnings(as.integer(x))
lt5[is.na(x2) & !is.na(x), ]
sum(is.na(x2) & !is.na(x))
heading("section 4: key checks")
id <- ids$id
anyDuplicated(id)
sum(is.na(id))
id[!is.na(id) & id != trimws(id)]
anyDuplicated(trimws(id))
heading("section 4: readr trims by default")
read_csv("ch14/ids.csv", show_col_types = FALSE)$id
heading("section 4: practice/share")
share <- read_tsv("practice/share/meta/samples.tsv", show_col_types = FALSE)
sum(duplicated(share))
nrow(distinct(share))
conflict <- read_tsv("ch14/samples_conflict.tsv", show_col_types = FALSE)
sum(duplicated(conflict))
conflict[conflict$sample %in% conflict$sample[duplicated(conflict$sample)], ]
share$run_folder[!file.exists(file.path("practice/share", share$run_folder))]

heading("section 5: wide and long")
counts <- read_tsv("data/counts/gene_counts.tsv", show_col_types = FALSE)
dim(counts)
long <- pivot_longer(counts, -gene_id, names_to = "sample", values_to = "count")
dim(long)
head(long, 3)
wide <- pivot_wider(long, names_from = sample, values_from = count)
identical(names(wide), names(counts)) && all(wide == counts)
heading("section 5: count_samples")
cs <- read_tsv("data/meta/count_samples.tsv", show_col_types = FALSE)
pairs <- separate_longer_delim(cs, c(runs, geo_samples), delim = ",")
nrow(cs)
nrow(pairs)
select(pairs, sample, runs, geo_samples)
heading("section 5: read counts per run")
rc <- read_tsv("results/read_counts.tsv", show_col_types = FALSE)
rc <- mutate(rc, run = sub("_[12]\\.fastq\\.gz$", "", basename(file)),
                 mate = sub("^.*_([12])\\.fastq\\.gz$", "\\1", file))
per_run <- pivot_wider(rc, id_cols = run, names_from = mate,
                       names_prefix = "reads_", values_from = num_seqs)
per_run
console('pivot_wider(bind_rows(rc, rc[1, ]), id_cols = run, names_from = mate,
            names_prefix = "reads_", values_from = num_seqs)')

heading("section 6a")
runs <- read_tsv("ch14/runs.tsv", show_col_types = FALSE)
conditions <- read_tsv("ch14/conditions.tsv", show_col_types = FALSE)
inner_join(runs, conditions, by = "sample")
left_join(runs, conditions, by = "sample")
heading("section 6b")
anti_join(runs, conditions, by = "sample")
anti_join(conditions, runs, by = "sample")
runs_space <- read_tsv("ch14/runs_space.tsv", show_col_types = FALSE)
anti_join(runs_space, conditions, by = "sample")
runs_space <- read_tsv("ch14/runs_space.tsv", show_col_types = FALSE, trim_ws = FALSE)
anti_join(runs_space, conditions, by = "sample")
samples <- read_tsv("data/meta/samples.tsv", show_col_types = FALSE)
anti_join(samples, per_run, by = "run")
anti_join(per_run, samples, by = "run")
heading("section 6c")
reads <- read_tsv("data/meta/reads.tsv", show_col_types = FALSE)
console('nrow(inner_join(reads, samples, by = "sample"))')
by_run <- inner_join(reads, samples, by = "run")
names(by_run)
heading("section 6d")
console('inner_join(reads, samples, by = "sample", relationship = "one-to-one")')
inner_join(reads, samples, by = c("run", "sample"),
           relationship = "one-to-one", unmatched = "error")
console('left_join(samples, one_count, by = "run",
          relationship = "one-to-one", unmatched = "error")')
console('inner_join(samples, one_count, by = "run",
           relationship = "one-to-one", unmatched = "error")')
x <- tibble(id = c("a", NA), v = 1:2)
y <- tibble(id = c("b", NA), w = 3:4)
inner_join(x, y, by = "id", relationship = "one-to-one")
heading("section 6e")
set.seed(14)
shuffled <- cs[sample(nrow(cs)), ]
shuffled$sample
labels <- colnames(counts)[-1]
labels
setequal(labels, shuffled$sample)
anyDuplicated(labels)
anyDuplicated(shuffled$sample)
aligned <- shuffled[match(labels, shuffled$sample), ]
identical(aligned$sample, labels)
match(c(labels, "WT_REP3"), shuffled$sample)

heading("section 7")
one_count <- filter(per_run, run == "SRR6357070")
joined <- left_join(samples, one_count, by = "run")
select(joined, run, sample, reads_1, reads_2)
res <- read_tsv("data/counts/deseq2_results.tsv", show_col_types = FALSE)
sum(is.na(res$padj))
na_genes <- res$gene_id[is.na(res$padj)]
zero <- counts$gene_id[rowSums(counts[-1]) == 0]
sum(na_genes %in% zero)
x <- c(10, NA, 20)
mean(x)
mean(x, na.rm = TRUE)
mean(replace_na(x, 0))
cat(format_tsv(select(joined, run, reads_1)))
write.table(select(joined, run, reads_1), stdout(), sep = "\t")

heading("section 8")
schema <- cols(.default = col_character(), replicate = col_integer())
samples <- read_tsv("data/meta/samples.tsv", col_types = schema, na = "NA")
write_tsv(samples, "ch14/samples.tsv.gz", na = "NA")
back <- read_tsv("ch14/samples.tsv.gz", col_types = schema, na = "NA")
all.equal(back, samples)
identical(back, samples)

heading("exercise 3")
# review checks: as.integer() truncates; relationship passes an unmatched repeated key
print(as.integer("2.7"))
print(inner_join(tibble(k = c("a", "z", "z")), tibble(k = "a", v = 1), by = "k", relationship = "one-to-one"))
both <- inner_join(res, counts, by = "gene_id", relationship = "one-to-one")
dim(both)
