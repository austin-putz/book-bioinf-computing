# ch15_values.R ----------------------------------------------------------------
# The R tab of every Chapter 15 tabset, as the chapter shows it (ch15/explore.R),
# run from the stand-in project that scripts/ch15_values.sh builds:
#   pixi run --manifest-path setup/pixi.toml Rscript --vanilla scripts/ch15_values.R <project>
# Needs Biostrings (setup/pixi.toml) with its post-link setting (Chapter 15,
# section 2). Run 2026-12-10 on osx-64: R 4.4.3, Biostrings 2.74.0, readr
# 2.2.0, dplyr 1.2.1. Code: MIT (LICENSE-CODE).
setwd(commandArgs(trailingOnly = TRUE)[1])
h <- function(x) cat("\n=== R:", x, "\n")

h("2. records in a FASTA file")
suppressPackageStartupMessages(library(Biostrings))
toy <- readDNAStringSet("ch15/toy.fa")
names(toy)
width(toy)
genome <- readDNAStringSet("data/ref/genome.fa.gz")
names(genome)
width(genome)

h("3. ten bases")
subseq(genome[["I"]], start = 121, end = 130)

h("4. names missing from the genome")
library(readr)
library(dplyr, warn.conflicts = FALSE)
gtf_names <- read_tsv("data/ref/genes.gtf.gz", comment = "#", col_names = FALSE,
                      show_col_types = FALSE) |>
  distinct(name = X1)
fai_names <- read_tsv("data/ref/genome.fa.fai", col_names = FALSE,
                      show_col_types = FALSE) |>
  distinct(name = X1)
anti_join(gtf_names, fai_names, by = "name")

h("5. FASTQ records")
at <- readQualityScaledDNAStringSet("ch15/at_quality.fastq")
length(at)
width(at)
multi <- try(readQualityScaledDNAStringSet("ch15/multi.fastq"))

h("6. decode")
utf8ToInt("BF") - 33

h("7. both averages over every base of R1")
reads <- readQualityScaledDNAStringSet("data/raw/SRR6357070_1.fastq.gz")
scores <- unlist(as(quality(reads), "IntegerList"))
length(scores)
mean(scores)
-10 * log10(mean(10^(-scores / 10)))

h("exercise 2: second read, first ten scores")
as(quality(reads)[2], "IntegerList")[[1]][1:10]

h("exercise 6: R2")
reads2 <- readQualityScaledDNAStringSet("data/raw/SRR6357070_2.fastq.gz")
scores2 <- unlist(as(quality(reads2), "IntegerList"))
round(c(mean(scores2), -10 * log10(mean(10^(-scores2 / 10)))), 2)
