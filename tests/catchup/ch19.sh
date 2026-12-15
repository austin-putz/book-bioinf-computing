#!/usr/bin/env bash
# After Chapter 18: it adds nothing to the project, only packages to the
# book environment, so there is no snapshot to check. Instead: the
# packages load, and a smoke run of the chapter's path in a temporary
# folder (the per-read table; .rds, pickle, and Parquet from R and from
# Python, with the same types; the check's two rows; counts.h5ad made by
# the script as the chapter prints it). Then Chapter 19's first command.
# shellcheck source=tests/catchup/_lib.sh
source "$(dirname "$0")/_lib.sh"
t=ch18/ci; rm -rf "$t"; mkdir -p "$t"

step "Chapter 18's packages load"
pixi run python -c "import pyarrow, h5py, anndata"
pixi run Rscript --vanilla -e 'suppressPackageStartupMessages({library(arrow); library(rhdf5)})
  stopifnot(requireNamespace("nanoparquet", quietly = TRUE))'
pixi run h5ls --version > /dev/null

step "Section 3: the per-read table"
printf 'run\tmate\tread_id\tlength\tgc\tavg_qual\n' > "$t/read_stats.tsv"
for m in 1 2; do
  pixi run seqkit fx2tab -n -i -l -g -q "data/raw/SRR6357070_$m.fastq.gz" |
    awk -v m="$m" 'BEGIN { OFS = "\t" } { print "SRR6357070", m, $0 }' >> "$t/read_stats.tsv"
done
[[ $(wc -l < "$t/read_stats.tsv") -eq 100001 ]]
has_md5 "$t/read_stats.tsv" 1e032539741a28ae8315f14aca7694e6

step "Sections 4 and 5: .rds, pickle, and Parquet from both languages"
pixi run Rscript --vanilla -e '
  reads <- readr::read_tsv("ch18/ci/read_stats.tsv", col_types = "cicidd",
                           na = c("", "NA", "NaN"))
  saveRDS(reads, "ch18/ci/read_stats.rds")
  arrow::write_parquet(readRDS("ch18/ci/read_stats.rds"), "ch18/ci/read_stats_r.parquet")'
pixi run python -c '
import pandas as pd
import pyarrow.parquet as pq

reads = pd.read_csv("ch18/ci/read_stats.tsv", sep="\t",
                    dtype={"mate": "int32", "length": "int32"})
reads.to_pickle("ch18/ci/read_stats.pkl")
pd.read_pickle("ch18/ci/read_stats.pkl").to_parquet("ch18/ci/read_stats.parquet")
for name in ["read_stats.parquet", "read_stats_r.parquet"]:
    table = pq.read_table("ch18/ci/" + name)
    types = {f.name: str(f.type) for f in table.schema}
    assert types["mate"] == types["length"] == "int32", (name, types)
    assert types["gc"] == types["avg_qual"] == "double", (name, types)
    assert table["gc"].null_count == 87, name
    two = pd.read_parquet("ch18/ci/" + name, columns=["mate", "avg_qual"])
    q = two.groupby("mate")["avg_qual"]
    assert q.mean().round(2).tolist() == [32.05, 31.94], name
    assert q.agg(lambda x: (x < 20).sum()).tolist() == [3049, 4252], name'

step "Chapter 18's check: the same two rows from the text"
diff <(awk -F'\t' '
  NR > 1 { s[$2] += $6; n[$2]++; if ($6 < 20) low[$2]++ }
  END { for (m in s) printf "%s\t%.2f\t%d\n", m, s[m] / n[m], low[m] }
' "$t/read_stats.tsv" | sort) <(printf '1\t32.05\t3049\n2\t31.94\t4252\n')

step "Section 7: make_h5ad.py, as the chapter prints it"
awk '/^```\{\.python filename="ch18\/make_h5ad.py"\}/ { on = 1; next } /^```/ { on = 0 } on' \
  "$BOOK_REPO/chapters/18-efficient-formats.qmd" | sed 's#ch18/counts.h5ad#ch18/ci/counts.h5ad#' > "$t/make_h5ad.py"
[[ -s $t/make_h5ad.py ]]
pixi run python "$t/make_h5ad.py" > /dev/null
h5=$(pixi run h5ls -r "$t/counts.h5ad")
grep -qE '^/X +Dataset \{5, 124\}' <<<"$h5"
rm -rf "$t"
rmdir ch18 2>/dev/null || true

step "Chapter 19's first command: SQL on a TSV file"
out=$(pixi run duckdb -csv -c "SELECT count(*) AS n, min(gene_id) AS first FROM 'data/counts/deseq2_results.tsv';")
grep -qE '^124,' <<<"$out"
