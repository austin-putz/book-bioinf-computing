#!/usr/bin/env bash
# Chapter 19's commands in order, taken from plans/chapter_19.md until the
# chapter is drafted (then scripts/ch19_values.sh replaces this file).
# Run in the book folder. Some commands are meant to fail: no set -e.
# Values that differ between computers (Parquet sizes, run time, threads,
# memory) go to standard error, the rest to standard output.
# shellcheck disable=SC2016
box() { echo "##### box $1"; }

box 1
mkdir -p ch19
# duckdb -c: run the SQL given here; on a TSV file, in place
pixi run duckdb -c "
  SELECT gene_id, log2FoldChange, padj
  FROM 'data/counts/deseq2_results.tsv' LIMIT 3;"

box 2
pixi run duckdb -c "
  SELECT gene_id, padj FROM 'data/counts/deseq2_results.tsv'
  WHERE padj < 0.05;"

box 3
# DESCRIBE: the columns and the types DuckDB chose for them
pixi run duckdb -c "DESCRIBE SELECT * FROM 'data/counts/deseq2_results.tsv';"

box 4
# read_csv(): read the file with settings; nullstr: the missing marker
# ORDER BY: sort; LIMIT: at most this many rows
pixi run duckdb -c "
  SELECT gene_id, round(log2FoldChange, 2) AS lfc, padj
  FROM read_csv('data/counts/deseq2_results.tsv', nullstr = 'NA')
  WHERE padj < 0.05
  ORDER BY padj
  LIMIT 5;"

box 5
# count(*): rows; count(padj): rows where padj is not missing
# FILTER (WHERE …): count only the rows that pass
pixi run duckdb -c "
  SELECT count(*) AS genes, count(padj) AS with_padj,
         count(*) FILTER (WHERE padj < 0.05) AS below,
         count(*) FILTER (WHERE NOT (padj < 0.05)) AS not_below
  FROM read_csv('data/counts/deseq2_results.tsv', nullstr = 'NA');"

box 6
# <: feed the file to duckdb as its input; -bail: stop at the first error
pixi run duckdb -bail ch19/yeast.duckdb < ch19/build_db.sql

box 7
# GROUP BY: one output row per sample; sum(): add the counts in each
pixi run duckdb ch19/yeast.duckdb -c "
  SELECT sample, sum(count) AS total
  FROM counts GROUP BY sample ORDER BY sample;"

box 8
# JOIN … ON: put the rows of two tables side by side where the
# condition holds; AS r, AS g: short names for the two tables
pixi run duckdb ch19/yeast.duckdb -c "
  SELECT r.gene_id, g.gene_name, g.gene_start, g.gene_end,
         round(r.log2FoldChange, 2) AS lfc, r.padj
  FROM results AS r JOIN genes AS g ON r.gene_id = g.gene_id
  WHERE r.padj < 0.05
  ORDER BY r.padj;"

box 9
# A second JOIN adds the counts: one output row per gene and sample
pixi run duckdb ch19/yeast.duckdb -c "
  SELECT g.gene_name, g.gene_start, g.gene_end,
         c.sample, s.layout, c.count
  FROM results AS r
  JOIN genes   AS g ON r.gene_id = g.gene_id
  JOIN counts  AS c ON r.gene_id = c.gene_id
  JOIN samples AS s ON c.sample = s.sample
  WHERE r.padj < 0.05
  ORDER BY r.padj, c.sample;"

box 10
printf 'gene_name\nCDC19\nACT1\nPAU8\n' > ch19/genes_of_interest.tsv
# LEFT JOIN: keep every row of the left table, matched or not
pixi run duckdb ch19/yeast.duckdb -c "
  SELECT i.gene_name, g.gene_id, g.gene_start
  FROM 'ch19/genes_of_interest.tsv' AS i
  LEFT JOIN genes AS g ON i.gene_name = g.gene_name;"

box 11
# Chapter 18's table: one row per read, both mates (seqkit fx2tab)
printf 'run\tmate\tread_id\tlength\tgc\tavg_qual\n' > ch19/read_stats.tsv
for m in 1 2; do
  pixi run seqkit fx2tab -n -i -l -g -q data/raw/SRR6357070_$m.fastq.gz |
    awk -v m="$m" 'BEGIN { OFS = "\t" } { print "SRR6357070", m, $0 }' \
      >> ch19/read_stats.tsv
done

box "COPY to Parquet (section 6)"
src="read_csv('ch19/read_stats.tsv', nullstr = 'NaN')"
pixi run duckdb -c "COPY (SELECT * FROM $src) TO 'ch19/read_stats.parquet' (ROW_GROUP_SIZE 10000);"
pixi run duckdb -c "COPY (SELECT * FROM $src ORDER BY avg_qual) TO 'ch19/read_stats_sorted.parquet' (ROW_GROUP_SIZE 10000);"
wc -c ch19/*.parquet >&2

box 12
# avg(): the mean; round(…, 2): two decimals
pixi run duckdb -c "
  SELECT mate, round(avg(avg_qual), 2) AS mean_qual,
         count(*) FILTER (WHERE avg_qual < 20) AS low
  FROM 'ch19/read_stats.parquet'
  GROUP BY mate ORDER BY mate;"

box 13
# parquet_metadata(): the footer, one row per column and row group
# CAST(… AS DOUBLE): the statistics are text; make them numbers
pixi run duckdb -c "
  SELECT row_group_id, row_group_num_rows AS n,
         CAST(stats_min_value AS DOUBLE) AS min_qual,
         CAST(stats_max_value AS DOUBLE) AS max_qual
  FROM parquet_metadata('ch19/read_stats_sorted.parquet')
  WHERE path_in_schema = 'avg_qual' ORDER BY row_group_id;"

box 14
# EXPLAIN ANALYZE: run the query and report how it was done
pixi run duckdb -c "
  EXPLAIN ANALYZE
  SELECT count(*) FROM 'ch19/read_stats_sorted.parquet' WHERE avg_qual < 20;" |
  grep -v 'Total Time'

box 15
# Start fresh, so the block can be run again
rm -f ch19/toy.sqlite
# sqlite3 FILE: open (or create) a SQLite database and run this SQL
pixi run sqlite3 ch19/toy.sqlite "
  CREATE TABLE samples (sample_id INTEGER, name TEXT);
  INSERT INTO samples VALUES ('007', 'WT_REP1');
  SELECT sample_id, typeof(sample_id) FROM samples;"

box 16
# Start fresh: a second .import would add the rows again
rm -f ch19/results.sqlite
# .mode tabs + .import: load a TSV into a new table, header as names
pixi run sqlite3 ch19/results.sqlite \
  ".mode tabs" ".import data/counts/deseq2_results.tsv results"
pixi run sqlite3 ch19/results.sqlite \
  "SELECT count(*) FROM results WHERE padj < 0.05;"

box 17
# EXPLAIN QUERY PLAN: how SQLite would find the rows
pixi run sqlite3 ch19/results.sqlite \
  "EXPLAIN QUERY PLAN SELECT * FROM results WHERE gene_id = 'YAL038W';"
# CREATE INDEX: a sorted lookup of gene_id beside the table
pixi run sqlite3 ch19/results.sqlite \
  "CREATE INDEX idx_results_gene ON results(gene_id);" \
  "EXPLAIN QUERY PLAN SELECT * FROM results WHERE gene_id = 'YAL038W';"

box 18
# makeTxDbFromGFF() (txdbmaker): genes, transcripts, exons from a GTF;
# saveDb() (AnnotationDbi): write the object to a file
pixi run Rscript -e '
  txdb <- txdbmaker::makeTxDbFromGFF("data/ref/genes.gtf.gz",
                                     organism = "Saccharomyces cerevisiae")
  AnnotationDbi::saveDb(txdb, "ch19/yeast_txdb.sqlite")' > /dev/null

box 19
file ch19/yeast_txdb.sqlite
# .tables: list the tables
pixi run sqlite3 ch19/yeast_txdb.sqlite ".tables"
pixi run sqlite3 ch19/yeast_txdb.sqlite "SELECT count(*) FROM transcript;"

box 20
# current_setting(): what DuckDB will use unless told otherwise
pixi run duckdb -c "
  SELECT current_setting('threads') AS threads,
         current_setting('memory_limit') AS memory_limit;" >&2

box 21
# -c: run one SQL statement on the database file, print the result
pixi run duckdb ch19/yeast.duckdb -c "
  SELECT r.gene_id, g.gene_name, g.gene_start, g.gene_end, r.padj
  FROM results AS r JOIN genes AS g ON r.gene_id = g.gene_id
  WHERE r.padj < 0.05 ORDER BY r.padj;"
