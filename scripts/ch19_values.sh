#!/usr/bin/env bash
# ch19_values.sh -------------------------------------------------------------
# Rebuilds every value Chapter 19 (databases) shows: SQL on the project's
# TSV files, ch19/yeast.duckdb built by the chapter's own build_db.sql,
# the joins and their two checks, the per-read table as Parquet with and
# without sorting, SQLite's types, its silent 0 / 22 / 4, an index, the
# TxDb as a SQLite file, section 9's job script run by hand, and the
# exercises. Then runs scripts/ch19_values.R and scripts/ch19_values.py
# (the R | Python tabs, and the one-writer pitfall).
# Every number the text depends on is checked with expect(): the script
# stops at the first one that differs. Commands that are meant to fail go
# through fails(), which checks their message.
#
#   bash scripts/ch19_values.sh [workdir]      (from the book repo)
#   bash scripts/ch19_values.sh --here         (in a book folder that has
#     no ch19/, with its own environment: tests/apple-silicon/ch19.sh)
#
# In [workdir] (default: a new temporary folder) it builds a stand-in
# ~/bioinf-computing with the pinned test reads, the GTF, and Chapter 12's
# tables. Commands run with the repository's environment
# (setup/pixi.toml), installed with Chapter 15's post-link setting.
#
# Standard output is the same on every computer; what differs (Parquet
# sizes, threads, memory, versions of `file`) goes to standard error.
#
# Run 2026-12-15 on osx-64: DuckDB 1.5.5 (command line, R, Python), SQLite
# 3.54.1, R 4.4.3 (DBI 1.4.0, dbplyr 2.6.0, RSQLite 3.54.1, txdbmaker
# 1.2.0), Python 3.12.16, seqkit 2.14.0.
# Inputs and checksums: data/README.md. Code: MIT (LICENSE-CODE).
set -euo pipefail
BOOK=$(cd "$(dirname "$0")/.." && pwd)
QMD=$BOOK/chapters/19-databases.qmd
TESTDATA="https://raw.githubusercontent.com/nf-core/test-datasets/9dd6d014f560e182047992834a8d267214fbccd1"
# Plain output; DuckDB 2 prints another format when it finds an AI agent
export NO_COLOR=1
unset AI_AGENT CLAUDECODE
h() { printf '\n=== %s\n' "$*"; }
expect() {   # what expected actual
  if [[ $2 == "$3" ]]; then echo "ok  $1: $3"
  else echo "MISMATCH $1: expected '$2', got '$3'" >&2; exit 1; fi
}
either() {   # what file size-on-macOS size-on-Linux
  local b; b=$(bytes "$2"); echo "$1: $b bytes" >&2
  [[ $b == "$3" || $b == "$4" ]] || { echo "MISMATCH $1: $b" >&2; exit 1; }
}
fails() {   # message command...: must fail, and say this
  local msg=$1 out; shift
  if out=$("$@" 2>&1); then echo "MISMATCH: should fail: $*" >&2; exit 1; fi
  grep -qF -- "$msg" <<<"$out" || { echo "MISMATCH: $* said: $out" >&2; exit 1; }
  printf '%s\n' "$out"
}
fetch() {   # url dest md5
  [[ -f $2 && $(md5sum < "$2" | cut -c1-32) == "$3" ]] && return
  curl -fsSL --retry 2 -o "$2" "$1"
  [[ $(md5sum < "$2" | cut -c1-32) == "$3" ]] || { echo "checksum: $2" >&2; exit 1; }
}
bytes() { wc -c < "$1" | tr -d ' '; }
block() {   # filename: the chapter's code block with this filename=
  awk -v f="filename=\"$1\"" '/^```\{/ && index($0, f) { on = 1; next } /^```/ { on = 0 } on' "$QMD" > "$1"
  [[ -s $1 ]] || { echo "$1 is not in the chapter" >&2; exit 1; }
}
val() { duckdb -csv -noheader "$@"; }   # one bare answer
sval() { sqlite3 -list "$@"; }           # the same from SQLite
# In a terminal, sqlite3 prints boxes; in a pipe it needs -box for that
box() { sqlite3 -box "$@"; }

if [[ ${1:-} == --here ]]; then
  set +u   # the activation scripts read unset variables
  eval "$(pixi shell-hook)"
  set -u
  [[ ! -e ch19 ]] || { echo "ch19/ already exists: run this in a throwaway home" >&2; exit 1; }
else
  W=${1:-$(mktemp -d)}
  set +u   # the activation scripts read unset variables
  eval "$(pixi shell-hook --manifest-path "$BOOK/setup/pixi.toml")"
  set -u
  P="$W/bioinf-computing"; S="$W/bioinf-computing-shared/references/yeast_R64-1-1_test"
  mkdir -p "$P/data/raw" "$P/data/meta" "$P/data/counts" "$S"
  while read -r run m1 m2; do
    fetch "$TESTDATA/testdata/GSE110004/${run}_1.fastq.gz" "$P/data/raw/${run}_1.fastq.gz" "$m1"
    fetch "$TESTDATA/testdata/GSE110004/${run}_2.fastq.gz" "$P/data/raw/${run}_2.fastq.gz" "$m2"
  done <<'RUNS'
SRR6357070 d19f3c7a8b4016fa641458257b99a1a1 d126cc66ed169f69af2c07da0dd73e02
SRR6357071 fd11dc240712f88f1f800656fc59b6ab 3325feca06747fa80e34daed0dc57de4
SRR6357072 63534a634de5efa0273fa812932b0ed1 4c7fb08dc831bc372bb6e827182f6ff7
SRR6357076 e026fe5743035e52b7b40606b4c05fba 00377e768cfd005fb8556d17fd2ee239
RUNS
  fetch "$TESTDATA/reference/genes.gtf.gz" "$S/genes.gtf.gz" 504334f6741ee771c665ae845429087f
  cp "$BOOK"/setup/snapshots/ch12/data/counts/*.tsv "$P/data/counts/"
  cp "$BOOK/setup/snapshots/ch12/data/meta/count_samples.tsv" "$P/data/meta/"
  [[ -e $P/data/ref ]] || ln -s "$S" "$P/data/ref"
  cd "$P"
  rm -rf ch19
fi
DB=ch19/yeast.duckdb
RES="read_csv('data/counts/deseq2_results.tsv', nullstr = 'NA')"

# --- Section 1 ------------------------------------------------------------------------
h "1. SQL on a TSV file"
mkdir -p ch19
duckdb -c "
  SELECT gene_id, log2FoldChange, padj
  FROM 'data/counts/deseq2_results.tsv' LIMIT 3;"
h "1. the query of the interactive prompt"
duckdb -c "SELECT count(*) AS genes FROM 'data/counts/deseq2_results.tsv';"

# --- Section 2 ------------------------------------------------------------------------
h "2. a text column refuses the comparison"
fails "Cannot compare values of type VARCHAR and type DECIMAL(3,2)" duckdb -c "
  SELECT gene_id, padj FROM 'data/counts/deseq2_results.tsv'
  WHERE padj < 0.05;"
h "2. DESCRIBE"
# .highlight off: 1.5.5 prints color codes here even with NO_COLOR=1
duckdb -c ".highlight off" -c "DESCRIBE SELECT * FROM 'data/counts/deseq2_results.tsv';"
h "2. nullstr, ORDER BY, LIMIT"
duckdb -c "
  SELECT gene_id, round(log2FoldChange, 2) AS lfc, padj
  FROM read_csv('data/counts/deseq2_results.tsv', nullstr = 'NA')
  WHERE padj < 0.05
  ORDER BY padj
  LIMIT 5;"
h "2. NULL"
duckdb -c "
  SELECT count(*) AS genes, count(padj) AS with_padj,
         count(*) FILTER (WHERE padj < 0.05) AS below,
         count(*) FILTER (WHERE NOT (padj < 0.05)) AS not_below
  FROM read_csv('data/counts/deseq2_results.tsv', nullstr = 'NA');"
expect "genes, with padj, below, not below, >= 0.05" 124,106,4,102,102 "$(val -c "
  SELECT count(*), count(padj), count(*) FILTER (WHERE padj < 0.05),
         count(*) FILTER (WHERE NOT (padj < 0.05)),
         count(*) FILTER (WHERE padj >= 0.05) FROM $RES;")"
duckdb -c "
  SELECT count(*) AS equals_null FROM $RES
  WHERE padj = NULL;"
duckdb -c "
  SELECT count(*) AS is_null FROM $RES
  WHERE padj IS NULL;"
expect "= NULL, IS NULL" 0,18 "$(val -c "SELECT (SELECT count(*) FROM $RES WHERE padj = NULL), (SELECT count(*) FROM $RES WHERE padj IS NULL);")"

# --- Section 3 ------------------------------------------------------------------------
h "3. build_db.sql, as the chapter prints it"
block ch19/build_db.sql
duckdb -bail $DB < ch19/build_db.sql
expect "silent the second time too" "" "$(duckdb -bail $DB < ch19/build_db.sql 2>&1)"
echo "yeast.duckdb: $(bytes $DB) bytes after two runs" >&2
h "3. what is inside"
duckdb -c ".highlight off" $DB -c "SHOW TABLES;"
duckdb -c ".highlight off" $DB -c "DESCRIBE counts;"
duckdb $DB -c "SELECT count(*) AS n FROM counts;"
duckdb $DB -c "
  SELECT gene_id, gene_name, biotype, gene_start, gene_end, strand
  FROM genes LIMIT 3;"
expect "rows" 5,124,620,124,124 "$(val $DB -c "SELECT (SELECT count(*) FROM samples), (SELECT count(*) FROM results), (SELECT count(*) FROM counts), (SELECT count(*) FROM genes), (SELECT count(DISTINCT gene_id) FROM genes);")"
duckdb $DB -c "
  SELECT count(*) AS empty_ids FROM genes WHERE gene_id = '';"
expect "genes with an empty ID; different names" 0,124 "$(val $DB -c "SELECT count(*) FILTER (WHERE gene_id = ''), count(DISTINCT gene_name) FROM genes;")"
expect "keys" 4 "$(val $DB -c "SELECT count(*) FROM duckdb_constraints() WHERE constraint_type = 'PRIMARY KEY';")"
h "3. the keys at work"
fails 'Duplicate key "gene_id: YAL038W" violates primary key constraint' duckdb $DB -c "
  INSERT INTO genes
  SELECT * FROM genes WHERE gene_id = 'YAL038W';"
fails 'NOT NULL constraint failed: genes.gene_id' duckdb $DB -c "INSERT INTO genes (gene_name) VALUES ('x');"
h "3. a failed rebuild leaves the old tables"
sed 's/genes.gtf.gz/no_such.gtf.gz/' ch19/build_db.sql > ch19/bad.sql
got=0; duckdb -bail $DB < ch19/bad.sql 2> ch19/bad.txt || got=$?
expect "exit status, errors" "1 1" "$got $(grep -c Error ch19/bad.txt)"
expect "rows afterward" 620,124 "$(val $DB -c "SELECT (SELECT count(*) FROM counts), (SELECT count(*) FROM genes);")"
rm ch19/bad.sql ch19/bad.txt
h "3. GROUP BY"
duckdb $DB -c "
  SELECT sample, sum(count) AS total
  FROM counts GROUP BY sample ORDER BY sample;"
expect "WT_REP1" 84365 "$(val $DB -c "SELECT sum(count) FROM counts WHERE sample = 'WT_REP1';")"
duckdb $DB -c "
  SELECT biotype, count(*) AS genes
  FROM genes GROUP BY biotype ORDER BY genes DESC, biotype;"

# --- Section 4 ------------------------------------------------------------------------
h "4. the opening question, first half"
duckdb $DB -c "
  SELECT r.gene_id, g.gene_name, g.gene_start, g.gene_end,
         round(r.log2FoldChange, 2) AS lfc, r.padj
  FROM results AS r JOIN genes AS g ON r.gene_id = g.gene_id
  WHERE r.padj < 0.05
  ORDER BY r.padj;"
h "4. the second half: with the counts"
duckdb $DB -c "
  SELECT g.gene_name, g.gene_start, g.gene_end,
         c.sample, s.layout, c.count
  FROM results AS r
  JOIN genes   AS g ON r.gene_id = g.gene_id
  JOIN counts  AS c ON r.gene_id = c.gene_id
  JOIN samples AS s ON c.sample = s.sample
  WHERE r.padj < 0.05
  ORDER BY r.padj, c.sample;"
h "4. COPY ... TO"
duckdb $DB -c "
  COPY (
    SELECT r.gene_id, g.gene_name, g.gene_start, g.gene_end, r.padj
    FROM results AS r JOIN genes AS g ON r.gene_id = g.gene_id
    WHERE r.padj < 0.05 ORDER BY r.padj
  ) TO 'ch19/de_genes.tsv' (DELIMITER '\t');"
cat ch19/de_genes.tsv
expect "lines" 5 "$(wc -l < ch19/de_genes.tsv | tr -d ' ')"
h "4. coverage"
printf 'gene_name\nCDC19\nACT1\nPAU8\n' > ch19/genes_of_interest.tsv
duckdb $DB -c "
  SELECT i.gene_name, g.gene_id, g.gene_start
  FROM 'ch19/genes_of_interest.tsv' AS i
  JOIN genes AS g ON i.gene_name = g.gene_name
  ORDER BY g.gene_start;"
duckdb $DB -c "
  SELECT i.gene_name, g.gene_id, g.gene_start
  FROM 'ch19/genes_of_interest.tsv' AS i
  LEFT JOIN genes AS g ON i.gene_name = g.gene_name
  ORDER BY g.gene_start;"
duckdb $DB -c "
  SELECT i.gene_name
  FROM 'ch19/genes_of_interest.tsv' AS i
  LEFT JOIN genes AS g ON i.gene_name = g.gene_name
  WHERE g.gene_id IS NULL;"
expect "ANTI JOIN" ACT1 "$(val $DB -c "SELECT gene_name FROM 'ch19/genes_of_interest.tsv' ANTI JOIN genes USING (gene_name);")"
duckdb $DB -c "
  SELECT
    (SELECT count(*) FROM counts ANTI JOIN samples USING (sample))
      AS no_sample,
    (SELECT count(*) FROM counts ANTI JOIN genes USING (gene_id))
      AS no_gene,
    (SELECT count(*) FROM counts ANTI JOIN results USING (gene_id))
      AS no_result;"
expect "counts without a sample, a gene, a result" 0,0,0 "$(val $DB -c "SELECT (SELECT count(*) FROM counts ANTI JOIN samples USING (sample)), (SELECT count(*) FROM counts ANTI JOIN genes USING (gene_id)), (SELECT count(*) FROM counts ANTI JOIN results USING (gene_id));")"
h "4. cardinality"
duckdb $DB -c "
  COPY (
    SELECT sample, unnest(string_split(runs, ',')) AS run
    FROM samples ORDER BY run
  ) TO 'ch19/runs.tsv' (DELIMITER '\t');"
cat ch19/runs.tsv
duckdb $DB -c "
  SELECT count(*) AS n,
         sum(c.count) FILTER (WHERE c.sample = 'WT_REP1') AS wt_rep1
  FROM counts AS c JOIN 'ch19/runs.tsv' AS u ON c.sample = u.sample;"
expect "rows, WT_REP1 doubled" 868,168730 "$(val $DB -c "SELECT count(*), sum(c.count) FILTER (WHERE c.sample = 'WT_REP1') FROM counts AS c JOIN 'ch19/runs.tsv' AS u ON c.sample = u.sample;")"
duckdb $DB -c "
  SELECT sample, count(*) AS n FROM 'ch19/runs.tsv'
  GROUP BY sample HAVING count(*) > 1
  ORDER BY sample;"

# --- Section 6 ------------------------------------------------------------------------
h "6. the per-read table, and Parquet from DuckDB"
printf 'run\tmate\tread_id\tlength\tgc\tavg_qual\n' > ch19/read_stats.tsv
for m in 1 2; do
  seqkit fx2tab -n -i -l -g -q data/raw/SRR6357070_$m.fastq.gz |
    awk -v m="$m" 'BEGIN { OFS = "\t" } { print "SRR6357070", m, $0 }' \
      >> ch19/read_stats.tsv
done
cut -f 2 ch19/read_stats.tsv | sort | uniq -c
expect "lines" 100001 "$(wc -l < ch19/read_stats.tsv | tr -d ' ')"
expect "MD5 (as Chapter 18's)" 1e032539741a28ae8315f14aca7694e6 "$(md5sum < ch19/read_stats.tsv | cut -c1-32)"
duckdb -c "
  COPY (
    SELECT * FROM read_csv('ch19/read_stats.tsv', nullstr = 'NaN')
  ) TO 'ch19/read_stats.parquet' (ROW_GROUP_SIZE 10000);"
duckdb -c "
  COPY (
    SELECT * FROM read_csv('ch19/read_stats.tsv', nullstr = 'NaN')
    ORDER BY avg_qual
  ) TO 'ch19/read_stats_sorted.parquet' (ROW_GROUP_SIZE 10000);"
either read_stats.parquet ch19/read_stats.parquet 1183940 1207325
either read_stats_sorted.parquet ch19/read_stats_sorted.parquet 990537 1014627
duckdb -c "
  SELECT mate, round(avg(avg_qual), 2) AS mean_qual,
         count(*) FILTER (WHERE avg_qual < 20) AS low
  FROM 'ch19/read_stats.parquet'
  GROUP BY mate ORDER BY mate;"
expect "gc missing" 87 "$(val -c "SELECT count(*) FROM 'ch19/read_stats.parquet' WHERE gc IS NULL;")"
h "6. the row groups' ranges"
for f in read_stats read_stats_sorted; do
  duckdb -c "
  SELECT row_group_id, row_group_num_rows AS n,
         CAST(stats_min_value AS DOUBLE) AS min_qual,
         CAST(stats_max_value AS DOUBLE) AS max_qual
  FROM parquet_metadata('ch19/$f.parquet')
  WHERE path_in_schema = 'avg_qual' ORDER BY row_group_id;"
done
candidates() { val -c "SELECT count(*) FROM parquet_metadata('$1') WHERE path_in_schema = 'avg_qual' AND CAST(stats_min_value AS DOUBLE) < 20;"; }
expect "groups that can hold a read below 20" "10 1" "$(candidates ch19/read_stats.parquet) $(candidates ch19/read_stats_sorted.parquet)"
h "6. the filter in the scan (the plan without its times)"
duckdb -c "
  EXPLAIN ANALYZE
  SELECT count(*) FROM 'ch19/read_stats_sorted.parquet'
  WHERE avg_qual < 20;" | grep -vE 'Total Time|[0-9]s '
expect "reads below 20" 7301 "$(val -c "SELECT count(*) FROM 'ch19/read_stats_sorted.parquet' WHERE avg_qual < 20;")"

# --- Section 7 ------------------------------------------------------------------------
h "7. SQLite: types"
rm -f ch19/toy.sqlite
box ch19/toy.sqlite "
  CREATE TABLE samples (sample_id INTEGER, name TEXT);
  INSERT INTO samples VALUES ('007', 'WT_REP1'), ('abc', 'WT_REP2');
  SELECT sample_id, typeof(sample_id) AS type, name FROM samples;"
box ch19/toy.sqlite "
  CREATE TABLE samples_strict (
    sample_id TEXT PRIMARY KEY, name TEXT NOT NULL) STRICT;
  INSERT INTO samples_strict VALUES ('007', 'WT_REP1');
  SELECT sample_id, typeof(sample_id) AS type, name FROM samples_strict;"
fails "UNIQUE constraint failed: samples_strict.sample_id" sqlite3 ch19/toy.sqlite "
  INSERT INTO samples_strict VALUES ('007', 'WT_REP2');"
fails "cannot store TEXT value in INTEGER column n.x" sqlite3 ch19/toy.sqlite "
  CREATE TABLE n (x INTEGER) STRICT;
  INSERT INTO n VALUES ('abc');"
expect "STRICT INTEGER turns 007 into" "7|integer" "$(sval ch19/toy.sqlite "INSERT INTO n VALUES ('007'); SELECT x, typeof(x) FROM n;")"
expect "so does DuckDB's INTEGER" 7 "$(val -c "CREATE TABLE n (x INTEGER); INSERT INTO n VALUES ('007'); SELECT x FROM n;")"
fails "Could not convert string 'abc' to INT32" duckdb -c "CREATE TABLE n (x INTEGER); INSERT INTO n VALUES ('abc');"
h "7. .import: every value is text"
rm -f ch19/results.sqlite
sqlite3 ch19/results.sqlite \
  ".mode tabs" ".import data/counts/deseq2_results.tsv results"
q() { sval ch19/results.sqlite "$@"; }
box ch19/results.sqlite ".schema results"
box ch19/results.sqlite "
  SELECT typeof(padj) AS type, count(*) AS n
  FROM results GROUP BY type;"
expect "compared as text" 0 "$(q "SELECT count(*) FROM results WHERE padj < 0.05;")"
expect "CAST: NA becomes 0.0" 22 "$(q "SELECT count(*) FROM results WHERE CAST(padj AS REAL) < 0.05;")"
expect "CAST(NULLIF())" 4 "$(q "SELECT count(*) FROM results WHERE CAST(NULLIF(padj, 'NA') AS REAL) < 0.05;")"
h "7. the folded box: a typed table"
sqlite3 ch19/results.sqlite "
  DROP TABLE IF EXISTS results_typed;
  CREATE TABLE results_typed (
    gene_id TEXT PRIMARY KEY, baseMean REAL, log2FoldChange REAL,
    lfcSE REAL, stat REAL, pvalue REAL, padj REAL);" \
  ".mode tabs" \
  ".import --skip 1 data/counts/deseq2_results.tsv results_typed"
expect "REAL column before the repair: <, >=" "4|120" "$(q "SELECT (SELECT count(*) FROM results_typed WHERE padj < 0.05), (SELECT count(*) FROM results_typed WHERE padj >= 0.05);")"
box ch19/results.sqlite "
  UPDATE results_typed SET padj = NULLIF(padj, 'NA');
  SELECT count(*) FILTER (WHERE padj < 0.05) AS below,
         count(*) FILTER (WHERE padj >= 0.05) AS not_below,
         count(*) FILTER (WHERE padj IS NULL) AS missing
  FROM results_typed;"
expect "after it: <, >=, NULL" "4|102|18" "$(q "SELECT count(*) FILTER (WHERE padj < 0.05), count(*) FILTER (WHERE padj >= 0.05), count(*) FILTER (WHERE padj IS NULL) FROM results_typed;")"
h "7. an index"
sqlite3 ch19/results.sqlite \
  "EXPLAIN QUERY PLAN SELECT * FROM results WHERE gene_id = 'YAL038W';"
sqlite3 ch19/results.sqlite \
  "CREATE INDEX idx_results_gene ON results(gene_id);" \
  "EXPLAIN QUERY PLAN SELECT * FROM results WHERE gene_id = 'YAL038W';"
h "7. first bytes"
head -c 16 ch19/results.sqlite | od -c
# -j 8: skip 8 bytes; -N 4: show 4
od -c -j 8 -N 4 ch19/yeast.duckdb
{ /usr/bin/file --version | sed -n 1p; /usr/bin/file ch19/results.sqlite $DB; } >&2

# --- Section 8 ------------------------------------------------------------------------
h "8. a TxDb is a SQLite file"
Rscript -e '
  txdb <- txdbmaker::makeTxDbFromGFF("data/ref/genes.gtf.gz",
            organism = "Saccharomyces cerevisiae")
  AnnotationDbi::saveDb(txdb, "ch19/yeast_txdb.sqlite")' \
  > /dev/null 2> ch19/txdb.txt || { cat ch19/txdb.txt >&2; exit 1; }
cat ch19/txdb.txt
grep -q "mapped to an exon: YAL069W" <(tr '\n' ' ' < ch19/txdb.txt | tr -s ' ')
/usr/bin/file ch19/yeast_txdb.sqlite >&2
sqlite3 -readonly ch19/yeast_txdb.sqlite ".tables"
box -readonly ch19/yeast_txdb.sqlite "SELECT count(*) AS n FROM transcript;"
sqlite3 -readonly ch19/yeast_txdb.sqlite ".schema transcript"
expect "transcripts" 123 "$(sval -readonly ch19/yeast_txdb.sqlite "SELECT count(*) FROM transcript;")"
expect "the gene of our table it left out" YAL069W "$(LC_ALL=C comm -23 \
  <(val $DB -c "SELECT gene_id FROM genes;" | LC_ALL=C sort) \
  <(sval -readonly ch19/yeast_txdb.sqlite "SELECT tx_name FROM transcript;" | LC_ALL=C sort))"

# --- Section 9 ------------------------------------------------------------------------
h "9. what DuckDB uses (differs between computers)"
duckdb -c "
  SELECT current_setting('threads') AS threads,
         current_setting('memory_limit') AS memory_limit;" >&2
h "9. the job script, run by hand"
block ch19/job_settings.sql
block ch19/db_job.sbatch
mkdir -p ch19/tmp
# In the stand-in project "pixi run" has no environment of its own
job() {
  if [[ -f pixi.toml ]]; then env "$@" bash ch19/db_job.sbatch
  else sed 's/pixi run //' ch19/db_job.sbatch | env "$@" bash; fi
}
job SLURM_CPUS_PER_TASK=2 TMPDIR="$PWD/ch19/tmp" 2> ch19/job.txt; cat ch19/job.txt >&2
expect "folder removed" "" "$(ls ch19/tmp)"
fails "set --cpus-per-task and start with sbatch" job -u SLURM_CPUS_PER_TASK TMPDIR="$PWD/ch19/tmp" > /dev/null
fails "TMPDIR is not set" job -u TMPDIR SLURM_CPUS_PER_TASK=2 > /dev/null
expect "settings" "2,2.7 GiB,$PWD/ch19" "$(SLURM_CPUS_PER_TASK=2 DUCKDB_WORK="$PWD/ch19" val -init ch19/job_settings.sql -c "SELECT current_setting('threads'), current_setting('memory_limit'), current_setting('temp_directory');" 2> /dev/null | tail -n 1)" > /dev/null
rm -rf ch19/tmp ch19/job.txt

# --- The check and the exercises ------------------------------------------------------
h "the chapter's check"
duckdb $DB -c "
  SELECT r.gene_id, g.gene_name, g.gene_start, g.gene_end, r.padj
  FROM results AS r JOIN genes AS g ON r.gene_id = g.gene_id
  WHERE r.padj < 0.05 ORDER BY r.padj;"
h "exercise 1: two samples"
duckdb $DB -c "
  SELECT g.gene_name, c.sample, s.layout, c.count
  FROM results AS r
  JOIN genes   AS g ON r.gene_id = g.gene_id
  JOIN counts  AS c ON r.gene_id = c.gene_id
  JOIN samples AS s ON c.sample = s.sample
  WHERE r.padj < 0.05 AND c.sample IN ('WT_REP1', 'WT_REP2')
  ORDER BY r.padj, c.sample;"
h "exercise 2: the totals from SQLite"
duckdb $DB -c "
  COPY counts TO 'ch19/counts_long.tsv' (DELIMITER '\t');"
rm -f ch19/counts.sqlite
sqlite3 ch19/counts.sqlite "
  CREATE TABLE counts (
    gene_id TEXT, sample TEXT, count INTEGER,
    PRIMARY KEY (gene_id, sample)) STRICT;" \
  ".mode tabs" ".import --skip 1 ch19/counts_long.tsv counts"
box ch19/counts.sqlite "
  SELECT sample, sum(count) AS total FROM counts
  GROUP BY sample ORDER BY sample;"
diff <(sqlite3 -csv ch19/counts.sqlite "SELECT sample, sum(count) FROM counts GROUP BY sample ORDER BY sample;" | tr -d '\r') \
     <(val $DB -c "SELECT sample, sum(count) FROM counts GROUP BY sample ORDER BY sample;")
h "exercise 3: runs"
duckdb $DB -c "
  SELECT u.run FROM 'ch19/runs.tsv' AS u
  LEFT JOIN samples AS s ON u.sample = s.sample
  WHERE s.sample IS NULL;"
duckdb $DB -c "
  SELECT s.sample FROM samples AS s
  LEFT JOIN 'ch19/runs.tsv' AS u ON s.sample = u.sample
  WHERE u.sample IS NULL;"
h "exercise 5: many files as one table"
mkdir -p ch19/stats
for run in SRR6357070 SRR6357071 SRR6357072 SRR6357076; do
  printf 'run\tmate\tread_id\tlength\tgc\tavg_qual\n' > ch19/one_run.tsv
  for m in 1 2; do
    seqkit fx2tab -n -i -l -g -q data/raw/${run}_$m.fastq.gz |
      awk -v run="$run" -v m="$m" 'BEGIN { OFS = "\t" } { print run, m, $0 }' \
        >> ch19/one_run.tsv
  done
  expect "$run: lines" 100001 "$(wc -l < ch19/one_run.tsv | tr -d ' ')"
  duckdb -c "
    COPY (
      SELECT * FROM read_csv('ch19/one_run.tsv', nullstr = 'NaN')
    ) TO 'ch19/stats/$run.parquet';"
done
duckdb -c "
  SELECT run, count(*) AS reads, round(avg(avg_qual), 2) AS mean_qual,
         count(*) FILTER (WHERE avg_qual < 20) AS low
  FROM 'ch19/stats/*.parquet'
  GROUP BY run ORDER BY run;"

# --- The R | Python tabs --------------------------------------------------------------
h "tabs: R"
R --vanilla --quiet -f "$BOOK/scripts/ch19_values.R"
h "tabs: Python"
python "$BOOK/scripts/ch19_values.py"
h "done"
