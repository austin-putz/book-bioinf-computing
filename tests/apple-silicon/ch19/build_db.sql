-- Build ch19/yeast.duckdb from four files of the project.
-- Run from the project folder:
--   pixi run duckdb -bail ch19/yeast.duckdb < ch19/build_db.sql
-- CREATE OR REPLACE: running it again rebuilds each table.

-- A transaction: all of it happens, or none of it
BEGIN TRANSACTION;

-- One row per sample (Chapter 12)
CREATE OR REPLACE TABLE samples AS
  SELECT * FROM read_csv('data/meta/count_samples.tsv');

-- One row per gene; NA means missing
CREATE OR REPLACE TABLE results AS
  SELECT * FROM read_csv('data/counts/deseq2_results.tsv', nullstr = 'NA');

-- The count matrix made long: one row per gene and sample.
-- Counts are read pairs or reads: see layout in samples
CREATE OR REPLACE TABLE counts AS
  UNPIVOT (SELECT * FROM read_csv('data/counts/gene_counts.tsv'))
  ON COLUMNS(* EXCLUDE (gene_id))
  INTO NAME sample VALUE count;

-- One row per gene from the GTF's transcript lines. This file only:
-- each gene here has one transcript. Three attributes taken out with
-- a pattern (for real work, use a GTF parser: Chapter 17).
-- Positions: the transcript's span, from 1, both ends included
CREATE OR REPLACE TABLE genes AS
  SELECT regexp_extract(attributes, 'gene_id "([^"]+)"', 1)      AS gene_id,
         regexp_extract(attributes, 'gene_name "([^"]+)"', 1)    AS gene_name,
         regexp_extract(attributes, 'gene_biotype "([^"]+)"', 1) AS biotype,
         -- gene_start, gene_end: "end" alone is an SQL keyword
         chrom, start AS gene_start, "end" AS gene_end, strand
  FROM read_csv('data/ref/genes.gtf.gz', delim = '\t', header = false,
                columns = {'chrom': 'VARCHAR', 'source': 'VARCHAR',
                           'feature': 'VARCHAR', 'start': 'INTEGER',
                           'end': 'INTEGER', 'score': 'VARCHAR',
                           'strand': 'VARCHAR', 'frame': 'VARCHAR',
                           'attributes': 'VARCHAR'})
  WHERE feature = 'transcript';

-- Primary keys: the column (or columns) that name each row once.
-- DuckDB now refuses a repeated or a missing key
ALTER TABLE samples ADD PRIMARY KEY (sample);
ALTER TABLE results ADD PRIMARY KEY (gene_id);
ALTER TABLE genes   ADD PRIMARY KEY (gene_id);
ALTER TABLE counts  ADD PRIMARY KEY (gene_id, sample);

COMMIT;
