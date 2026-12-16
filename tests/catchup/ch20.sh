#!/usr/bin/env bash
# After Chapter 19: it adds nothing to the project, only packages to the
# book environment, so there is no snapshot to check. Instead: the
# packages load, all three DuckDB packages are one release, and a smoke
# run of the chapter's path in ch19/ci (build_db.sql as the chapter
# prints it; the check's four genes; the same file opened from R; two
# Parquet files and their row groups; the TxDb as an SQLite file). Then
# Chapter 20's first command.
# shellcheck source=tests/catchup/_lib.sh
source "$(dirname "$0")/_lib.sh"
t=ch19/ci; rm -rf "$t"; mkdir -p "$t"
val() { pixi run duckdb -csv -noheader "$@"; }   # one bare answer
same() {   # what expected actual
  [[ $2 == "$3" ]] || { echo "FAIL: $1: expected '$2', got '$3'" >&2; exit 1; }
}

step "Chapter 19's packages load, DuckDB 1.5.5 in all three"
pixi run duckdb --version | grep -q '^v1\.5\.5'
pixi run sqlite3 --version > /dev/null
pixi run python -c 'import duckdb; assert duckdb.__version__ == "1.5.5", duckdb.__version__'
pixi run Rscript --vanilla -e 'suppressPackageStartupMessages({library(DBI); library(duckdb); library(dbplyr); library(RSQLite)})
  stopifnot(packageVersion("duckdb") >= "1.5.5", packageVersion("duckdb") < "1.5.6")'

step "Section 3: build_db.sql, as the chapter prints it"
awk '/^```\{\.sql filename="ch19\/build_db.sql"\}/ { on = 1; next } /^```/ { on = 0 } on' \
  "$BOOK_REPO/chapters/19-databases.qmd" > "$t/build_db.sql"
[[ -s $t/build_db.sql ]]
pixi run duckdb -bail "$t/yeast.duckdb" < "$t/build_db.sql"
same "rows" "5,124,620,124" "$(val "$t/yeast.duckdb" -c "SELECT (SELECT count(*) FROM samples), (SELECT count(*) FROM results), (SELECT count(*) FROM counts), (SELECT count(*) FROM genes);")"
same "primary keys" 4 "$(val "$t/yeast.duckdb" -c "SELECT count(*) FROM duckdb_constraints() WHERE constraint_type = 'PRIMARY KEY';")"
same "WT_REP1's total" 84365 "$(val "$t/yeast.duckdb" -c "SELECT sum(count) FROM counts WHERE sample = 'WT_REP1';")"

step "Chapter 19's check: four genes and their positions"
same "the four genes" "YAR010C,YAR010C,164544,165866
YAR009C,YAR009C,160597,164187
YAL038W,CDC19,71786,73288
YAL003W,EFB1,142174,143160" "$(val "$t/yeast.duckdb" -c "
  SELECT r.gene_id, g.gene_name, g.gene_start, g.gene_end
  FROM results AS r JOIN genes AS g ON r.gene_id = g.gene_id
  WHERE r.padj < 0.05 ORDER BY r.padj;")"

step "Section 5: R and Python open the command line's file"
pixi run Rscript --vanilla -e '
  con <- DBI::dbConnect(duckdb::duckdb(), "ch19/ci/yeast.duckdb", read_only = TRUE)
  stopifnot(DBI::dbGetQuery(con, "SELECT count(*) AS n FROM counts")[["n"]] == 620)
  DBI::dbDisconnect(con)' 2> /dev/null
pixi run python -c '
import duckdb
with duckdb.connect("ch19/ci/yeast.duckdb", read_only=True) as con:
    assert con.sql("SELECT count(*) FROM counts").fetchone() == (620,)'

step "Section 6: row groups, unsorted and sorted"
printf 'run\tmate\tread_id\tlength\tgc\tavg_qual\n' > "$t/read_stats.tsv"
for m in 1 2; do
  pixi run seqkit fx2tab -n -i -l -g -q "data/raw/SRR6357070_$m.fastq.gz" |
    awk -v m="$m" 'BEGIN { OFS = "\t" } { print "SRR6357070", m, $0 }' >> "$t/read_stats.tsv"
done
from="read_csv('$t/read_stats.tsv', nullstr = 'NaN')"
pixi run duckdb -c "COPY (SELECT * FROM $from) TO '$t/plain.parquet' (ROW_GROUP_SIZE 10000);"
pixi run duckdb -c "COPY (SELECT * FROM $from ORDER BY avg_qual) TO '$t/sorted.parquet' (ROW_GROUP_SIZE 10000);"
for f in plain:10 sorted:1; do
  same "reads below 20, ${f%:*}" 7301 "$(val -c "SELECT count(*) FROM '$t/${f%:*}.parquet' WHERE avg_qual < 20;")"
  same "groups that can hold one, ${f%:*}" "${f#*:}" "$(val -c "SELECT count(*) FROM parquet_metadata('$t/${f%:*}.parquet') WHERE path_in_schema = 'avg_qual' AND CAST(stats_min_value AS DOUBLE) < 20;")"
done

step "Section 8: the TxDb is an SQLite file"
pixi run Rscript --vanilla -e '
  txdb <- txdbmaker::makeTxDbFromGFF("data/ref/genes.gtf.gz", organism = "Saccharomyces cerevisiae")
  AnnotationDbi::saveDb(txdb, "ch19/ci/txdb.sqlite")' > /dev/null 2>&1
same "transcripts" 123 "$(pixi run sqlite3 -list "$t/txdb.sqlite" "SELECT count(*) FROM transcript;")"
rm -rf "$t"
rmdir ch19 2>/dev/null || true

step "Chapter 20's first command: the reference's one sequence"
out=$(pixi run seqkit fx2tab -n -i -l data/ref/genome.fa)
grep -qE '^I[[:space:]]+230218$' <<<"$out"
