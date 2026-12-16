---
title: "Chapter 19 — Databases (basics)"
subtitle: "Chapter plan · core · chapter drafted 2026-12-15"
date: 2026-12-14
---

**Part:** IV — Data, formats, and references · **Label:** core ·
**Status:** chapter drafted 2026-12-15 (*Drafting notes* at the end);
plan draft 2026-12-14; open questions decided by Austin
2026-12-14, all as recommended (*Decisions* near the end; the text
below follows them). Numbers marked *checked*
were run on the Intel Mac on 2026-12-14 in a **scratch project** built
from the pinned files (Chapter 12's snapshot tables
`gene_counts.tsv` `6cb4651c…`, `deseq2_results.tsv` `c97b33d4…`,
`count_samples.tsv` `990d7d9b…`; the shared `genes.gtf.gz`;
`data/raw/SRR6357070_1/_2.fastq.gz`), with a **scratch copy** of the
book environment with Chapters 17 to 19's packages (since published
as the pair `2026-12-14-ch17-19`, *Environment* below; DuckDB 1.5.5 for the
command line, Python and R; sqlite 3.54.1; DBI 1.4.0, RSQLite 3.54.1,
dbplyr 2.6.0, txdbmaker 1.2.0; R 4.4.3, Python 3.12.16). Nothing was
written in the reader's folder. Anything not run is marked *to check*
and listed under *Checks to capture*. **Reviewed 2026-12-14 (evening):**
§1–§9's commands re-run with the published pair; corrections are in the
text. **Codex review 2026-12-15:** what was taken and what was not is
under *Codex review* near the end. **Cluster checks 2026-12-15:**
`chapter_19_checks.md`; §9 rewritten from them. **Final review
2026-12-15:** corrections in the text.

Written after the Chapter 17 and 18 plans (both chapters have since been
drafted), and in step with them: Chapter 18's *Boundaries* and
*Decisions* 1 hand this chapter SQL, DuckDB, querying Parquet with SQL,
filters pushed into the scan and row-group skipping, and say "Chapter
19's plan decides whether it needs a Parquet file and builds it
itself" (it does, §6).

**Code boxes follow the rules of 2026-12-11/12** (STYLE-GUIDE §6:
*Commands and their output*, *Comments in code*, *Where functions come
from*), with Chapter 15 as the model: a comment above each command that
needs one, transcripts where several short commands print and belong
together, splits where the text has something to say between commands,
no code annotations. Boxes shown in this plan are close to final; the
rest are described, with their checked values.

## From `PLAN_CHAPTERS.md`

- What a relational database is
- Core SQL: `SELECT`, `WHERE`, `JOIN`
- SQLite and DuckDB
- Querying Parquet files with DuckDB
- Where databases sit in bioinformatics (annotation packages, Ensembl)

**Proposed additions** (inside existing topics; each is a promise made
by a drafted chapter, a fact found while checking, or a gap a later
chapter would otherwise meet first):

- **SQL on a file, before any database** (§1, §2): DuckDB queries a TSV
  in place (`SELECT * FROM 'data/counts/deseq2_results.tsv'`), so the
  first query needs no import step, and every SQL idea is met on files
  readers already have.
- **The reader guesses here too** (§2): DuckDB reads
  `deseq2_results.tsv`'s `NA` as text, so `padj` becomes `VARCHAR` and
  `WHERE padj < 0.05` stops with "Cannot compare values of type VARCHAR
  and type DECIMAL(3,2) - an explicit cast is required" (*checked*);
  `nullstr = 'NA'` fixes it. Chapter 14's `reader-keeps-text`, in SQL.
- **`NULL` and three-valued logic** (§2): of 124 genes, 4 have `padj <
  0.05`, 102 have `NOT (padj < 0.05)`, and 18 are in neither, because
  `NULL < 0.05` is neither true nor false; `padj = NULL` finds 0 rows,
  `padj IS NULL` finds 18 (*checked*). Chapter 12's `filter-drops-na`,
  in SQL.
- **`GROUP BY`, aggregates, and `UNPIVOT`** (§3): the count matrix made
  long with `UNPIVOT` (Chapter 14's tidy data, `pivot_longer()`), then
  totals per sample: `WT_REP1` 84,365, the same as Chapter 12's
  `colSums()` and `awk` (*checked*). "Core SQL" without `GROUP BY`
  would leave out the commonest query. Totals carry their unit: read
  pairs for the three paired labels, reads for the two single-end ones.
- **Joins in SQL, with Chapter 14's two checks** (§4): coverage (a
  `LEFT JOIN` keeps `ACT1`, a gene not on chromosome I, with `NULL`s;
  the `INNER JOIN` drops it silently) and cardinality (joining counts to
  a table with one row per run doubles `WT_REP1`'s total to 168,730,
  868 rows instead of 620) (*checked*).
- **SQL from R and Python** (§5): DBI + duckdb and dbplyr's
  `show_query()` in R; the duckdb module in Python, including SQL on a
  pandas DataFrame; query parameters (`?`) instead of pasting values
  into SQL.
- **A database file is tied to its storage version** (§5): a
  `.duckdb` file written by DuckDB 2.0.1 does not open in R's duckdb
  1.5.5 ("Trying to read a database file with version number 999, but
  we can only read versions between 64 and 68", *checked*). Why the
  book pins all three DuckDB packages to one release, and why tables
  are shared as Parquet or TSV, not as a database file.
- **One writer at a time** (§5): while one process holds a `.duckdb`
  file open for writing, another cannot open it, not even read-only
  ("Could not set lock on file … Conflicting lock is held in …",
  *checked*).
- **Row-group skipping, shown** (§6, Chapter 18's promise): the same
  table written by DuckDB in 10 row groups, unsorted and sorted by
  `avg_qual`; `parquet_metadata()` shows each group's minimum and
  maximum, so readers can see that only one sorted group can hold
  `avg_qual < 20`; `EXPLAIN ANALYZE` shows the filter pushed into the
  scan (*checked* with 1.5.5). DuckDB 2.0.1 also prints "Row Groups
  Scanned: 1 / 10" vs "10 / 10"; the pinned 1.5.5 does not (*checked*,
  *Decisions* 7).
- **SQLite's types are suggestions** (§7): `'007'` into an `INTEGER`
  column is stored as the number 7; a `STRICT` table refuses a text
  value and a duplicate primary key (*checked*). And the silent
  version of §2's trap: `sqlite3 .import` stores every value as text,
  so `padj < 0.05` finds **0** genes, and `CAST(padj AS REAL) < 0.05`
  finds **22** (each `NA` becomes 0.0), with no error (*checked*).
- **Indexes** (§7): `EXPLAIN QUERY PLAN` shows `SCAN results` before
  `CREATE INDEX` and `SEARCH results USING INDEX … (gene_id=?)` after
  (*checked*): the same idea as `.fai`, `.bai`, and `.tbi`.
- **An annotation object is a SQLite file** (§8): txdbmaker builds a
  `TxDb` from the book's own GTF and `saveDb()` writes a 53 KB SQLite
  file that the `sqlite3` command line opens (tables `transcript`,
  `exon`, `cds`, `gene`, `chrominfo`, …), with 123 transcripts, not
  124: txdbmaker drops YAL069W because of the fixture's `not_in_genome`
  CDS line (Chapter 17), and says so (*checked*).
- **Magic numbers, continued** (§7, §8): `SQLite format 3\0` at the
  start of a SQLite file; `DUCK` at byte 8 of a DuckDB file, which
  older versions of `file` call only "data" (*checked*). Extends Chapter 18's
  `tbl-ch18-magic`.
- **DuckDB on a cluster** (§9): by default DuckDB uses every core and
  80% of the memory it can see (16 threads and 51.1 GiB on the 64 GiB
  Mac, *checked*); in a job, set `threads`, `memory_limit`, and
  `temp_directory` from the job's request (Chapter 10's
  `cpus-sets-threads`). In a SLURM job DuckDB on Linux reads the
  request itself (2 threads, 3.0 GiB for 2 CPUs and 4 GB), but without
  `--mem` it plans for the whole node's memory (*checked* on Nova,
  Ceres, and Atlas, `chapter_19_checks.md`).

`PLAN_CHAPTERS.md` and the chapter stub are updated to match when this
plan is agreed (as for Chapter 18).

## What this chapter builds on

Promises made by drafted chapters and plans (*checked* with `grep`
2026-12-14):

- **Chapter 11** (`11-language-landscape.qmd`, lines 1034 and 1087):
  "**SQL**, for asking questions of databases (@sec-databases)" and
  the table row "SQL | inside a database program | databases | query |
  @sec-databases". §1 opens by running SQL inside a database program.
- **Chapter 12**: `data/counts/gene_counts.tsv`,
  `data/counts/deseq2_results.tsv`, `data/meta/count_samples.tsv`;
  `WT_REP1`'s total 84,365 in R and in `awk` (line 2577); `NA` inside
  a filter (`filter-drops-na`). §3 gets 84,365 a third way; §2 is the
  SQL version of `NA` in a filter.
- **Chapter 13**: pandas; §5's Python tab hands a DataFrame to DuckDB.
- **Chapter 14** (plan, *Links*: "19 (the same joins in SQL; DuckDB
  reading these TSVs)"): coverage and cardinality as two separate join
  checks (`@sec-tabular-data-joins`), tidy data and long tables
  (`@sec-tabular-data-tidy`), readers guessing types
  (`@sec-tabular-data-types`, `reader-keeps-text`), missing value vs
  zero (`@sec-tabular-data-missing`). §2–§4 reuse each of them, in SQL,
  with the same vocabulary; no join kind is re-taught from scratch.
- **Chapter 15**: names missing from the reference (chromosome I only);
  the `.fai` as a lookup table. §4's `ACT1` (chromosome VI) is a gene
  name missing from this reference; §7's index is the same idea as the
  `.fai`.
- **Chapter 16**: the `.bai`; why a sorted, indexed file answers a
  region query fast. §6 and §7 point back to it.
- **Chapter 17** (drafted): the fixture GTF's `not_in_genome` CDS line and
  CDC19 at 71786–73288 (*checked* there). §3's `genes` table puts CDC19
  at 71786–73288 (*checked*), and §8's TxDb drops YAL069W because of
  the `not_in_genome` line. Chapter 17 owns GTF parsing; §3 extracts
  three attributes with `regexp_extract()` for one table and says that
  a parser (Chapter 17) is the right tool for real work.
- **Chapter 18** (drafted; plan, *Boundaries* and *Decisions* 1): DuckDB named
  with a forward link; "Chapter 19 shows filters pushed into the scan,
  skipping row groups (which depends on the statistics the writer
  stored and on the reader using them), and joins"; the per-read table
  `read_stats.tsv` (MD5 `1e032539…`, 100,001 lines, per-mate check
  32.05 / 3,049 and 31.94 / 4,252); `tbl-ch18-magic`; "a database
  (Chapter 19) when many queries join many tables" in
  `tbl-format-choice`. §6 rebuilds the same table in `ch19/` with the
  same loop (same MD5, *checked*), so it does not depend on Chapter
  18's practice files, and gets the same check values from Parquet
  with SQL.

**Either language.** The required path is the **DuckDB and SQLite
command lines**, which every reader has through `pixi run`: SQL is its
own language, and the shell is the one place every reader can run it.
R and Python appear in **one section** (§5) as an R | Python tabset
(`::: {.panel-tabset group="language"}`, R first), both tabs running
the same query with the same result, and in §8's one R line (txdbmaker,
run from the shell with `pixi run Rscript -e`, so readers who skipped
Chapter 12 can follow).

| Section | What both tabs do | R | Python |
|:-------:|:------------------|:--|:-------|
| §5 | open `ch19/yeast.duckdb` read-only, run §4's query, get a data frame | `dbConnect(duckdb::duckdb(), …, read_only = TRUE)`, `dbGetQuery()` (DBI) | `duckdb.connect(…, read_only=True)`, `.sql(…).df()` |
| §5 | one value passed as a parameter | `dbGetQuery(…, params = list("YAL038W"))` | `con.execute(…, ["YAL038W"])` |
| §5 | the language's own verbs turned into SQL | `tbl()`, `filter()`, `show_query()` (dbplyr) | SQL on a pandas DataFrame by its name (`duckdb.sql("… FROM counts_df …")`) |
| Ex. 4 | connect, query, data frame, on the TxDb's SQLite file | `dbConnect(RSQLite::SQLite(), …)` | `sqlite3.connect(…)` |

**Input state.**

| Input | Required baseline (from) | Extra state |
|:------|:-------------------------|:------------|
| `data/counts/gene_counts.tsv`, `deseq2_results.tsv`, `data/meta/count_samples.tsv` | Chapter 12 (or the catch-up script) | — |
| `data/ref/genes.gtf.gz` (link to the shared reference) | Chapter 3 / 15 | — |
| `data/raw/SRR6357070_1/_2.fastq.gz` | Chapter 3 | six more FASTQs after Chapter 10 (exercise 5 only) |
| the book environment | Chapter 2, at pair `2026-12-14-ch17-19` or later (*Environment*) | — |
| Chapter 17's BED, Chapter 18's `ch18/` files | not needed | — |

Every required number comes from the one-run baseline and Chapter
12's fixed tables, so every reader sees the same values.

**Boundaries.**

- **Chapter 14** owns joins as an idea (coverage, cardinality, the
  join kinds, `relationship =`, anti-joins). Here: the same joins
  written in SQL, and the SQL ways to run the same two checks.
- **Chapter 17** owns GTF parsing. §3's `regexp_extract()` is a
  three-attribute shortcut for one small table, labeled as such.
- **Chapter 18** owns Parquet's layout (footer, row groups,
  projection, encodings). Here: querying Parquet with SQL, filters
  pushed into the scan, row-group skipping, many files as one table.
- **Chapter 20** owns downloads and programmatic access (Ensembl,
  NCBI, biomaRt, REST APIs, `org.*.db` and `EnsDb` packages as
  downloads). §8 names them as databases and links forward; it
  installs nothing that needs a download.
- **Chapter 29** owns why an index makes lookups fast (sorting, binary
  search, B-trees in one line). §7 shows that an index changes the
  plan, and links forward.
- **Chapter 35** owns timing and performance; §6 shows each row
  group's range and the pushed-down filter, not timings.
- **Not taught:** database servers (PostgreSQL, MySQL) beyond one
  table row; writing data with `INSERT`/`UPDATE`/`DELETE` beyond §7's
  toy inserts; transactions beyond `build_db.sql`'s two lines and one
  sentence; schema design and
  normalization beyond "one fact in one place" (§3); window functions
  and CTEs (one line each in `tbl-sql-reference`, for recognition).

## Outcome and check

- **Outcome:** readers can query a TSV or Parquet file with SQL
  (`SELECT`, `WHERE`, `ORDER BY`, `LIMIT`, `GROUP BY`, `JOIN`), build a
  small DuckDB database from the project's tables, check a join for
  unmatched and repeated keys, handle `NULL` correctly, run the same
  query from R or Python, and recognize the databases inside
  bioinformatics tools (a TxDb is a SQLite file). They can say when a
  database helps (many tables, many queries, joins, data larger than
  memory) and when a TSV or Parquet file is the better thing to share.
- **Check (laptop, no cluster):** from the project folder, the
  first half of the opening question, names and positions, with one
  query (the second half, the counts, joins two more tables: §4, 20
  rows, and exercise 1, 8 rows):

  ```{.bash filename="Terminal (laptop)"}
  # -c: run one SQL statement on the database file, print the result
  pixi run duckdb ch19/yeast.duckdb -c "
    SELECT r.gene_id, g.gene_name, g.gene_start, g.gene_end, r.padj
    FROM results AS r JOIN genes AS g ON r.gene_id = g.gene_id
    WHERE r.padj < 0.05 ORDER BY r.padj;"
  ```

  gives four rows, `YAR010C`, `YAR009C`, `YAL038W` (CDC19, 71786–73288,
  as in Chapter 17), `YAL003W` (EFB1); and §3's totals give `WT_REP1`
  84,365, as Chapter 12 (*checked*, 2026-12-14). **Same answer, third
  way.** (The columns are `gene_start` and `gene_end`, not the GTF's
  `start` and `end`: `end` is an SQL keyword and would need quoting
  inside the shell string, *Decisions* 4.)

## Learning goals (draft of the opening callout)

By the end of this chapter you should be able to:

1. Query a TSV or Parquet file with SQL: choose columns, filter rows,
   sort, and summarize by group.
2. Explain what a relational database adds to a folder of tables
   (types, keys, one file, many queries), and build a small one from
   the project's files.
3. Join tables in SQL and check the result for keys with no partner
   and keys that repeat; handle `NULL` with `IS NULL`.
4. Run the same query from R or Python, passing values as parameters.
5. Recognize the databases inside bioinformatics tools (annotation
   packages, Ensembl), and choose between SQLite, DuckDB, and a plain
   file for a job.

## Before you start (callout) and the catch-up script

Same form as Chapters 11–18 (`plans/book_folder_setup.md`; checklist in
`setup/README.md`, *Adding a chapter*):

- **Know:** joins and their two checks (`@sec-tabular-data-joins`) ·
  long tables (`@sec-tabular-data-tidy`) · types after reading and
  missing tokens (`@sec-tabular-data-types`,
  `@sec-tabular-data-missing`) · Parquet and row groups
  (`@sec-efficient-formats-parquet`) · running a command with `pixi run`
  (`@sec-book-setup-pixi`). "The R and Python block in
  @sec-databases-languages uses @sec-r-essentials or
  @sec-python-essentials; follow the tab you know."
- **Have:** on the laptop, the book folder as Chapter 18 leaves it: the
  book environment, updated for Chapters 17–19 (it adds the DuckDB
  and SQLite command lines, DuckDB for R and Python, dbplyr, and
  txdbmaker; a reader who installed the finished book in Chapter 2
  already has them), Chapter 12's `data/counts/` and
  `data/meta/count_samples.tsv`, the `data/ref` link with
  `genes.gtf.gz`, and `data/raw/SRR6357070_1/_2.fastq.gz`. "This
  chapter adds nothing to the project: its files are practice files in
  `ch19/`." For a reader with an edited `pixi.toml`, one check line:
  `pixi run duckdb --version` and `pixi run sqlite3 --version` (both
  print a version when the packages are there). The callout ends
  "Skipped ahead? On the laptop: `bash ~/bioinf-computing-setup.sh 19`
  (@sec-book-setup-skipping)".
- **Adds to the project:** nothing but the environment (*Decisions*
  1). Practice files in `~/bioinf-computing/ch19/`:
  `build_db.sql` (supplied, embedded), `yeast.duckdb`,
  `genes_of_interest.tsv`, `de_genes.tsv`, `read_stats.tsv`,
  `read_stats.parquet`, `read_stats_sorted.parquet`, `toy.sqlite`,
  `results.sqlite`, `yeast_txdb.sqlite`, `job_settings.sql` and
  `db_job.sbatch` (§9), and from the exercises `counts_long.tsv`,
  `counts.sqlite`, `stats/`. So drafting includes:
  - **No snapshot** (`setup/README.md` step 2: a chapter that adds
    nothing needs none).
  - **Environment:** nothing to do. The packages under *Environment*
    were published 2026-12-14 as one pair for Chapters 17–19 (row
    `2026-12-14-ch17-19`, *Decisions* 2); drafting adds no new row.
  - **Script:** `LAST_KNOWN` raised from 19 to 20. No `[ "$STATE" -ge 20 ]` step: the
    environment pair is replaced by the existing rule.
  - **Test:** `tests/catchup/ch20.sh`: the new commands and packages
    load (`pixi run duckdb --version` prints `v1.5.5`, `pixi run
    sqlite3 --version`, `library(duckdb); library(dbplyr)`, `import
    duckdb` with `duckdb.__version__ == "1.5.5"`); then a **smoke run
    of this chapter's path** in a temporary `ch19/`:
    - `build_db.sql` **taken from the chapter's own block** (with
      `awk`, as `ch19.sh` takes `make_h5ad.py` from Chapter 18) builds
      `yeast.duckdb`: 4 tables with 4 primary keys, 620 rows in
      `counts`, `WT_REP1` 84,365, the check query's 4 rows with CDC19;
    - R's duckdb, through `pixi run`, opens the command line's file;
    - §6's two Parquet files give the same 7,301 reads below 20, and
      10 and 1 candidate row groups from `parquet_metadata()`;
    - txdbmaker builds the TxDb, and `sqlite3` counts 123 transcripts.

    Then Chapter 20's first command. Add 20 to CI's list in
    `.github/workflows/catchup.yml`.
  - **`tests/catchup/ch19.sh`** (exists, from Chapter 18) already ends
    with a first SQL query on `deseq2_results.tsv`; match it to §1's
    final line.
  - **Chapter 2:** `tbl-setup-by-chapter`'s **20** row: "| 20 | nothing
    more: @sec-databases adds only packages to the book environment
    (DuckDB and SQLite), which every starting chapter gets |".
  - **Done when** `make check` and `HOME=$(mktemp -d) bash
    tests/catchup/run.sh 20` pass.

### Environment

In `setup/pixi.toml` since 2026-12-14 (*checked*: the pair, with
Chapter 18's packages, solves for linux-64, osx-arm64, and
osx-64; **no package already in the lock changes version**, only
additions; the default environment is 2.9 GB on osx-64 with Chapters
17–19's packages):

```toml
# [feature.formats.dependencies]
duckdb-cli = "1.5.5.*"        # duckdb: SQL on files and databases (Chapter 19)
sqlite = "3.*"                # sqlite3: SQLite's command line (Chapter 19)

# [feature.r.dependencies]
r-duckdb = "1.5.5.*"          # DuckDB from R; same release as the CLI (Chapter 19)
r-dbi = "*"                   # dbConnect(), dbGetQuery() (Chapter 19)
r-rsqlite = "*"               # SQLite from R (Chapter 19)
r-dbplyr = "*"                # dplyr verbs as SQL, show_query() (Chapter 19)
bioconductor-txdbmaker = "*"  # makeTxDbFromGFF(): a TxDb from a GTF (Chapter 19)

# [feature.python.dependencies]
python-duckdb = "1.5.5.*"     # DuckDB from Python; same release as the CLI (Chapter 19)
```

- **One DuckDB release for all three** (*checked*): conda-forge's
  newest `duckdb-cli` and `python-duckdb` are 2.0.1, but the newest
  `r-duckdb` built for R 4.4 is 1.5.5, and a database file written by
  2.0.1 does not open in 1.5.5 (§5's pitfall, *checked*). With all
  three pinned to `1.5.5.*`, the file the command line writes opens in
  R and Python (*checked*). The pin is the book's version constraint
  in practice (Chapter 23 explains `1.5.5.*`). Update all three
  together, only when R's package catches up.
- **Already in the lock:** `r-dbi` 1.4.0 and `r-rsqlite` 3.54.1 come in
  with Chapter 17's VariantAnnotation (through AnnotationDbi),
  `libsqlite` 3.54.1 with Python (*checked*); listing them says why
  the chapter can use them. Python's `sqlite3` module is part of
  Python.
- **sqlite** adds only the `sqlite3` program (195 KB) over the
  library already there.
- **txdbmaker** (1.2 MB): since Bioconductor 3.19, `makeTxDbFromGFF()`
  lives there; calling it through GenomicFeatures 1.58 stops with
  "Could not load package txdbmaker" (*checked*). Needs Chapter 15's
  post-link setting, already in place (GenomeInfoDbData).
- **Not added:** `bioconductor-org.sc.sgd.db` (its post-link script
  downloads the data; a download belongs to Chapter 20, named in §8),
  `gffutils` (named in §8), PostgreSQL or MySQL clients, `duckdb`
  extensions (none is needed: CSV, gzip, and Parquet are built in,
  *checked*; `httpfs` for URLs is Chapter 20's, and it downloads at
  first use, so not on a compute node without internet).
- `tools.yml`: no tool card; DuckDB and SQLite are not bioinformatics
  tools in Appendix B's sense (*to check* with Appendix B's
  `file utilities` table, which may want a DuckDB row).

## Sections

Same pattern as Chapters 1–18: each section opens with something
readers run or work out, then names the idea. **Working directory:**
every command runs from the project folder (`cd ~/bioinf-computing`);
practice files live in `ch19/` (made with `mkdir -p ch19` in §1).
Everything runs on the **laptop** in seconds; a login node would do
too. §9 is about compute nodes.

**Two sittings**, about an hour each (core): §1–§4 (SQL and joins);
§5–§9 (languages, Parquet, SQLite, bioinformatics, clusters).

**How readers run SQL.** Two ways, both shown in §1:

- `pixi run duckdb FILE -c "SQL"` for one statement, as in a script
  (most boxes; prints the result and returns to the shell);
- `pixi run duckdb FILE` for the interactive prompt, ended with
  `.quit` or Ctrl-D, for trying queries. 1.5.5's prompt names the
  database: `memory D ` without a file, `yeast D ` for
  `ch19/yeast.duckdb` (*checked*). The transcript box needs
  `prompt="memory D"`, and its statement stays on **one line**: DuckDB
  indents the next lines with spaces only (*checked*), which the
  theme's transcripts would show as output.

`duckdb` prints tables in boxes (`┌─…`) with each column's type under
its name; the text says once that the second header row is the type.
Captured with `NO_COLOR=1`, **and** `-c ".highlight off"` before any
`DESCRIBE`: 1.5.5 prints color codes there even with `NO_COLOR=1` and
no terminal (*checked*).

Visual items in brackets are specified under *Visuals and teaching
aids*.

1. **What this chapter does** (`sec-databases-intro`).
   Learning-goals callout. *Start with a question* that needs three
   files: "Which genes have an adjusted p-value below 0.05 in the
   RAP1_UNINDUCED-versus-WT comparison, what are their names, where are
   they on chromosome I, and what are their counts in each sample?"
   (One sentence: the results table compares those two groups, two
   samples each; `RAP1_IAA_30M_REP1` has counts but is not in the
   comparison. A table to query, not a result to interpret, as in
   Chapter 12.) The answer is in `deseq2_results.tsv` (padj),
   the GTF (names and positions), and `gene_counts.tsv` (counts).
   Chapter 14 joined two tables in R or Python; this chapter asks the
   same kind of question in **SQL**, the language relational
   databases use, and answers this one in §4. *Start hands-on:*

   ```{.bash filename="Terminal (laptop)"}
   mkdir -p ch19
   # duckdb -c: run the SQL given here; on a TSV file, in place
   pixi run duckdb -c "
     SELECT gene_id, log2FoldChange, padj
     FROM 'data/counts/deseq2_results.tsv' LIMIT 3;"
   ```

   Output: three genes in a box 52 characters wide, with types under
   the names (*checked*: `YAL069W`, `YAL068W-A` with two `NA`s,
   `YAL068C`; all three columns `varchar`, which §2 explains). `LIMIT`
   without `ORDER BY` is a preview: any three rows, here the file's
   first. (Not `SELECT *`: seven columns make a box 130 characters
   wide, and an 80-column terminal hides the middle ones behind `…`,
   *checked*; one sentence says so.) *Then name it:* **SQL** (Structured Query
   Language) describes **what** you want (these columns, rows that
   pass this test, in this order), and the engine works out how.
   **DuckDB** is an embedded database engine: one program, no server,
   built for analysis, and able to keep a whole database in one file; it reads TSV, CSV, and Parquet files directly.
   Then one interactive turn: `pixi run duckdb` alone opens the
   `memory D ` prompt (no file: the database is in memory); a one-line
   query there; `.quit`. Key idea: "A database is
   tables with types and rules, and a language (SQL) for asking
   questions across them. You can ask the same questions of plain
   files; a database adds types that are checked, keys that stay
   unique, indexes, and one file for many tables." [key idea]

2. **A first query: choose, filter, sort** (`sec-databases-select`).
   *Start hands-on, predict first:* filter the results to padj below
   0.05:

   ```{.bash filename="Terminal (laptop)"}
   pixi run duckdb -c "
     SELECT gene_id, padj FROM 'data/counts/deseq2_results.tsv'
     WHERE padj < 0.05;"
   ```

   ```{.console}
   Binder Error: Cannot compare values of type VARCHAR and type DECIMAL(3,2) - an explicit cast is required
   ```

   followed by a `LINE 1:` line with a `^` under the comparison
   (*checked* with 1.5.5 in a plain terminal format; the box shows it
   as printed, rewrapped only if the theme needs it). *Then find
   why:* `DESCRIBE` shows the column types DuckDB guessed:

   ```{.bash filename="Terminal (laptop)"}
   # DESCRIBE: the columns and the types DuckDB chose for them
   pixi run duckdb -c "DESCRIBE SELECT * FROM 'data/counts/deseq2_results.tsv';"
   ```

   Output: `gene_id varchar`, `baseMean double`, the other five
   `varchar` (*checked*; 1.5.5 prints `DESCRIBE` as one box with the
   table's name on top and a line per column). Readers predict why (answer: the `NA`s, as in
   Chapter 14's `tbl-reader-defaults`: a column with one word in it is
   text). The fix is the same as there: tell the reader what missing
   looks like.

   ```{.bash filename="Terminal (laptop)"}
   # read_csv(): read the file with settings; nullstr: the missing marker
   # ORDER BY: sort; LIMIT: at most this many rows
   pixi run duckdb -c "
     SELECT gene_id, round(log2FoldChange, 2) AS lfc, padj
     FROM read_csv('data/counts/deseq2_results.tsv', nullstr = 'NA')
     WHERE padj < 0.05
     ORDER BY padj
     LIMIT 5;"
   ```

   Output: four rows, `YAR010C` (−0.88, 1.47e-09), `YAR009C` (−0.72),
   `YAL038W` (−0.45, 0.00121), `YAL003W` (−0.44, 0.0156) (*checked*).
   `LIMIT 5` returns four because only four pass. *Then name it*
   (in one sentence each; the table comes at the end of §4): `SELECT` columns (and computed
   ones, `AS` names them) · `FROM` a table or file · `WHERE` a
   condition on each row · `ORDER BY` · `LIMIT`. Clauses are written
   in that order; SQL keywords are not case-sensitive (the book writes
   them in capitals); text values go in single quotes, names with odd
   characters in double quotes; a statement ends with `;`. DuckDB
   refused to compare this text column with a number; §7 shows an
   engine that does not refuse. (Keep the claim to this case: `=` on
   the same column fails with a different message, "Could not convert
   string "NA" to DECIMAL(3,2)", and `CAST('1' AS VARCHAR) = 1` is
   true, *checked*.)

   *Then `NULL`* (transcript; predict the three counts first):

   ```{.bash .transcript filename="Terminal (laptop)"}
   $ # count(*): rows; count(padj): rows where padj is not missing
   $ # FILTER (WHERE …): count only the rows that pass
   $ pixi run duckdb -c "
   >   SELECT count(*) AS genes, count(padj) AS with_padj,
   >          count(*) FILTER (WHERE padj < 0.05) AS below,
   >          count(*) FILTER (WHERE NOT (padj < 0.05)) AS not_below
   >   FROM read_csv('data/counts/deseq2_results.tsv', nullstr = 'NA');"
   ```

   Output: 124, 106, 4, 102 (*checked*: 4 + 102 = 106, and the other 18
   are in neither; `with_padj`, not "tested": DESeq2 can leave `padj`
   missing for a gene that has a p-value, though here both are missing
   for the same 18). Then `WHERE padj = NULL` → 0 rows, `WHERE padj IS
   NULL` → 18 (*checked*). *Then name it:* `NULL` is SQL's missing
   value (R's `NA`, pandas' `NaN`/`None`); an ordinary comparison
   with it (`=`, `<`, `>=`) is neither true nor false but `NULL`, and `WHERE` keeps only true rows,
   so missing values fall out of **both** a test and its opposite.
   `IS NULL` / `IS NOT NULL` ask about missingness; `count(column)`
   skips `NULL`s, `count(*)` does not. Same lesson as Chapter 12's `NA`
   in `filter()`. Misconceptions `sql-equals-null`, revisit
   `filter-drops-na`. [`tbl-null-logic`; misconception callout;
   self-check]

3. **A database: tables, types, keys** (`sec-databases-tables`).
   *Start hands-on:* readers save the supplied `ch19/build_db.sql`
   (embedded, `filename="ch19/build_db.sql"`) and run it. It builds
   one database file with four tables from four project files:

   ```{.sql filename="ch19/build_db.sql"}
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
   ```

   (*checked* as written with 1.5.5: silent, also when run a second
   time; `yeast.duckdb` 2,371,584 bytes, 4,468,736 after
   a second run, so the text says "a few MB". Lines wider than ~70 characters are rewrapped
   at drafting. Primary keys: *Decisions* 8.)

   ```{.bash filename="Terminal (laptop)"}
   # <: feed the file to duckdb as its input; -bail: stop at the first error
   pixi run duckdb -bail ch19/yeast.duckdb < ch19/build_db.sql
   ```

   The transaction means a failed rebuild leaves the old database as it
   was, and a failed first build leaves no half-filled one (*checked*
   with a wrong GTF name: one error, exit status 1, and the old four
   tables and keys still there; without `-bail` the same plus four
   "Current transaction is aborted" lines).

   *Then look:* transcript of `SHOW TABLES` (counts, genes, results,
   samples), `DESCRIBE counts` (`gene_id varchar not null`, `sample
   varchar not null`, `count bigint`: the `not null` comes from the
   primary key, *checked*), `SELECT count(*) FROM counts` (620 = 124 × 5), and
   `SELECT * FROM genes LIMIT 3` (`YAL069W`, `YAL068W-A`, `YAL068C`
   `PAU8` at 1807–2169 −; *checked*). `count(DISTINCT gene_id)` is 124
   = `count(*)`: one row per gene (*checked*). *Then try to break it:* adding CDC19 a
   second time (`INSERT INTO genes SELECT * FROM genes WHERE gene_id =
   'YAL038W';`) stops with "Constraint Error: Duplicate key "gene_id:
   YAL038W" violates primary key constraint." (*checked*); a TSV would
   have taken the line. A missing key is refused too ("NOT NULL
   constraint failed: genes.gene_id", *checked*). What a key does not
   catch: `regexp_extract()` gives an empty string, not `NULL`, when the
   pattern is absent, so one gene without an ID would pass; one line
   checks it (`WHERE gene_id = ''` → 0 rows, *checked*). *Then
   summarize by group:*

   ```{.bash filename="Terminal (laptop)"}
   # GROUP BY: one output row per sample; sum(): add the counts in each
   pixi run duckdb ch19/yeast.duckdb -c "
     SELECT sample, sum(count) AS total
     FROM counts GROUP BY sample ORDER BY sample;"
   ```

   Output: `RAP1_IAA_30M_REP1` 43,135, `RAP1_UNINDUCED_REP1` 43,356,
   `RAP1_UNINDUCED_REP2` 86,827, `WT_REP1` 84,365, `WT_REP2` 42,347
   (*checked*; the type row says `int128`, DuckDB's sum of whole
   numbers, one clause in the text). **Units:** the three paired labels
   count read pairs, the two `RAP1_UNINDUCED` ones single reads
   (Chapter 12, `data/README.md`), so the totals are not compared with
   each other, only with Chapter 12's. `WT_REP1` is 84,365, as in
   Chapter 12 in R and `awk`: **same answer, third way**. One more:
   genes per biotype (116 protein_coding, 4 tRNA, 2 pseudogene, 1
   snoRNA, 1 ncRNA, *checked*). *Then name it* with
   `fig-ch19-schema`: a **relational database** keeps data in
   **tables** (relations): rows, and columns that each have a name and
   a **type**; a **primary key** is a column (or set) that names each
   row once, never repeated and never missing (`gene_id` in `genes`, `sample` in `samples`, `gene_id`
   and `sample` together in `counts`); a **foreign key** is a column
   that holds another table's key (`counts.sample` → `samples.sample`),
   and a database can be told to enforce it. **This script declares the
   primary keys only**: a join needs matching values, not a declared
   relationship, so whether they match is ours to check (§4: every
   `counts` row finds its sample and its gene). The **schema** is the list of tables,
   columns, types, and keys. One fact is stored in one place (each
   gene's name once, in `genes`, not beside each of its five counts),
   which is why a question that crosses tables needs a join (§4).
   `counts` is long (Chapter 14's tidy data); `UNPIVOT` is
   `pivot_longer()` / `melt()` in SQL. [`fig-ch19-schema`,
   self-check]

4. **Joins in SQL** (`sec-databases-joins`). *Start with the opening
   question:*

   ```{.bash filename="Terminal (laptop)"}
   # JOIN … ON: put the rows of two tables side by side where the
   # condition holds; AS r, AS g: short names for the two tables
   pixi run duckdb ch19/yeast.duckdb -c "
     SELECT r.gene_id, g.gene_name, g.gene_start, g.gene_end,
            round(r.log2FoldChange, 2) AS lfc, r.padj
     FROM results AS r JOIN genes AS g ON r.gene_id = g.gene_id
     WHERE r.padj < 0.05
     ORDER BY r.padj;"
   ```

   Output (*checked* with 1.5.5 and the renamed columns; 80
   characters wide):

   ```{.console}
   ┌─────────┬───────────┬────────────┬──────────┬────────┬─────────────────────┐
   │ gene_id │ gene_name │ gene_start │ gene_end │  lfc   │        padj         │
   │ varchar │  varchar  │   int32    │  int32   │ double │       double        │
   ├─────────┼───────────┼────────────┼──────────┼────────┼─────────────────────┤
   │ YAR010C │ YAR010C   │     164544 │   165866 │  -0.88 │ 1.4728248074511e-09 │
   │ YAR009C │ YAR009C   │     160597 │   164187 │  -0.72 │ 4.6061940131694e-07 │
   │ YAL038W │ CDC19     │      71786 │    73288 │  -0.45 │ 0.00121111388538564 │
   │ YAL003W │ EFB1      │     142174 │   143160 │  -0.44 │  0.0156457034301614 │
   └─────────┴───────────┴────────────┴──────────┴────────┴─────────────────────┘
   ```

   CDC19 at 71786–73288 is the transcript Chapter 17 found with
   `tabix`. *Then the second half of the question, the counts:* one more
   `JOIN`, to a third table:

   ```{.bash filename="Terminal (laptop)"}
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
   ```

   Output: 20 rows, 4 genes × 5 samples, a **long** table (*checked*).
   The page shows CDC19's five as a labeled excerpt: 6,254 / 6,751 /
   14,229 / 11,347 / 6,991 for `RAP1_IAA_30M_REP1`,
   `RAP1_UNINDUCED_REP1`, `_REP2`, `WT_REP1`, `WT_REP2`. `layout` goes
   with the counts because it gives their unit (paired: read pairs;
   single: reads). That answers the opening question. Two lines on
   writing results out: `COPY (query) TO 'ch19/de_genes.tsv'
   (DELIMITER '\t')` writes the four-row answer as a TSV for anyone
   (*checked*: header and four rows); a database is for asking, a TSV
   for handing on (Chapter 18's `tbl-format-choice`).

   *Then coverage, Chapter 14's first check* (predict first): a gene
   list from a paper, written with `printf`:

   ```{.bash .transcript filename="Terminal (laptop)"}
   $ printf 'gene_name\nCDC19\nACT1\nPAU8\n' > ch19/genes_of_interest.tsv
   $ # LEFT JOIN: keep every row of the left table, matched or not
   $ pixi run duckdb ch19/yeast.duckdb -c "
   >   SELECT i.gene_name, g.gene_id, g.gene_start
   >   FROM 'ch19/genes_of_interest.tsv' AS i
   >   LEFT JOIN genes AS g ON i.gene_name = g.gene_name;"
   ```

   Output: PAU8 `YAL068C` 1807, CDC19 `YAL038W` 71786, ACT1 `NULL`
   `NULL` (*checked*; order of rows as DuckDB returns them, which is
   not guaranteed without `ORDER BY`: the text says so). With `JOIN`
   (inner) instead, ACT1 is simply gone: two rows, no message
   (*checked*). ACT1 is on chromosome VI, not in this chromosome-I
   reference (Chapter 15's names missing from the reference). *Then the
   SQL anti-join*: `LEFT JOIN … WHERE g.gene_id IS NULL` (or DuckDB's
   `ANTI JOIN`, one line: it prints `ACT1` alone, *checked*) lists the
   unmatched keys, as `anti_join()` did in Chapter 14. The same check on
   our own tables, for the relationships that `fig-ch19-schema` draws
   and nothing enforces: `counts ANTI JOIN samples` and `counts ANTI
   JOIN genes` both give 0 rows (*checked*).

   *Then cardinality, Chapter 14's second check:* `count_samples.tsv`
   lists two runs for `WT_REP1` and `RAP1_UNINDUCED_REP2`; a table with
   one row per run (`unnest(string_split(runs, ','))`, 7 rows,
   *checked*) joined to `counts` on `sample` gives 868 rows, not 620,
   and `WT_REP1`'s total becomes 168,730, twice 84,365 (*checked*).
   Nothing warns. (The same counts repeated, not counts per run: the
   file does not say how many came from each run.) The check, in SQL: count rows per key before joining
   (`SELECT sample, count(*) FROM runs GROUP BY sample HAVING count(*)
   > 1`; `HAVING` filters groups as `WHERE` filters rows). *Then name
   it* with `fig-ch19-joins`: `JOIN` (inner) keeps matched pairs;
   `LEFT JOIN` keeps every left row, with `NULL` where there is no
   partner; a key repeated on either side repeats rows. The two checks
   are the same as Chapter 14's; only the spelling changed. Revisit
   `join-keeps-rows`. The section closes with the chapter's one SQL
   reference table. [`fig-ch19-joins`; `tbl-sql-reference`;
   misconception (revisit); self-check]

5. **SQL from R and Python** (`sec-databases-languages`). *Start from
   §4's first query*, without the positions, run from the reader's
   language (R | Python tabset; the same SQL and the same three columns
   in both). One line says how to open each console from the project
   folder (`pixi run R`, `pixi run python`, or VS Code as in Chapters 12
   and 13) and that the lines can be kept in `ch19/explore.R` or
   `explore.py`, as in Chapter 18:

   ::: {.panel-tabset group="language"}
   ## R

   ```{.r .transcript filename="R console (laptop): ch19/explore.R"}
   > library(DBI)
   > # dbConnect() (DBI) with duckdb(): open the file; read_only = TRUE
   > # lets other programs read it at the same time
   > con <- dbConnect(duckdb::duckdb(), "ch19/yeast.duckdb",
   +                  read_only = TRUE)
   > dbListTables(con)
   [1] "counts"  "genes"   "results" "samples"
   > # dbGetQuery(): run SQL, get a data frame back
   > dbGetQuery(con, "
   +   SELECT r.gene_id, g.gene_name, r.padj
   +   FROM results AS r JOIN genes AS g ON r.gene_id = g.gene_id
   +   WHERE r.padj < 0.05 ORDER BY r.padj")
     gene_id gene_name         padj
   1 YAR010C   YAR010C 1.472825e-09
   2 YAR009C   YAR009C 4.606194e-07
   3 YAL038W     CDC19 1.211114e-03
   4 YAL003W      EFB1 1.564570e-02
   > # params: the value goes in where the ? is, never pasted into the SQL
   > dbGetQuery(con, "SELECT gene_name FROM genes WHERE gene_id = ?",
   +            params = list("YAL038W"))
     gene_name
   1     CDC19
   ```

   *Then dplyr writes the SQL* (split; dbplyr):

   ```{.r .transcript filename="R console (laptop): ch19/explore.R"}
   > library(dplyr)
   > # tbl() (dplyr, with dbplyr): a table in the database, not in R
   > q <- tbl(con, "results") |>
   +   filter(padj < 0.05) |>
   +   select(gene_id, padj) |>
   +   arrange(padj)
   > # show_query() (dbplyr): the SQL dplyr will send
   > show_query(q)
   <SQL>
   SELECT gene_id, padj
   FROM results
   WHERE (padj < 0.05)
   ORDER BY padj
   > # collect(): run it and bring the rows into R
   > collect(q)
   # A tibble: 4 × 2
     gene_id          padj
     <chr>           <dbl>
   1 YAR010C 0.00000000147
   2 YAR009C 0.000000461
   3 YAL038W 0.00121
   4 YAL003W 0.0156
   > dbDisconnect(con)
   ```

   ## Python

   ```{.python .transcript filename="Python (laptop): ch19/explore.py"}
   >>> import duckdb
   >>> # connect(): open the file; read_only=True lets other programs read it
   >>> con = duckdb.connect("ch19/yeast.duckdb", read_only=True)
   >>> # .sql(): run SQL; .df(): the result as a pandas DataFrame
   >>> con.sql("""
   ...     SELECT r.gene_id, g.gene_name, r.padj
   ...     FROM results AS r JOIN genes AS g ON r.gene_id = g.gene_id
   ...     WHERE r.padj < 0.05 ORDER BY r.padj""").df()
      gene_id gene_name          padj
   0  YAR010C   YAR010C  1.472825e-09
   1  YAR009C   YAR009C  4.606194e-07
   2  YAL038W     CDC19  1.211114e-03
   3  YAL003W      EFB1  1.564570e-02
   >>> # execute() with a list: the value goes where the ? is
   >>> con.execute("SELECT gene_name FROM genes WHERE gene_id = ?",
   ...             ["YAL038W"]).fetchall()
   [('CDC19',)]
   >>> con.close()
   ```

   *Then SQL on a DataFrame* (split; optional, and not the database's
   long `counts` table, hence the name `counts_df`):

   ```{.python .transcript filename="Python (laptop): ch19/explore.py"}
   >>> import pandas as pd
   >>> counts_df = pd.read_csv("data/counts/gene_counts.tsv", sep="\t")
   >>> # duckdb.sql() finds the DataFrame by its name, counts_df
   >>> duckdb.sql("SELECT count(*) AS zero_genes FROM counts_df WHERE WT_REP1 = 0").df()
      zero_genes
   0          29
   ```
   :::

   (All values *checked* 2026-12-14 with DuckDB 1.5.5 in both
   languages; the R `library(dplyr)` start-up message is not shown,
   STYLE-GUIDE *Where functions come from*; R's duckdb also prints a
   nine-line note on the first connection of **every** session while
   there is no `~/.duckdb` (extensions and secrets go to a temporary
   folder, *checked*); `duckdb::duckdb(shared_home = FALSE)` silences
   it (*checked*). Keep the plain call, as readers will type it, and say
   in one sentence that a note about extensions may appear. The R tab's `dbGetQuery()` line
   breaks inside the SQL string: *to check* that the printed
   continuation looks right.) *Then name it:* every language talks to a
   database the same way: **connect**, **send SQL**, get a **data
   frame**, **disconnect**. R's **DBI** is one interface for every
   engine (duckdb, RSQLite, PostgreSQL…); **dbplyr** turns dplyr verbs
   into SQL, so R readers can stay in dplyr and still see the SQL.
   Python's duckdb module returns DataFrames and can query a DataFrame
   by name. **Parameters:** values go in through `?`, never pasted
   into the SQL text; pasting a value from a file or a user into SQL
   can change what the SQL does (SQL injection, one sentence and a
   link) and breaks on a name with a quote in it.

   *Two pitfalls (callout, pitfall):* (a) **one writer**: while R holds
   `yeast.duckdb` open for writing (`read_only = FALSE`, the default),
   `pixi run duckdb ch19/yeast.duckdb` stops with "IO Error: Could not
   set lock on file "…/ch19/yeast.duckdb": Conflicting lock is held in
   …" (*checked* with Python holding it; even `-readonly` fails while a
   writer holds it); close the connection (`dbDisconnect()`,
   `con.close()`, or end the session in VS Code) or open read-only
   everywhere. (On a cluster, when the other program runs on another
   node, the message says only "held in PID 0", *checked*: look in your
   other jobs and sessions.) Several read-only programs at once work, but **every**
   one must say so: while R or Python holds the file read-only, a plain
   `pixi run duckdb ch19/yeast.duckdb` still stops with the lock error,
   and `pixi run duckdb -readonly ch19/yeast.duckdb` works (*checked*). (b) **the file has a
   storage version**: a `.duckdb` file made by DuckDB 2.0.1 with its
   default settings does not open in DuckDB 1.5.5 ("Trying to read a
   database file with version number 999, but we can only read versions
   between 64 and 68. The database file was created with an newer
   version of DuckDB.", *checked*, quoted as printed). A newer DuckDB
   can be told to write an older storage version (`ATTACH …
   (STORAGE_VERSION 'v1.5.0')`: 1.5.5 opens that file, *checked*; one
   clause). The book pins the command line, R, and Python to one
   release, so it does not come up here. For a table that someone else
   will use, export Parquet or TSV (`COPY … TO`) and say what the
   columns, units, and missing marker are: an export carries the rows,
   not the keys. Misconception
   `database-file-for-sharing`. [pitfall; misconception callout;
   self-check]

6. **DuckDB on Parquet: skipping what cannot match**
   (`sec-databases-parquet`). *Start hands-on:* the per-read table of
   Chapter 18, rebuilt in `ch19/` with the same loop (one block, said
   to be Chapter 18's; readers who did Chapter 18 may point at
   `ch18/read_stats.tsv` instead):

   ```{.bash filename="Terminal (laptop)"}
   # Chapter 18's table: one row per read, both mates (seqkit fx2tab)
   printf 'run\tmate\tread_id\tlength\tgc\tavg_qual\n' > ch19/read_stats.tsv
   for m in 1 2; do
     pixi run seqkit fx2tab -n -i -l -g -q data/raw/SRR6357070_$m.fastq.gz |
       awk -v m="$m" 'BEGIN { OFS = "\t" } { print "SRR6357070", m, $0 }' \
         >> ch19/read_stats.tsv
   done
   ```

   (*checked*: MD5 `1e032539741a28ae8315f14aca7694e6`, the same as
   Chapter 18's.) *Then DuckDB writes Parquet:* `COPY (SELECT * FROM
   read_csv('ch19/read_stats.tsv', nullstr = 'NaN')) TO
   'ch19/read_stats.parquet' (ROW_GROUP_SIZE 10000)` and the same
   `ORDER BY avg_qual` to `read_stats_sorted.parquet` (*checked*:
   1,183,940 and 990,537 bytes on the Mac with DuckDB 1.5.5, 1,207,325 and 1,014,627
   on Linux, same contents: the two builds compress slightly
   differently, one clause; both silent). *Then the check of
   Chapter 18, in SQL:*

   ```{.bash filename="Terminal (laptop)"}
   # avg(): the mean; round(…, 2): two decimals
   pixi run duckdb -c "
     SELECT mate, round(avg(avg_qual), 2) AS mean_qual,
            count(*) FILTER (WHERE avg_qual < 20) AS low
     FROM 'ch19/read_stats.parquet'
     GROUP BY mate ORDER BY mate;"
   ```

   Output: 1, 32.05, 3049; 2, 31.94, 4252 (*checked*): Chapter 18's
   values from `awk`, arrow, and pandas, now from SQL. 87 rows have
   `gc IS NULL` (*checked*, as Chapter 18). *Then look inside the
   footer with SQL:* `parquet_metadata()` lists each row group's
   minimum and maximum of every column, stored as text, so the query
   casts them:

   ```{.bash filename="Terminal (laptop)"}
   # parquet_metadata(): the footer, one row per column and row group
   # CAST(… AS DOUBLE): the statistics are text; make them numbers
   pixi run duckdb -c "
     SELECT row_group_id, row_group_num_rows AS n,
            CAST(stats_min_value AS DOUBLE) AS min_qual,
            CAST(stats_max_value AS DOUBLE) AS max_qual
     FROM parquet_metadata('ch19/read_stats_sorted.parquet')
     WHERE path_in_schema = 'avg_qual' ORDER BY row_group_id;"
   ```

   Nine row groups of 10,240 rows and one of 7,840 (DuckDB rounds the
   group size up, one clause);
   in the unsorted file every group's minimum is far below 20 (8.19 to
   10.86 in groups 0–3, 2.0 in the rest) and its maximum 36.69, in the sorted
   file group 0 spans 2.0–21.46 and group 1 starts at 21.46
   (*checked*). Readers predict: which groups can hold a read with
   `avg_qual < 20`? (Unsorted: all ten are **candidates**. Sorted: only
   group 0; the other nine can be skipped. *Checked* by counting groups
   with a minimum below 20: 10 and 1.) *Then
   ask DuckDB what it did* (1.5.5's plan; *Decisions* 7):

   ```{.bash filename="Terminal (laptop)"}
   # EXPLAIN ANALYZE: run the query and report how it was done
   pixi run duckdb -c "
     EXPLAIN ANALYZE
     SELECT count(*) FROM 'ch19/read_stats_sorted.parquet' WHERE avg_qual < 20;"
   ```

   Output: a plan of boxes; the part to read is the `TABLE_SCAN` box,
   shown alone (the text says the rest of the plan is left out):

   ```{.console}
   │         TABLE_SCAN        │
   │         Function:         │
   │        PARQUET_SCAN       │
   │          Filters:         │
   │       avg_qual<20.0       │
   │    Total Files Read: 1    │
   │         7,301 rows        │
   ```

   (*checked* with 1.5.5, blank lines and the file name left out;
   7,301 = 3,049 + 4,252; the timing line is left out, Chapter 35.)
   `Filters:` inside the scan box is the pushdown; `Total Files Read`
   counts files, and `7,301 rows` is what the scan passed on, not what
   it read. 1.5.5 does not say how many row groups it read; DuckDB 2.0.1 adds "Row Groups Scanned:
   1 / 10" for the sorted file and "10 / 10" for the unsorted one
   (*checked* with 2.0.1 on these same two files), which the chapter quotes once as a captured
   aside, labeled with its version (*Decisions* 7).
   So 1.5.5 shows which groups **can** be skipped (the statistics) and
   that the filter reaches the scan; only the 2.0.1 line reports the
   skipping itself, and the text keeps the three apart. *Then name it:* the **filter is pushed
   into the scan** (DuckDB tests `avg_qual < 20` while reading, not
   after), and **row groups whose minimum and maximum rule out the
   filter can be skipped** without being read. That needs a reader that
   does it, a filter that can be compared with a range, statistics in
   the file (DuckDB, arrow, and pandas store them by default), and
   groups whose ranges differ. Sorting by the column you filter on is
   the usual way to get that; unsorted data can have it by luck. Together with Chapter 18's
   projection (read only some columns), this is why a query on a large
   Parquet file can read a small part of it. *Many files as one
   table:* a glob, `FROM 'ch19/stats/*.parquet'`, one sentence and
   exercise 5. [`fig-ch19-row-groups`; self-check]

7. **SQLite: a database in one file, with rules you choose**
   (`sec-databases-sqlite`). *Start hands-on* with the `sqlite3`
   command line and a toy table (transcript; readers predict what the
   first `SELECT` prints):

   ```{.bash .transcript filename="Terminal (laptop)"}
   $ # Start fresh, so the block can be run again
   $ rm -f ch19/toy.sqlite
   $ # sqlite3 FILE: open (or create) a SQLite database and run this SQL
   $ pixi run sqlite3 ch19/toy.sqlite "
   >   CREATE TABLE samples (sample_id INTEGER, name TEXT);
   >   INSERT INTO samples VALUES ('007', 'WT_REP1');
   >   SELECT sample_id, typeof(sample_id) FROM samples;"
   7|integer
   ```

   (*checked*.) The text ID `'007'` went into an `INTEGER` column and
   came back the number 7: SQLite's column types are **preferences**
   (type affinity), and a value that looks like a number is converted.
   *Then a table with rules:* `CREATE TABLE samples_strict (sample_id
   TEXT PRIMARY KEY, name TEXT NOT NULL) STRICT;` keeps `'007'` as
   text; a second row with `'007'` stops with "UNIQUE constraint
   failed: samples_strict.sample_id"; a text value in a `STRICT`
   `INTEGER` column (`'abc'`) stops with "cannot store TEXT value in INTEGER
   column n.x" (both *checked*, with "Error in 2nd command line
   argument: " in front when the SQL is an argument: the box shows the
   message as printed). `STRICT` alone does not save the zeros: `'007'`
   into a `STRICT` `INTEGER` column is still stored as 7 (*checked*);
   declaring the ID `TEXT` does. DuckDB is no different here: its
   `INTEGER` column also turns `'007'` into 7, and refuses `'abc'`
   (*checked*). So the lesson is two lessons: IDs are text in any
   engine, and only plain SQLite lets `'abc'` into a number column.
   `STRICT` needs SQLite 3.37 or newer (3.54.1 here).

   *Then the silent trap* (split, predict first): §2's file imported
   with SQLite's own `.import`:

   ```{.bash .transcript filename="Terminal (laptop)"}
   $ # Start fresh: a second .import would add the rows again
   $ rm -f ch19/results.sqlite
   $ # .mode tabs + .import: load a TSV into a new table, header as names
   $ pixi run sqlite3 ch19/results.sqlite \
   >   ".mode tabs" ".import data/counts/deseq2_results.tsv results"
   $ pixi run sqlite3 ch19/results.sqlite \
   >   "SELECT count(*) FROM results WHERE padj < 0.05;"
   0
   ```

   (*checked* as shown. Without the `rm`, a second run gives 249 rows:
   `.import` adds to a table that exists, header line included,
   *checked*.) No error, and the answer is wrong: `.import` creates
   columns with no type (`.schema results` and `typeof(padj)` are shown
   right here, so readers see it; in a column declared with a type the
   comparison works differently) and stores every value as **text** (`typeof`
   says `text` for all 124, *checked*), and SQLite orders every number
   before every text value, so no text is "less than 0.05". The
   obvious repair is worse: `CAST(padj AS REAL) < 0.05` gives **22**,
   because `CAST('NA' AS REAL)` is 0.0 and the 18 missing values pass
   (*checked*). The right repair says what missing is:
   `CAST(NULLIF(padj, 'NA') AS REAL) < 0.05` gives 4 (*checked*).
   One sentence and a folded box for the rest, in a separate table
   `results_typed`, so `results` keeps its 124 text rows: declaring
   `padj REAL` before the import is **not** enough: the 18
   `NA`s stay text, so `padj < 0.05` gives 4 but `padj >= 0.05` gives
   120, not 102; a `STRICT` table refuses those 18 rows with an error
   each, so they are lost and no later repair brings them back. What
   works: `REAL` columns **without** `STRICT`, then `UPDATE
   results_typed SET padj = NULLIF(padj, 'NA')`, which gives 4 / 102 /
   18 (all *checked*; the other columns with `NA` need the same).
   DuckDB stopped at the same mistake (§2); SQLite answered. *Then an
   index:*

   ```{.bash .transcript filename="Terminal (laptop)"}
   $ # EXPLAIN QUERY PLAN: how SQLite would find the rows
   $ pixi run sqlite3 ch19/results.sqlite \
   >   "EXPLAIN QUERY PLAN SELECT * FROM results WHERE gene_id = 'YAL038W';"
   QUERY PLAN
   `--SCAN results
   $ # CREATE INDEX: a sorted lookup of gene_id beside the table
   $ pixi run sqlite3 ch19/results.sqlite \
   >   "CREATE INDEX idx_results_gene ON results(gene_id);" \
   >   "EXPLAIN QUERY PLAN SELECT * FROM results WHERE gene_id = 'YAL038W';"
   QUERY PLAN
   `--SEARCH results USING INDEX idx_results_gene (gene_id=?)
   ```

   (*checked* as shown.) `SCAN`
   reads every row; `SEARCH … USING INDEX` jumps to the match. Same
   idea as the `.fai` (Chapter 15), `.bai` (Chapter 16), and `.tbi`
   (Chapter 17): a lookup built once, kept beside the data, and stale
   if the data change without it (SQLite updates its indexes itself,
   unlike those files). Why it is fast: @sec-thinking-algorithms.
   *Then the bytes* (Chapter 18's magic numbers): `head -c 16
   ch19/results.sqlite | od -c` shows `S Q L i t e   f o r m a t   3
   \0`; a DuckDB file has `DUCK` after its first 8 bytes, and this
   `file` (5.41, macOS; 5.39 on the clusters) calls it only "data",
   while 5.46 (Ubuntu 26.04) knows it: "DuckDB database file, version
   64" (*checked*). *Then name it* (`tbl-sqlite-duckdb`): **SQLite**
   is the most widely deployed database engine: one file, no server,
   built for many small reads and writes (an app's data, a tool's
   index); types are preferences unless `STRICT`; it is inside phones,
   browsers, Python, and many bioinformatics tools. **DuckDB** is the
   same shape (embedded, no server, a database in one file) built for **analysis**: scans,
   aggregates, and joins over many rows, by column, strict types,
   reads files in place. Pick SQLite when a tool or package hands you
   one or you store many small records; DuckDB when you query tables
   and files. **Network storage:** both use file locks, which some
   network file systems handle badly; SQLite's own page says not to
   share a database file over a network file system between machines
   (linked; one sentence, §9 for clusters). Misconception
   `sqlite-checks-types`. [`tbl-sqlite-duckdb`; misconception callout;
   self-check]

8. **Where databases sit in bioinformatics**
   (`sec-databases-bioinformatics`). *Start hands-on:* turn the book's
   GTF into Bioconductor's annotation object, saved as a file (one
   shell line, so every reader can run it):

   ```{.bash filename="Terminal (laptop)"}
   # makeTxDbFromGFF() (txdbmaker): genes, transcripts, exons from a GTF;
   # saveDb() (AnnotationDbi): write the object to a file
   pixi run Rscript -e '
     txdb <- txdbmaker::makeTxDbFromGFF("data/ref/genes.gtf.gz",
                                        organism = "Saccharomyces cerevisiae")
     AnnotationDbi::saveDb(txdb, "ch19/yeast_txdb.sqlite")' > /dev/null
   ```

   Prints on standard error (*checked*): three progress lines ("Import
   genomic features from the file as a GRanges object ... OK", …), then
   "Warning messages:" with two entries: `stop_codon` phases ignored
   (harmless, one clause), and "The following transcripts were dropped
   because they have CDSs that cannot be mapped to an exon: YAL069W".
   `> /dev/null` hides only the printed object. (If it stops with
   "there is no package called 'GenomeInfoDbData'", Chapter 15's
   post-link step was skipped: link back, one clause, *checked*. The next
   command then makes an **empty** file and says "no such table:
   transcript", because `sqlite3` creates a file that does not exist,
   *checked*: delete it after fixing the step.) *Then
   open it as what it is:*

   ```{.bash .transcript filename="Terminal (laptop)"}
   $ file ch19/yeast_txdb.sqlite
   ch19/yeast_txdb.sqlite: SQLite 3.x database, last written using SQLite version 3054001, …
   $ # .tables: list the tables
   $ pixi run sqlite3 ch19/yeast_txdb.sqlite ".tables"
   cds         chrominfo   exon        gene        metadata    splicing    transcript
   $ pixi run sqlite3 ch19/yeast_txdb.sqlite "SELECT count(*) FROM transcript;"
   123
   ```

   (*checked*; `file`'s line cut with "…" in the chapter, said so.)
   The R object had a database behind it all along: Bioconductor's
   annotation objects (`TxDb`, `OrgDb` packages such as
   `org.Sc.sgd.db`, the `EnsDb` packages) are R objects backed by
   SQLite, with R functions in front: `select()` for all of them,
   `transcripts()` for `TxDb` and `EnsDb`, which know positions; and `.schema transcript` shows ordinary SQL with
   a `PRIMARY KEY` and a `FOREIGN KEY (tx_chrom) REFERENCES chrominfo
   (chrom)` (*checked*; here a foreign key **is** declared, though
   SQLite enforces it only in a connection that turns that on, one
   clause). And the builder checked something: 124 transcripts in
   the GTF, 123 in the database, because the fixture's
   `not_in_genome` CDS line (Chapter 17) leaves YAL069W's CDS without
   an exon, so txdbmaker left that transcript out. Counting rows on both
   sides finds that one is missing; the warning says which (Chapter 17's "a check that leaves lines out must say so").
   *Then where else* (`tbl-ch19-where`; names and links, no installs):

   | Where | Engine behind it | You meet it as |
   |:------|:-----------------|:---------------|
   | Bioconductor annotation (`TxDb`, `org.*.db`, `EnsDb`) | SQLite | an R object or package (@sec-reference-data) |
   | gffutils (Python) | SQLite | a database built from a GTF/GFF, then queried |
   | Ensembl | MySQL | web, BioMart (biomaRt), REST, a public MySQL server (@sec-reference-data) |
   | UCSC Genome Browser | MariaDB, a MySQL fork | web, Table Browser, downloads, a public server |
   | NCBI, ENA, GEO | large databases behind web services | accessions and downloads (@sec-reference-data) |
   | Galaxy, LIMS, sample trackers | PostgreSQL, MySQL, SQLite | a server someone else runs |
   | Your own analysis | DuckDB (or SQLite) | a file you build from TSV/Parquet |

   (UCSC's engine *checked* on its MySQL access page 2026-12-14;
   gffutils' in its documentation 2026-12-15.) One paragraph on **servers**: PostgreSQL and MySQL
   run as a server that many users connect to over a network, with
   accounts and permissions; readers use them through a web page or a
   package, rarely directly. The ideas and the core SQL carry over;
   details and functions differ between engines. The word
   "database" also means a **collection** (GenBank, UniProt, Pfam):
   one sentence separates the two meanings. [`tbl-ch19-where`;
   self-check]

9. **Databases on a cluster** (`sec-databases-cluster`; short). *Start
   hands-on, laptop:*

   ```{.bash filename="Terminal (laptop)"}
   # current_setting(): what DuckDB will use unless told otherwise
   pixi run duckdb -c "
     SELECT current_setting('threads') AS threads,
            current_setting('memory_limit') AS memory_limit;"
   ```

   (*checked*: 16 and 51.1 GiB on the 16-thread, 64 GiB Mac: every
   thread and 80% of the memory that this process could see.) *Then the
   same two settings in a job:*

   | Where | Threads | Memory limit |
   |:------|--------:|-------------:|
   | This Mac | 16 | 51.1 GiB |
   | Nova job, `--cpus-per-task=2 --mem=4G` | 2 | 3.0 GiB |
   | Nova job, `--cpus-per-task=2`, no `--mem` | 2 | 301.2 GiB |

   (*Checked* on all three clusters, `chapter_19_checks.md`; Ceres and
   Atlas give the same 3.0 GiB, and 603.6 and 301.1 without `--mem`.)
   On Linux, DuckDB reads the job's request from SLURM's variables
   (`SLURM_CPUS_ON_NODE`, `SLURM_MEM_PER_NODE`), so a job that asks for
   both fits. Leave `--mem` out and it plans for the node's memory,
   which the job does not have. Two reasons to write the settings down
   anyway: the job no longer depends on that, and the **temporary
   files**, which by default go beside the data (`.tmp` in the current
   folder, or `yeast.duckdb.tmp`), move to the job's own disk
   (Chapter 10's `cpus-sets-threads`: say what you use):

   ```{.sql filename="ch19/job_settings.sql"}
   -- Say what this job may use, whatever DuckDB finds by itself.
   -- getenv(): an environment variable's value (duckdb command line only)
   SET threads = getenv('SLURM_CPUS_PER_TASK');
   -- For a job with --mem=4G: below the request, because DuckDB can
   -- use more than this limit
   SET memory_limit = '3GB';
   -- The job's own temporary folder, made by the job script
   SET temp_directory = getenv('DUCKDB_WORK');
   ```

   and in the job script Chapter 10's pattern (its staging example): a
   private folder under `$TMPDIR`, which on some sites is the shared
   `/tmp`, with both variables tested first:

   ```{.bash filename="ch19/db_job.sbatch (the part after the #SBATCH lines)"}
   set -euo pipefail
   # ${NAME:?message}: stop with this message if the variable is not set
   : "${SLURM_CPUS_PER_TASK:?set --cpus-per-task and start with sbatch}"
   tmp_root=${TMPDIR:?TMPDIR is not set}
   # This job's own folder for DuckDB's temporary files
   DUCKDB_WORK=$(mktemp -d "$tmp_root/ch19_${SLURM_JOB_ID:-local}_XXXX")
   export DUCKDB_WORK
   # Delete the folder when the script ends, also after an error
   trap 'rm -rf "$DUCKDB_WORK"' EXIT
   # -init: run the settings first; -readonly: other jobs may read too
   pixi run duckdb -init ch19/job_settings.sql -readonly ch19/yeast.duckdb \
     -c "SELECT count(*) FROM counts;"
   ```

   (*Checked* on the Mac with 1.5.5, the variables set by hand: 2
   threads, 2.7 GiB, the private folder; each missing variable stops the
   script with its message. `trap`, as in Chapter 15's check script: with
   `rm` as the last line, a query that failed left the folder behind,
   *checked*. `3GB` shows as 2.7 GiB: GB counts in 1000s, GiB in 1024s,
   one clause. The test matters: with `TMPDIR` unset,
   `SET temp_directory = getenv('TMPDIR')` quietly sets an **empty**
   folder, *checked*. Python's duckdb has no `getenv()`, *checked*:
   there, and in R, the script reads the variable in its own language.
   *Checked* as a real job on Nova, Ceres, and Atlas, with `rm` in place
   of `trap`: 620 rows, folder removed; `-init` first prints `-- Loading resources from
   ch19/job_settings.sql`.) Three more lines,
   each with a link:
   - **Who writes:** one process writes a database file and closes it;
     only then do others open it, all read-only (§5). With many jobs,
     the simple pattern is one Parquet file per job and a later query
     over all of them with a glob (§6; Chapter 10's job arrays).
   - **Where it lives:** project storage, not `$HOME`. Reading it
     there is fine. On Nova, Ceres, and Atlas writing worked too, and
     the locks held between two nodes (*checked*). Still, DuckDB's and
     SQLite's own pages warn about writing to a database on network
     storage, which is what project folders are, so for a large build
     or many small writes: build it in the job's folder and copy it
     back, as Chapter 10 does. The reason readers will feel is speed:
     200 SQLite rows saved one at a time took 11.6 s on Ceres's project
     storage and 0.04 s on the node's disk; one large DuckDB write
     took the same time on both (*checked*).
   - **R's duckdb** keeps extensions and secrets in the session's
     temporary folder unless `~/.duckdb` exists (its start-up note says
     so, *checked*; nothing is downloaded in this chapter).

   [pitfall (memory and temporary files in a job); self-check]

10. **Summary, check, exercises, further reading.** Summary bullets,
    the chapter check, self-checks, exercises, annotated further
    reading.

## Visuals and teaching aids

### Figures (SVG, §7)

Color roles (STYLE-GUIDE §2): `given` for table contents; the accent
for the part being named (a key, a matched pair, a candidate row
group);
`warn` only for what goes wrong (an unmatched row dropped, a doubled
row, a skipped group is **not** warn: neutral); `good` only for "comes
back right". Outcomes labeled in text, never color alone.

| Label | Section | Kind | What it shows |
|:------|:-------:|:-----|:--------------|
| `fig-ch19-schema` | 3 | static | The four tables of `yeast.duckdb` as boxes with columns and types; primary keys marked "key"; lines labeled "joins on" (a legend says: matched by value, not enforced) from `counts.gene_id` to `genes.gene_id` and `results.gene_id`, and `counts.sample` to `samples.sample`; beside it, the wide `gene_counts.tsv` turned into long `counts` (one arrow, "UNPIVOT"). |
| `fig-ch19-joins` | 4 | stepped (4 steps) | (1) `genes_of_interest` (CDC19, ACT1, PAU8) beside `genes`; (2) `JOIN`: two matched pairs, ACT1 gone (`warn`, "dropped, no message"); (3) `LEFT JOIN`: three rows, ACT1 with `NULL`s; (4) a repeated key: `WT_REP1` on two `runs` rows meets each of its counts twice (`warn`, "rows doubled"). One sentence per step; same visual language as Chapter 14's join figure (*to check* its label and drawing). |
| `fig-ch19-row-groups` | 6 | static | Two files of ten row groups each, `avg_qual` min–max written on every group; unsorted: all ten groups reach below 20, "candidate" (accent); sorted: only group 0 is a candidate, nine are "can skip" (neutral). The caption gives 2.0.1's measured 10 / 10 and 1 / 10 with its version. The filter `avg_qual < 20` drawn as a line across the ranges. Numbers from §6. |

### Interactive figure (Observable JS, optional)

- None. (Considered: a live SQL box with DuckDB-Wasm in the page; it
  would load a large WebAssembly file and duplicate what readers run
  in their terminal. A possible later addition, not in this plan.)

### Tables (§5)

| Label | Section | Columns |
|:------|:-------:|:--------|
| `tbl-sql-reference` | 4 (at its end; the chapter's one quick reference) | Clause · what it does · example from this chapter · same in dplyr · same in pandas (`SELECT`/`select()`/`[[…]]`, `WHERE`/`filter()`/`query()`, `ORDER BY`, `LIMIT`, `GROUP BY` + aggregate, `HAVING`, `JOIN`/`LEFT JOIN`, `IS NULL`, `COPY … TO`; window functions and `WITH` in one row each, "for recognition") |
| `tbl-null-logic` | 2 | Expression · when `padj` is 0.01 · 0.5 · `NULL` (`padj < 0.05`, `NOT (padj < 0.05)`, `padj = NULL`, `padj IS NULL`) |
| `tbl-sqlite-duckdb` | 7 | Property · SQLite · DuckDB · a TSV/Parquet file (built for, storage, types, server, reads files in place, writers at once, where you meet it, share it as) |
| `tbl-ch19-where` | 8 | Where · engine · you meet it as (above) |
| `tbl-ch19-magic` | 7 | Two rows: SQLite `SQLite format 3\0` at the start; DuckDB `DUCK` after the first 8 bytes. A short table here, linking `@tbl-ch18-magic`, which covers only Chapter 18's files |

### Code (§6)

- **Where commands run:** laptop throughout, `filename="Terminal
  (laptop)"`; R and Python as Chapter 18: `filename="R console
  (laptop): ch19/explore.R"`, `filename="Python (laptop):
  ch19/explore.py"`; `filename="ch19/build_db.sql"` and
  `ch19/job_settings.sql` for the supplied SQL; interactive DuckDB, if
  shown, `filename="DuckDB (laptop)"` with `prompt="memory D"`
  (*Sections*, *How readers run SQL*).
- **SQL inside shell strings:** double quotes around the SQL, single
  quotes for SQL text values (`'NA'`, `'CDC19'`), so no `'\''` games;
  no column is named with an SQL keyword (`gene_end`, not `end`,
  *Decisions* 4), so no `\"…\"` inside shell strings. Statements over several lines
  inside the quotes, as Chapter 18's `Rscript -e` lines, no line wider
  than ~70 characters.
- **Output layout:** DuckDB's boxed tables in `.console` boxes (or
  transcripts) captured with `NO_COLOR=1` and `.highlight off`, wide boxes kept under ~80
  characters by choosing columns (*to check* in the browser:
  box-drawing characters line up in the theme's code font); SQLite's
  default `|`-separated output for short answers, `.mode column` only
  where a header helps.
- **Comments:** each SQL keyword the first time (`SELECT … FROM`,
  `WHERE`, `ORDER BY`, `LIMIT`, `GROUP BY`, `JOIN … ON`, `LEFT JOIN`,
  `HAVING`, `COPY … TO`, `EXPLAIN`), each `duckdb`/`sqlite3` option
  and dot command (`-c`, `<`, `.mode`, `.import`, `.tables`,
  `.schema`), and each function (`read_csv()`, `count()`, `sum()`,
  `round()`, `regexp_extract()`, `parquet_metadata()`). SQL comments
  start with `--`.
- **Packages:** R comments name DBI, duckdb, dplyr, dbplyr, txdbmaker,
  AnnotationDbi the first time; `library(DBI)` and `library(dplyr)`
  shown; `duckdb::duckdb()` (one call to a package not loaded),
  `txdbmaker::` and `AnnotationDbi::` inside the `Rscript -e` line.
  Python: `import duckdb`, `import pandas as pd`.
- **No annotations.**
- **Tier:** captured, as Chapters 14–18. `scripts/ch19_values.sh`
  builds a scratch project from the pinned files and prints every
  value shown (every `duckdb` and `sqlite3` output, sizes, MD5,
  `EXPLAIN ANALYZE`'s scan box, `file` and `od` lines);
  `scripts/ch19_values.R` and `scripts/ch19_values.py` print §5's
  tabset values. `NO_COLOR=1` and no agent mode (the capture script
  unsets any `AI_AGENT`/`CLAUDECODE` variables; DuckDB 2.x prints a
  different, machine-readable format when it detects an agent,
  *checked*; 1.5.5 does not, *checked* with `CLAUDECODE=1`). Under `set -euo pipefail`: no `… |
  head` previews, as Chapter 15's capture script. The commands that are
  meant to fail (§2's error, the duplicate key, `STRICT`, the locks) are
  run so that their error is captured and the script goes on, and every
  value is compared with the expected one, so a command that succeeds
  with a wrong answer stops the capture.
- **Supplied files:** `ch19/build_db.sql` (and `job_settings.sql`)
  embedded in the chapter; no download.

### Plots

- None. Nothing measured needs a plot; the row-group ranges are a
  figure, the results are tables.

### Animation (manim)

- None. Joins are a stepped SVG.

### Callouts (§3, at most ~3 per screen)

| Section | Type | Content |
|:-------:|:-----|:--------|
| 1 | Learning goals | the five goals above |
| 1 | Before you start | Know / Have, ending with the catch-up line |
| 1 | Key idea | A database is tables with types and rules, plus SQL to ask across them; plain files can be queried too. |
| 2 | Misconception | `sql-equals-null` |
| 4 | Misconception (revisit) | `join-keeps-rows`, in SQL |
| 5 | Pitfall | One writer at a time; a database file has a storage version (the two messages, quoted) |
| 5 | Misconception | `database-file-for-sharing` |
| 7 | Misconception | `sqlite-checks-types` |
| 9 | Pitfall | Without `--mem`, DuckDB plans for the whole node's memory, and its temporary files land beside the data: ask for memory, and set `threads`, `memory_limit`, `temp_directory` in the job |

### Self-checks and exercises (§4)

- **Self-checks** (one per concept section, answer folded):
  - §1: What is the difference between asking DuckDB a question about
    a TSV file and about a table in `yeast.duckdb`? (The SQL is the
    same; the file is read and its types guessed every time, the
    table's types were fixed once, when it was built.)
  - §2: `WHERE padj >= 0.05` returns 102 genes and `WHERE padj < 0.05`
    returns 4. There are 124 genes. Where are the other 18? (Their
    `padj` is `NULL`; a comparison with `NULL` is not true, so `WHERE`
    drops them from both. `WHERE padj IS NULL` finds them.)
  - §3: Why does `counts` have 620 rows when `gene_counts.tsv` has 124?
    (It is long: one row per gene and sample, 124 × 5.)
  - §4: You join a list of 200 different gene names to `genes` and get
    180 rows. How many names found no gene, and how do you list them?
    (20, if no name repeats in `genes`: then each name gives at most one
    row. If a name does repeat, more than 20 are missing, because the
    repeats hide some. `LEFT JOIN … WHERE g.gene_id IS NULL` lists them
    either way. `gene_id` is the key here, `gene_name` is not, so
    check; in this file the 124 names are all different, *checked*.)
  - §5: A colleague wants your four genes in Excel or R, and you have
    `yeast.duckdb`. What do you send? (The table, with `COPY (…) TO
    'results.tsv'`, and a line on columns, units, and `NA`. They do not
    need the database, and their DuckDB may not open it.)
  - §6: Your Parquet file has 50 row groups, and `parquet_metadata()`
    shows that `start` runs from about 100 to 230,000 in every one. Can
    a filter `WHERE start < 5000` skip any group? What would help? (No:
    every group's range reaches below 5,000. Sort by `start` before
    writing; then only the first groups do.)
  - §7: SQLite answers `0` to a count you know is 4, with no error.
    What do you check first? (The stored types: `typeof()` per column;
    a table made by `.import` has untyped columns that hold text, and
    there text compares after every number.)
  - §8: Is a TxDb an R object or a database? (An R object with a SQLite
    database behind it; `saveDb()` writes that database to a file, and
    `sqlite3` opens it.)
  - §9: Your job script has `--cpus-per-task=4` and no `--mem`. DuckDB
    says 4 threads and a memory limit of 301 GiB. Which number is wrong
    for this job, and what do you change? (The memory: DuckDB plans for
    the whole node, and the job gets only the site's default. Add
    `--mem` to the request, and set `memory_limit` below it.)
- **Exercises** (core: 1–3 required; run, inspect, adapt):
  1. **Two samples only.** Predict the number of rows, then adapt §4's
     three-table query to `WT_REP1` and `WT_REP2` (`c.sample IN (…)`).
     (8 rows, 4 genes × 2 samples, both in read pairs. *Checked*,
     `WT_REP1` / `WT_REP2`: YAR010C 17,585 / 8,031; YAR009C 39,591 /
     18,656; CDC19 11,347 / 6,991; EFB1 1,557 / 968.)
  2. **Same answer, two engines.** Per-sample totals from
     `yeast.duckdb` (§3) and from SQLite: create a typed `counts`
     table in a new file, `ch19/counts.sqlite` (`rm -f` first, then
     `CREATE TABLE … STRICT`), load it
     from DuckDB's export (`COPY counts TO 'ch19/counts_long.tsv'
     (DELIMITER '\t')`) with `.import --skip 1` (the table exists, so
     the header line would be data), and compare with Chapter 12
     (84,365 for `WT_REP1`; all five totals match, *checked*).
  3. **Find the unmatched and the repeated.** Make `runs` again (one
     row per run, §4; it was temporary). Predict each answer, then
     query: which `runs` rows have no sample, which samples have no
     run, and which keys repeat in `runs`? (None, none, and `WT_REP1`
     and `RAP1_UNINDUCED_REP2`; *checked*.)
  4. **From your language.** Run exercise 1's query from R (DBI) or
     Python (duckdb), then, in the same language, open
     `ch19/yeast_txdb.sqlite` (`RSQLite::SQLite()` or Python's
     `sqlite3`) and count transcripts per strand (63 on `+`, 60 on `-`,
     *checked* in both).
  5. **Many files as one table** (optional; four-run state): write one
     Parquet file per run from Chapter 10's eight FASTQs into
     `ch19/stats/`, then query `'ch19/stats/*.parquet'` with
     `GROUP BY run ORDER BY run`. (*Checked*, reads / mean `avg_qual` /
     reads below 20: SRR6357070 100,000 / 32.00 / 7,301; SRR6357071
     100,000 / 32.20 / 6,924; SRR6357072 100,000 / 32.70 / 5,964;
     SRR6357076 100,000 / 32.08 / 7,064. Raw reads, both mates: not
     comparable with the count table's totals.)

## Examples and data

- **Toy examples** (in `ch19/`): `genes_of_interest.tsv` (3 names,
  one missing from chromosome I); `toy.sqlite` (`samples`,
  `samples_strict`, `n`: §7's affinity and `STRICT`); `runs` (a
  temporary table in §4, 7 rows from `count_samples.tsv`). All
  *checked*.
- **From the project, no download:** `yeast.duckdb` (4 tables:
  `samples` 5 rows, `results` 124, `counts` 620, `genes` 124;
  2,371,584 bytes when first built with DuckDB 1.5.5, *checked*; database files are not
  byte-for-byte reproducible, so no MD5); `results.sqlite` (124 rows,
  all text; with the index after §7); `de_genes.tsv` (header + 4
  rows); `yeast_txdb.sqlite` (53,248 bytes, 123 transcripts, built
  with txdbmaker 1.2.0, RSQLite 3.54.1).
- **Derived from the running dataset:** `ch19/read_stats.tsv` (MD5
  `1e032539741a28ae8315f14aca7694e6`, as Chapter 18; re-checked when
  seqkit changes); `read_stats.parquet` (1,183,940 bytes on the Mac, 1,207,325 on Linux, 10 row
  groups of 10,240 rows, 7,840 in the last) and
  `read_stats_sorted.parquet` (990,537 and 1,014,627 bytes) written by DuckDB 1.5.5
  with `ROW_GROUP_SIZE 10000` (*checked*).
- **Key values** (*checked*): 4 genes with padj < 0.05 (YAR010C,
  YAR009C, YAL038W/CDC19, YAL003W/EFB1); 106 with `padj`, 18 `NULL`;
  `WT_REP1` total 84,365; 868 rows and 168,730 after the doubling join;
  per-mate 32.05 / 3,049 and 31.94 / 4,252; sorted group 0 spans
  2.0–21.46; 7,301 reads below 20; SQLite 0 / 22 / 4.
- **No new download**, so no `data/README.md` row and no manifest row.
- **Where commands run:** laptop; same on a login node (small files);
  §9's script as a batch job (*checked* on Nova, Ceres, and Atlas).

## Misconceptions

New entries for `misconceptions.yml` (added when the plan is agreed):

- `sql-equals-null`: "`WHERE padj = NULL` finds the rows with no
  value." Reality: an ordinary comparison with `NULL` is neither true
  nor false, so `= NULL` finds nothing, and missing values fall out of both
  `padj < 0.05` and `NOT (padj < 0.05)`. Use `IS NULL`. Probe: 124
  genes, 4 below 0.05, 102 not below; where are the rest? (`NULL`
  padj, 18 genes.) [§2 callout, `tbl-null-logic`, self-check]
- `database-file-for-sharing`: "A `.duckdb` file is the best way to send
  someone my tables." Reality: it opens only in DuckDB, and only in
  versions that read its storage version (a 2.0.1 file with default
  settings does not open in 1.5.5). Start from what the other person
  needs: for a table, TSV or Parquet, exported with `COPY … TO`, with
  columns, units, and the missing marker described. (If they need the
  whole database with its keys, SQLite is the portable choice: the
  format is documented and stable, and the Library of Congress lists it
  among its preferred formats for datasets, *checked* 2026-12-15.)
  Probe: a reviewer asks for your tables; you have `yeast.duckdb`. What
  do you send? (TSV or Parquet exports with a README.) [§5 callout,
  self-check]
- `sqlite-checks-types`: "A column declared `INTEGER` holds only
  integers." Reality: in SQLite, declared types are preferences (type
  affinity): `'007'` becomes 7, and an untyped or `.import`ed table
  stores numbers as text, so comparisons silently go wrong; `STRICT`
  tables refuse what cannot be converted (`'abc'`), but still turn
  `'007'` into 7, as DuckDB does. DuckDB enforces types, and stopped at
  the same query. Probe: `SELECT count(*) … WHERE padj < 0.05`
  gives 0 after `.import`; why? (The columns have no type, every value
  is text, and there text sorts after every number.) [§7 callout, self-check]

Revisited (`chapters:` gains `19-databases`): `reader-keeps-text` (§2:
DuckDB reads `NA` and makes the column text), `filter-drops-na` (§2:
`NULL` in `WHERE`), `join-keeps-rows` (§4: both checks in SQL),
`cpus-sets-threads` (§9: DuckDB's `threads`). Not `index-is-optional`:
that entry is about a `.bai` that is missing or stale, and an SQL index
really is optional (same answer without it, only slower), so revisiting
it here would contradict it.

## Links to other chapters and books

- **Builds on:** Chapter 11 (SQL named), 12 (the tables; `NA` in a
  filter; 84,365), 13 (pandas), 14 (joins, tidy data, types, missing
  values), 15 (missing names; `.fai`), 16 (`.bai`), 17 (GTF; CDC19;
  `not_in_genome`), 18 (Parquet, row groups, `read_stats.tsv`, magic
  numbers, `tbl-format-choice`), 10 (threads, memory, `$TMPDIR`, job
  arrays).
- **Leads to:** Chapter 20 (Ensembl, NCBI, biomaRt, REST; annotation
  packages as downloads; DuckDB's `httpfs` for URLs), 23 (pinning one
  release across three packages), 26 (nf-core outputs as tables to
  query), 29 (why indexes and sorting make lookups fast), 35 (timing
  queries; parallel work), 38 (data in the cloud, queried in place);
  Transcriptomics (TxDb, `EnsDb`, `tximport`'s `tx2gene` built from
  a TxDb).

## Official links to include

All return HTTP 200 (*checked* 2026-12-14) unless marked.

- DuckDB documentation, the 1.5 pages, because the book runs 1.5.5 and
  the `stable` addresses now lead to 2.0 (all ten return 200, *checked*
  2026-12-15):
  <https://duckdb.org/docs/1.5/>;
  concurrency <https://duckdb.org/docs/1.5/connect/concurrency>;
  Parquet <https://duckdb.org/docs/1.5/data/parquet/overview>;
  storage and versions
  <https://duckdb.org/docs/1.5/internals/storage>; tuning (threads,
  memory) <https://duckdb.org/docs/1.5/guides/performance/how_to_tune_workloads>;
  `UNPIVOT` <https://duckdb.org/docs/1.5/sql/statements/unpivot>;
  constraints <https://duckdb.org/docs/1.5/sql/constraints>;
  transactions <https://duckdb.org/docs/1.5/sql/statements/transactions>;
  Parquet metadata <https://duckdb.org/docs/1.5/data/parquet/metadata>;
  storage and memory on a server
  <https://duckdb.org/docs/1.5/guides/performance/environment>.
- DuckDB for R: <https://r.duckdb.org/>.
- SQLite: SQL as SQLite understands it <https://sqlite.org/lang.html>;
  datatypes and affinity <https://sqlite.org/datatype3.html>; `STRICT`
  tables <https://sqlite.org/stricttables.html>; `EXPLAIN QUERY PLAN`
  <https://sqlite.org/eqp.html>; over a network
  <https://sqlite.org/useovernet.html>; the command line and `.import`
  <https://sqlite.org/cli.html>; foreign keys
  <https://sqlite.org/foreignkeys.html>.
- Library of Congress, preferred formats for datasets:
  <https://www.loc.gov/preservation/resources/rfs/data.html>.
- Python `sqlite3` (parameters, "placeholders"):
  <https://docs.python.org/3/library/sqlite3.html>.
- DBI <https://dbi.r-dbi.org/>; RSQLite <https://rsqlite.r-dbi.org/>;
  dbplyr <https://dbplyr.tidyverse.org/>.
- Bioconductor: txdbmaker <https://bioconductor.org/packages/txdbmaker/>;
  AnnotationDbi <https://bioconductor.org/packages/AnnotationDbi/>;
  org.Sc.sgd.db <https://bioconductor.org/packages/org.Sc.sgd.db/>.
- gffutils: <https://daler.github.io/gffutils/>.
- Ensembl public MySQL servers
  <https://www.ensembl.org/info/data/mysql.html> and BioMart
  <https://www.ensembl.org/info/data/biomart/index.html> (on
  2026-12-14 both redirect to the `jun2026` archive site; *to check* at
  drafting). UCSC's public server
  <https://genome.ucsc.edu/goldenPath/help/mysql.html>.

## Further reading (candidates)

All verified with scite on 2026-12-14 (DOI resolves, no editorial
notices); BibTeX to be fetched from the DOI at drafting (keys follow
the series rule). Two are already in `references.bib`.

- **Raasveldt & Mühleisen 2019**, "DuckDB: an embeddable analytical
  database", *SIGMOD '19*, doi:10.1145/3299869.3320212. Why an
  in-process, column-oriented engine; short. New entry.
- **Gaffney et al. 2022**, "SQLite: past, present, and future",
  *PVLDB* 15(12), doi:10.14778/3554821.3554842. Where SQLite is used
  and how it compares with DuckDB, by SQLite's developers and the
  University of Wisconsin. New entry.
- **Lawrence et al. 2013**, "Software for computing and annotating
  genomic ranges", *PLoS Comput Biol*,
  doi:10.1371/journal.pcbi.1003118. GenomicRanges and the
  `TxDb`/annotation infrastructure §8 opens (`lawrence2013software`,
  already in the bib).
- **Huber et al. 2015**, "Orchestrating high-throughput genomic
  analysis with Bioconductor", *Nature Methods*,
  doi:10.1038/nmeth.3252 (`huber2015orchestrating`, already in the
  bib). Annotation packages in the Bioconductor picture.
- **Codd 1970**, "A relational model of data for large shared data
  banks", *CACM*, doi:10.1145/362384.362685. The idea of tables and
  keys, for the curious; optional. (scite flags one citing paper
  arguing that fast-changing biological data fit fixed schemas poorly;
  a fair point to mention in the annotation.)
- Not here: **Kinsella et al. 2011**, the Ensembl BioMart paper
  (doi:10.1093/database/bar030), belongs to Chapter 20, whose plan does
  not list it yet.
- Non-paper anchors: the DuckDB documentation and SQLite's "Datatypes
  in SQLite" page (official links above).

## Checks to capture

1. Every DuckDB output re-captured by the capture script with
   **1.5.5** (§2's error, §1–§6 and §9 were re-run with 1.5.5 on
   2026-12-14) in a plain terminal format (`NO_COLOR=1`, no agent
   variables).
2. (done: 1.5.5's error has the same wording plus a `LINE 1:`
   pointer.)
3. (done: it enforces it; message in §3, *Decisions* 8.)
4. (done: exercises 1–5.)
5. (done: works when every program opens it read-only, §5.)
6. (done: the note prints once per session, and `~/.duckdb` is not
   created, §5.)
7. (done: §7.)
8. txdbmaker's full output on standard error (§8) (done with the published pair: §8).
9. **On Nova, Ceres, and Atlas**, in an interactive job
   (`--cpus-per-task=2 --mem=4G`): DuckDB's `threads` and
   `memory_limit` defaults; §9's job as a real job; a `.duckdb` and a `.sqlite` file on
   project storage (open, write, read; any lock errors). (done
   2026-12-15: §9, `chapter_19_checks.md`.)
10. (done 2026-12-15 on the clusters and WSL: `od` the same, GNU and
    uutils; `file` differs by version, §7.)
11. Box-drawing output in the theme's code font (alignment) and the
    widest boxes (§1's first box, 130; §3's `genes` preview, 88 characters: choose columns
    there; §4's join, 80).
12. Fresh `pixi install --locked` with the combined Chapter 17 + 18 +
    19 pair: done on osx-64 and on linux-64 (Nova, Ceres, Atlas,
    `chapter_18_checks.md`), and on osx-arm64 (2026-12-15,
    `chapter_19_checks.md`). Still to run: the upgrade from
    the pair before it. DuckDB for R, dbplyr, and txdbmaker **loading**
    *checked* on osx-64, linux-64, and osx-arm64.
13. The `tests/catchup/ch20.sh` smoke run, on Linux in CI and on the
    Mac.
14. Earlier chapters' captured R output with dbplyr and txdbmaker
    loaded nowhere but here: nothing should change; spot-check
    Chapter 12's `library(dplyr)` output with dbplyr installed.

## Drafting tasks (beyond the chapter itself)

1. `setup/pixi.toml`, `pixi.lock`, `env-versions.tsv` (*Environment*);
   one combined pair and row for Chapters 17–19 (*Decisions* 2), in
   place 2026-12-14.
2. Catch-up: `LAST_KNOWN` 20; `tests/catchup/ch20.sh` with the smoke
   run; CI list; `tests/catchup/ch19.sh`'s last command matched to
   §1.
3. Chapter 2's `tbl-setup-by-chapter`: the **20** row.
4. `misconceptions.yml`: three new entries, four revisits.
5. `PLAN_CHAPTERS.md` and `chapters/19-databases.qmd` stub: the topic
   list in the chapter's order, and a revision line (when the plan is
   agreed).
6. `references.bib`: two or three new entries from their DOIs (Codd optional).
7. Chapter 18 (drafted): its sentence that promises skipping blocks of
   rows (`18-efficient-formats.qmd`, line 825) points at
   `@sec-databases-parquet` once that section exists.
8. `index.qmd`: nothing changes (label stays core).
9. `tests/apple-silicon/ch19/`: `boxes.sh` is copied from this plan;
   replace it with `scripts/ch19_values.sh`, regenerate `expected.txt`
   (`ch19.sh --expected`), push, and run the workflow again for 19.
   Chapter 20 then needs its own run (`-f chapter=20` tests `ch20.sh`).

## Austin's notes

-

## Decisions (Austin, 2026-12-14)

The seven open questions of the first draft, decided as recommended
(in an interactive review), and one from the plan's review (8); the
text above follows them.

1. **Nothing added to the project.** The database and every file of
   the chapter are practice files in `ch19/`; no snapshot, no
   catch-up step beyond the environment. Chapter 20's plan decides
   whether a project script (e.g. `src/10_…` writing a database in
   `results/`) earns its place.
2. **One environment release for Chapters 17–19.** Draft in chapter
   order, solve the lock once, publish one `pixi.toml` + `pixi.lock`
   pair and one `env-versions.tsv` row, so readers update once. **In
   place 2026-12-14** (row `2026-12-14-ch17-19`), pushed to `main`,
   which is where the download URL points (the book has no release tags
   yet).
3. **SQLite keeps its own section** (§7: affinity vs `STRICT`, keys,
   indexes, the silent 0 / 22 / 4), plus §8's TxDb. DuckDB stays the
   working tool for §1–§6.
4. **`gene_start` / `gene_end`** in the `genes` table (from the GTF's
   `start` and `end`), so no query needs `\"end\"` in a shell string;
   one comment in `build_db.sql` says why (*checked* 2026-12-14: the
   rebuilt database gives §4's box above, 80 characters wide).
5. **txdbmaker joins the `r` feature** (1.2 MB) for §8's hands-on
   TxDb from the reader's GTF.
6. **DBI + dbplyr** in §5's R tab (`show_query()` kept).
7. **DuckDB 1.5.5 everywhere** (command line, R, Python, pinned
   `1.5.5.*`). §6 teaches row-group skipping from
   `parquet_metadata()`'s minimum and maximum per group, shows 1.5.5's
   `Filters:` in the scan box as the pushdown, and quotes DuckDB
   2.0.1's "Row Groups Scanned: 1 / 10" once as captured output,
   labeled with its version. Revisit the pin only if the book moves
   to an R release with a newer `r-duckdb`.
8. **Primary keys declared in `build_db.sql`** (2026-12-15, found in
   the review of the plan): four `ALTER TABLE … ADD PRIMARY KEY` lines,
   so §1's "keys that stay unique" and `fig-ch19-schema`'s keys are
   true of the reader's database, and §3 shows a duplicate refused.
   Foreign keys are named, not declared.

## Codex review (2026-12-15)

`chapter_19_codex_review.md`, read point by point; every claim that
could be run here was re-run in the scratch project first, and all of
them reproduced.

**Taken:**

- The opening question is answered in §4 itself (20 rows, long, sorted,
  with `layout`); exercise 1 adapts it to 8 rows.
- The comparison is named, and counts carry their unit (read pairs or
  reads). The totals per layout are gone: they added the two units up.
- `with_padj` for `tested`; `FILTER (WHERE …)`.
- Declared keys vs relationships that only match by value: text,
  figure, and an anti-join check. Positions labeled; the empty-ID gap
  of `regexp_extract()`.
- `build_db.sql` in one transaction, run with `-bail`; SQLite files
  start fresh (a second import gave 249 rows); the typed repair has its
  own table.
- §6 keeps "can be skipped", "filter in the scan", and "was skipped"
  apart; the metadata query is shown, with casts; a self-check with
  numbers, not Roman numerals.
- §9: private temporary folder, variables tested first (an unset
  `TMPDIR` silently gave an empty folder), writer closes before readers
  open, one Parquet file per job.
- The same SQL and columns in both language tabs; `counts_df`; exercise
  4 in one language.
- Storage version rather than engine version; sharing starts from what
  the other person needs.
- TxDb "backed by" SQLite; `transcripts()` not for `OrgDb`; services
  apart from engines.
- One SQL reference table, after the joins; folder partitioning
  dropped; the BioMart paper left to Chapter 20; exercise 5's values;
  a fuller `ch20.sh`.

**Not taken, or only in part:**

- *§5 and §9 as side paths:* they stay on the path. Running SQL from R
  or Python is learning goal 4, and most readers work on a cluster.
  Both are short, and §5 needs only one tab.
- *dplyr and pandas equivalents only in the tabs:* they stay in
  `tbl-sql-reference`; readers come from Chapter 14 and know those
  verbs.
- *Drop the `explore.R` / `explore.py` names:* kept, as in Chapter 18;
  one line now says what they are.
- *The chromosome self-check as wrong:* it was right (text order puts
  `V` between `I` and `XVI`), but Roman numerals distract, so replaced.
- *`FILTER` out of the beginner path:* kept in its standard spelling;
  one query shows the 4, 102, and 18 side by side.
- *DuckDB's mixed-type comparisons* stay a drafting note in §2, not
  reader text.

## Open questions

- None open.
- Cluster checks done 2026-12-15 (`chapter_19_checks.md`).
- Next: drafting. WSL and Apple silicon checked the same day. Left in
  *Checks to capture*: the upgrade from the previous environment, and what the capture script and the browser show.

## Drafting notes (2026-12-15)

`chapters/19-databases.qmd` is drafted from this plan. Where it differs:

- **SQLite output is shown as boxes.** The plan's `7|integer` lines were
  captured through a pipe; sqlite3 3.54.1 in a terminal prints boxes. The
  text says what a pipe and older versions print.
- **`runs` is a file**, `ch19/runs.tsv`, not a temporary table, so each
  box stands alone and the database keeps its four tables.
- **§9 shows the whole job script** with its `#SBATCH` header.
- **`ORDER BY`** added to the coverage joins, so that everybody's rows
  come in the printed order.
- The Python tab uses `print()`, as Chapter 18 does.
- `tests/apple-silicon/ch19.sh` now runs `scripts/ch19_values.sh --here`;
  its copies of the plan's commands are gone. Passed on GitHub with the
  drafted chapter (`1516036`), no differences from the Intel Mac.

Checked on the Intel Mac: every `Terminal (laptop)` box was run in order
from the chapter's text and compared with the output printed under it;
`ch19_values.sh`, `make check`, and the catch-up test for 20 pass.

**After the chapter's Codex review** (`reviews/chapter_19_codex_review.md`,
2026-12-15): transfer command for the job; reads per mate checked before
Parquet; the three links of the schema checked; what 620 and 20 prove;
Exercise 1's answer; when a row group can be skipped; read-only opens of
the TxDb; the smaller wording points. Not taken: a separate completeness
query before the worked join (with unique keys, the 20 rows prove it), new
terms in the schema figure, and the transcript class for the `file` box
(it has it).
