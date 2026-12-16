# ch19_values.R: the R tab of Chapter 19 (DBI, duckdb, dplyr with dbplyr),
# as the reader's ch19/explore.R, then exercise 4 (RSQLite). Run by
# scripts/ch19_values.sh from the project folder. Code: MIT (LICENSE-CODE).
options(width = 62)   # the width of a box inside a tabset

# Section 5
library(DBI)
con <- dbConnect(duckdb::duckdb(), "ch19/yeast.duckdb",
                 read_only = TRUE)
dbListTables(con)
dbGetQuery(con, "
  SELECT r.gene_id, g.gene_name, r.padj
  FROM results AS r JOIN genes AS g ON r.gene_id = g.gene_id
  WHERE r.padj < 0.05 ORDER BY r.padj")
dbGetQuery(con, "SELECT gene_name FROM genes WHERE gene_id = ?",
           params = list("YAL038W"))
suppressPackageStartupMessages(library(dplyr))
q <- tbl(con, "results") |>
  filter(padj < 0.05) |>
  select(gene_id, padj) |>
  arrange(padj)
show_query(q)
collect(q)
stopifnot(identical(collect(q)$gene_id,
                    c("YAR010C", "YAR009C", "YAL038W", "YAL003W")))

# Exercise 4: exercise 1's query, then the TxDb's SQLite file
two <- dbGetQuery(con, "
  SELECT g.gene_name, c.sample, c.count
  FROM results AS r
  JOIN genes  AS g ON r.gene_id = g.gene_id
  JOIN counts AS c ON r.gene_id = c.gene_id
  WHERE r.padj < 0.05 AND c.sample IN ('WT_REP1', 'WT_REP2')
  ORDER BY r.padj, c.sample")
two
stopifnot(two$count == c(17585, 8031, 39591, 18656, 11347, 6991, 1557, 968))
dbDisconnect(con)
tx <- dbConnect(RSQLite::SQLite(), "ch19/yeast_txdb.sqlite",
                flags = RSQLite::SQLITE_RO)
strands <- dbGetQuery(tx, "
  SELECT tx_strand, count(*) AS n
  FROM transcript GROUP BY tx_strand ORDER BY tx_strand")
strands
stopifnot(strands$n == c(63, 60))
dbDisconnect(tx)
