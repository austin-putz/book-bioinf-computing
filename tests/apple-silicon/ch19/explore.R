library(DBI)
# dbConnect() (DBI) with duckdb(): open the file; read_only = TRUE
# lets other programs read it at the same time
con <- dbConnect(duckdb::duckdb(), "ch19/yeast.duckdb",
                 read_only = TRUE)
dbListTables(con)
# dbGetQuery(): run SQL, get a data frame back
dbGetQuery(con, "
  SELECT r.gene_id, g.gene_name, r.padj
  FROM results AS r JOIN genes AS g ON r.gene_id = g.gene_id
  WHERE r.padj < 0.05 ORDER BY r.padj")
# params: the value goes in where the ? is, never pasted into the SQL
dbGetQuery(con, "SELECT gene_name FROM genes WHERE gene_id = ?",
           params = list("YAL038W"))
library(dplyr)
# tbl() (dplyr, with dbplyr): a table in the database, not in R
q <- tbl(con, "results") |>
  filter(padj < 0.05) |>
  select(gene_id, padj) |>
  arrange(padj)
# show_query() (dbplyr): the SQL dplyr will send
show_query(q)
# collect(): run it and bring the rows into R
collect(q)
dbDisconnect(con)
