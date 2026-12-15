# ch18_values.R: the R tabs of Chapter 18 (readr, arrow, dplyr,
# nanoparquet, rhdf5), as the reader's ch18/explore.R, then the read
# times of tbl-ch18-sizes. Run by scripts/ch18_values.sh from the
# stand-in project folder. Code: MIT (LICENSE-CODE).
options(width = 62)   # the width of a box inside a tabset

# Section 2: one integer, then the round trip through text
writeBin(230218L, "ch18/n_r.bin")
identical(readBin("ch18/n_r.bin", "raw", 4),
          readBin("ch18/n.bin", "raw", 4))
library(readr)
x <- data.frame(id = c("007", "010"), p = c(0.1 + 0.2, 1 / 3))
write.table(x, "ch18/digits_base.tsv", sep = "\t", quote = FALSE,
            row.names = FALSE)
write_tsv(x, "ch18/digits_readr.tsv")
readLines("ch18/digits_base.tsv")
readLines("ch18/digits_readr.tsv")
back_base <- read.delim("ch18/digits_base.tsv")
back_readr <- read_tsv("ch18/digits_readr.tsv", show_col_types = FALSE)
back_base$p == x$p
back_readr$p == x$p
back_base$id
back_readr$id
read.delim("ch18/digits_base.tsv", colClasses = c(id = "character"))$id

# Section 2: 1,000 random numbers through write_tsv() and two readers.
# The file holds enough digits (read.delim() is exact); read_tsv()'s own
# parser is off by about the last digit for some
set.seed(1)
u <- runif(1000)
write_tsv(data.frame(u), "ch18/random.tsv")
r <- read_tsv("ch18/random.tsv", show_col_types = FALSE)$u
d <- read.delim("ch18/random.tsv")$u
c(readr_differ = sum(r != u), read.delim_differ = sum(d != u))
stopifnot(sum(r != u) == 131, all(d == u), isTRUE(all.equal(r, u)))

# Section 4: the saved copy
reads <- read_tsv("ch18/read_stats.tsv", col_types = "cicidd",
                  na = c("", "NA", "NaN"))
back <- readRDS("ch18/read_stats.rds")
identical(as.data.frame(reads), as.data.frame(back))
identical(reads, back)
# Is gzip why .rds is slow to read? Mean ms of 7 reads, with and without
saveRDS(reads, "ch18/read_stats_raw.rds", compress = FALSE)
ms <- function(f) {
  readRDS(f)
  mean(replicate(7, system.time(readRDS(f))[["elapsed"]])) * 1000
}
round(c(gzip = ms("ch18/read_stats.rds"), none = ms("ch18/read_stats_raw.rds")))

# Section 5: Parquet
suppressPackageStartupMessages(library(arrow))
read_parquet("ch18/read_stats.parquet", as_data_frame = FALSE)$schema
sum(is.na(read_parquet("ch18/read_stats_r.parquet")$gc))
guess <- read_parquet("ch18/read_stats_guess.parquet",
                      as_data_frame = FALSE)
guess$schema$mate
# NaN kept as a number: is.na() counts it as it counts a missing value
g <- read_parquet("ch18/read_stats_guess.parquet")$gc
stopifnot(sum(is.na(g)) == 87, sum(is.nan(g)) == 87)
suppressPackageStartupMessages(library(dplyr))
two <- read_parquet("ch18/read_stats.parquet",
                    col_select = c(mate, avg_qual))
two |>
  group_by(mate) |>
  summarize(mean_qual = round(mean(avg_qual), 2),
            low = sum(avg_qual < 20)) |>
  as.data.frame()
meta <- nanoparquet::read_parquet_metadata("ch18/read_stats.parquet")
data.frame(column = unlist(meta$column_chunks$path_in_schema),
           bytes = meta$column_chunks$total_compressed_size)

# Section 6: a folder of Parquet files as one table
by_mate <- open_dataset("ch18/by_mate")
by_mate |>
  filter(mate == 2) |>
  summarize(reads = n(), mean_qual = round(mean(avg_qual), 2)) |>
  collect() |>
  as.data.frame()

# Section 7: HDF5
library(rhdf5)
h5ls("ch18/counts.h5ad", recursive = FALSE)
x <- h5read("ch18/counts.h5ad", "/X")
rownames(x) <- h5read("ch18/counts.h5ad", "/var/gene_id/values")
colnames(x) <- h5read("ch18/counts.h5ad", "/obs/sample/values")
x["YAL068C", ]
dim(x)
dim(h5read("ch18/counts.h5ad", "/X", native = TRUE))

# Exercise 1: zstd, per column
write_parquet(readRDS("ch18/read_stats.rds"), "ch18/zstd_r.parquet",
              compression = "zstd")
file.size("ch18/zstd_r.parquet")
zstd <- nanoparquet::read_parquet_metadata("ch18/read_stats_zstd.parquet")
data.frame(column = unlist(zstd$column_chunks$path_in_schema),
           bytes = zstd$column_chunks$total_compressed_size)

# Exercise 2: three IDs through text and Parquet
ids <- data.frame(id = c("007", "010", "100"))
write_tsv(ids, "ch18/ids_r.tsv")
write_parquet(ids, "ch18/ids_r.parquet")
read.delim("ch18/ids_r.tsv")$id
read_tsv("ch18/ids_r.tsv", show_col_types = FALSE)$id
read_parquet("ch18/ids_r.parquet")$id

# tbl-ch18-sizes: read times, mean of 5 after one warm-up read. Types
# are given to the text reader (col_types), as in section 4; the others
# take them from the file. Every call returns a data frame in memory.
# arrow hands text columns to R only when they are used; the second
# set switches that off (arrow.use_altrep) and fills every column: those
# are the times in the table.
ms <- function(f) {
  f()
  mean(replicate(5, system.time(f())[["elapsed"]])) * 1000
}
times <- function() c(
  tsv = ms(\() read_tsv("ch18/read_stats.tsv", col_types = "cicidd",
                        na = c("", "NA", "NaN"))),
  tsv_gz = ms(\() read_tsv("ch18/read_stats.tsv.gz", col_types = "cicidd",
                           na = c("", "NA", "NaN"))),
  rds = ms(\() readRDS("ch18/read_stats.rds")),
  parquet = ms(\() read_parquet("ch18/read_stats.parquet")),
  zstd = ms(\() read_parquet("ch18/read_stats_zstd.parquet")),
  feather = ms(\() read_feather("ch18/read_stats.feather")))
round(times())
options(arrow.use_altrep = FALSE, vroom.altrep = FALSE)
round(times())
