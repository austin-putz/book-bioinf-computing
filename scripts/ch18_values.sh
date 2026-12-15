#!/usr/bin/env bash
# ch18_values.sh -------------------------------------------------------------
# Rebuilds every value Chapter 18 (efficient data formats) shows: the
# first bytes of text, gzip, and BAM files; one number as text and as
# binary; the per-read table ch18/read_stats.tsv; the same table as .rds,
# pickle, Parquet (from R, from Python, from guessed types, with zstd),
# and Feather, with each file's size and first bytes; the folder of
# Parquet files; Chapter 12's counts as ch18/counts.h5ad; the check and
# the exercises' answers. Then runs scripts/ch18_values.R and
# scripts/ch18_values.py (the R | Python tabs, and the read times).
# Every number the text depends on is checked with expect(): the script
# stops at the first one that differs. Read times are only printed.
#
#   bash scripts/ch18_values.sh [workdir]      (from the book repo)
#
# In [workdir] (default: a new temporary folder) it builds a stand-in
# home as Chapter 16 leaves it: ~/bioinf-computing with the pinned test
# reads, Chapter 12's tables, and results/align/ made by Chapter 16's
# src/08_align.sh. Commands run with the repository's environment
# (setup/pixi.toml).
#
# Run 2026-12-14 on osx-64: seqkit 2.14.0, R 4.4.3 (arrow 25.0.1, readr
# 2.2.0, rhdf5 2.50.0, nanoparquet 0.5.2), Python 3.12.16 (pandas 3.1.2,
# pyarrow 25.0.1, anndata 0.13.5), HDF5 2.2.0.
# Inputs and checksums: data/README.md. Code: MIT (LICENSE-CODE).
set -euo pipefail
BOOK=$(cd "$(dirname "$0")/.." && pwd)
W=${1:-$(mktemp -d)}
TESTDATA="https://raw.githubusercontent.com/nf-core/test-datasets/9dd6d014f560e182047992834a8d267214fbccd1"
# R records the session's text encoding in .rds and Parquet files, so the
# sizes below need a UTF-8 locale
export LC_ALL=en_US.UTF-8
set +u   # the activation scripts read unset variables
eval "$(pixi shell-hook --manifest-path "$BOOK/setup/pixi.toml")"
set -u
px() { "$@"; }
h() { printf '\n=== %s\n' "$*"; }
expect() {   # what expected actual
  if [[ $2 == "$3" ]]; then echo "ok  $1: $3"
  else echo "MISMATCH $1: expected '$2', got '$3'" >&2; exit 1; fi
}
fetch() {   # url dest md5
  [[ -f $2 && $(md5sum < "$2" | cut -c1-32) == "$3" ]] && return
  curl -fsSL --retry 2 -o "$2" "$1"
  [[ $(md5sum < "$2" | cut -c1-32) == "$3" ]] || { echo "checksum: $2" >&2; exit 1; }
}
bytes() { wc -c < "$1" | tr -d ' '; }
hex() { head -c "$2" "$1" | od -An -t x1 | tr -s ' ' | sed 's/^ //; s/ $//'; }   # file n

# --- The stand-in home, as Chapter 16 leaves it ------------------------------------
P="$W/bioinf-computing"; S="$W/bioinf-computing-shared/references/yeast_R64-1-1_test"
mkdir -p "$P/data/raw" "$P/data/meta" "$P/data/counts" "$P/results" "$P/src" "$S"
while read -r run m1 m2; do
  fetch "$TESTDATA/testdata/GSE110004/${run}_1.fastq.gz" "$P/data/raw/${run}_1.fastq.gz" "$m1"
  fetch "$TESTDATA/testdata/GSE110004/${run}_2.fastq.gz" "$P/data/raw/${run}_2.fastq.gz" "$m2"
done <<'RUNS'
SRR6357070 d19f3c7a8b4016fa641458257b99a1a1 d126cc66ed169f69af2c07da0dd73e02
SRR6357071 fd11dc240712f88f1f800656fc59b6ab 3325feca06747fa80e34daed0dc57de4
SRR6357072 63534a634de5efa0273fa812932b0ed1 4c7fb08dc831bc372bb6e827182f6ff7
SRR6357076 e026fe5743035e52b7b40606b4c05fba 00377e768cfd005fb8556d17fd2ee239
RUNS
fetch "$TESTDATA/reference/genome.fa.gz" "$S/genome.fa.gz" 4222a07bf01b12782245e0ff774459fe
fetch "$TESTDATA/reference/genes.gtf.gz" "$S/genes.gtf.gz" 504334f6741ee771c665ae845429087f
SNAP="$BOOK/setup/snapshots"
cp "$SNAP/ch03/data/meta/reads.tsv" "$P/data/meta/"                    # one run
cp "$SNAP/ch10/data/meta/reads.tsv" "$P/data/meta/reads_four.tsv"      # four runs (exercise 3)
cp "$SNAP"/ch12/data/counts/*.tsv "$P/data/counts/"
cp "$SNAP/ch12/data/meta/count_samples.tsv" "$P/data/meta/"
cp "$SNAP/ch16/src/08_align.sh" "$P/src/"
cp "$BOOK/setup/pixi.toml" "$P/"
if [[ ! -f $S/genome.fa.fai ]]; then   # Chapter 15's indexed genome
  gzip -dc "$S/genome.fa.gz" > "$S/genome.fa"
  px seqkit faidx "$S/genome.fa"
fi
if [[ ! -e $S/star_index ]]; then      # Chapter 16's STAR index
  stage=$(mktemp -d "$W/.stage.XXXXXX"); mkdir "$stage/star_index"
  gzip -dc "$S/genes.gtf.gz" > "$stage/genes.gtf"
  px STAR --runMode genomeGenerate --runThreadN 2 --genomeDir "$stage/star_index" \
    --genomeFastaFiles "$S/genome.fa" --sjdbGTFfile "$stage/genes.gtf" \
    --genomeSAindexNbases 7 --outFileNamePrefix "$stage/" > /dev/null
  { echo "star $(px STAR --version)"
    echo "settings --genomeSAindexNbases 7, annotation genes.gtf.gz"
    (cd "$S" && md5sum genome.fa genes.gtf.gz)
  } > "$stage/star_index/BUILD.txt"
  mv "$stage/star_index" "$S/" && rm -rf "$stage"
fi
[[ -e $P/data/ref ]] || ln -s "$S" "$P/data/ref"
cd "$P"
B=results/align/SRR6357070.sorted.bam
[[ -f $B ]] || px bash src/08_align.sh > /dev/null
rm -rf ch18

# --- Section 1 ------------------------------------------------------------------------
h "1. file, and the first bytes"
mkdir -p ch18
/usr/bin/file --version | sed -n 1p   # the reader's own file, not the environment's
/usr/bin/file data/meta/reads.tsv data/raw/SRR6357070_1.fastq.gz $B $B.bai
head -c 4 data/meta/reads.tsv | od -c
head -c 2 data/raw/SRR6357070_1.fastq.gz | od -t x1
{ gzip -dc $B 2>/dev/null || true; } | head -c 4 | od -c
expect "gzip magic" "1f 8b" "$(hex data/raw/SRR6357070_1.fastq.gz 2)"
expect "BAM is gzip outside" "1f 8b" "$(hex $B 2)"
expect ".bai magic" "42 41 49 01" "$(hex $B.bai 4)"

# --- Section 2 ------------------------------------------------------------------------
h "2. one number as text and as binary"
printf '230218\n' > ch18/n.txt
expect "text bytes" 7 "$(bytes ch18/n.txt)"
printf '\x4a\x83\x03\x00' > ch18/n.bin
expect "binary bytes" 4 "$(bytes ch18/n.bin)"
od -t d4 ch18/n.bin
h "2. deseq2_results.tsv's digits"
expect "first baseMean" 0.137526730807469 "$(awk -F'\t' '$1 == "YAL069W" { print $2 }' data/counts/deseq2_results.tsv)"

# --- Section 3 ------------------------------------------------------------------------
h "3. the per-read table"
printf 'run\tmate\tread_id\tlength\tgc\tavg_qual\n' > ch18/read_stats.tsv
for m in 1 2; do
  px seqkit fx2tab -n -i -l -g -q data/raw/SRR6357070_$m.fastq.gz |
    awk -v m="$m" 'BEGIN { OFS = "\t" } { print "SRR6357070", m, $0 }' \
      >> ch18/read_stats.tsv
done
sed -n 1,3p ch18/read_stats.tsv
wc -l -c ch18/read_stats.tsv
expect "MD5" 1e032539741a28ae8315f14aca7694e6 "$(md5sum < ch18/read_stats.tsv | cut -c1-32)"
gzip -c ch18/read_stats.tsv > ch18/read_stats.tsv.gz
# GNU gzip (the environment's); Apple's /usr/bin/gzip gives 888567
expect "gzip bytes" 888092 "$(bytes ch18/read_stats.tsv.gz)"
expect "NaN in gc" 87 "$(awk -F'\t' '$5 == "NaN"' ch18/read_stats.tsv | wc -l | tr -d ' ')"
expect "read IDs" 50000 "$(awk -F'\t' 'NR > 1 { print $3 }' ch18/read_stats.tsv | sort -u | wc -l | tr -d ' ')"
expect "gc values, and avg_qual values" "238 1967" "$(awk -F'\t' 'NR > 1 && $5 != "NaN" && !g[$5]++ { a++ } NR > 1 && !q[$6]++ { b++ } END { print a, b }' ch18/read_stats.tsv)"
h "3. bytes per column in the text (each value and its tab or newline)"
awk -F'\t' 'NR == 1 { for (i = 1; i <= NF; i++) name[i] = $i; next }
  { for (i = 1; i <= NF; i++) b[i] += length($i) + 1 }
  END { for (i = 1; i <= 6; i++) print name[i], b[i] }' ch18/read_stats.tsv

# --- Section 4 ------------------------------------------------------------------------
h "4. .rds and pickle"
px Rscript -e '
  reads <- readr::read_tsv("ch18/read_stats.tsv", col_types = "cicidd",
                           na = c("", "NA", "NaN"))
  saveRDS(reads, "ch18/read_stats.rds")'
px python -c '
import pandas as pd
reads = pd.read_csv("ch18/read_stats.tsv", sep="\t",
                    dtype={"mate": "int32", "length": "int32"})
reads.to_pickle("ch18/read_stats.pkl")'
/usr/bin/file ch18/read_stats.rds ch18/read_stats.pkl
gzip -dc ch18/read_stats.rds 2>/dev/null | head -c 2 | od -c || true
head -c 2 ch18/read_stats.pkl | od -t x1
expect "rds bytes" 811589 "$(bytes ch18/read_stats.rds)"
expect "pickle bytes" 6878059 "$(bytes ch18/read_stats.pkl)"
expect "pickle magic" "80 05" "$(hex ch18/read_stats.pkl 2)"

# --- Section 5 ------------------------------------------------------------------------
h "5. Parquet from each language"
px Rscript -e '
  reads <- readRDS("ch18/read_stats.rds")
  arrow::write_parquet(reads, "ch18/read_stats_r.parquet")'
px python -c '
import pandas as pd
reads = pd.read_pickle("ch18/read_stats.pkl")
reads.to_parquet("ch18/read_stats.parquet")'
/usr/bin/file ch18/read_stats.parquet
head -c 4 ch18/read_stats.parquet | od -c
tail -c 4 ch18/read_stats.parquet | od -c
expect "R's Parquet bytes" 1202691 "$(bytes ch18/read_stats_r.parquet)"
expect "Python's Parquet bytes" 1202216 "$(bytes ch18/read_stats.parquet)"
h "5. the trap: Parquet from guessed types"
px Rscript -e '
  guessed <- readr::read_tsv("ch18/read_stats.tsv", show_col_types = FALSE)
  arrow::write_parquet(guessed, "ch18/read_stats_guess.parquet")'
px python -c '
import pyarrow.parquet as pq
print(pq.read_schema("ch18/read_stats_guess.parquet").remove_metadata())'
h "5 and the check: the per-mate summary from the text"
check=$(awk -F'\t' '
  NR > 1 { s[$2] += $6; n[$2]++; if ($6 < 20) low[$2]++ }
  END { for (m in s) printf "%s\t%.2f\t%d\n", m, s[m] / n[m], low[m] }
' ch18/read_stats.tsv | sort)
expect "per mate" "$(printf '1\t32.05\t3049\n2\t31.94\t4252')" "$check"

# --- Section 6 ------------------------------------------------------------------------
h "6. Feather, and a folder of Parquet files"
px python -c '
import pandas as pd
reads = pd.read_pickle("ch18/read_stats.pkl")
reads.to_feather("ch18/read_stats.feather")'
head -c 6 ch18/read_stats.feather | od -c
expect "Feather bytes" 2263698 "$(bytes ch18/read_stats.feather)"
px Rscript -e '
  reads <- readRDS("ch18/read_stats.rds")
  arrow::write_dataset(reads, "ch18/by_mate", partitioning = "mate")'
find ch18/by_mate -type f | sort

# --- Section 7 ------------------------------------------------------------------------
h "7. counts.h5ad"
# The script as the chapter prints it
awk '/^```\{\.python filename="ch18\/make_h5ad.py"\}/ { on = 1; next } /^```/ { on = 0 } on' \
  "$BOOK/chapters/18-efficient-formats.qmd" > ch18/make_h5ad.py
[[ -s ch18/make_h5ad.py ]] || { echo "make_h5ad.py is not in the chapter" >&2; exit 1; }
px python ch18/make_h5ad.py
px h5ls -r ch18/counts.h5ad
/usr/bin/file ch18/counts.h5ad
head -c 8 ch18/counts.h5ad | od -c
expect "h5ad bytes" 39632 "$(bytes ch18/counts.h5ad)"
expect "input bytes" "2834 406" "$(bytes data/counts/gene_counts.tsv) $(bytes data/meta/count_samples.tsv)"
grep YAL068C data/counts/gene_counts.tsv

# --- Exercises ------------------------------------------------------------------------
h "exercise 1: zstd"
px python -c '
import pandas as pd
reads = pd.read_pickle("ch18/read_stats.pkl")
reads.to_parquet("ch18/read_stats_zstd.parquet", compression="zstd")'
expect "zstd bytes" 735003 "$(bytes ch18/read_stats_zstd.parquet)"
h "exercise 3: four runs"
printf 'run\tmate\tread_id\tlength\tgc\tavg_qual\n' > ch18/four_runs.tsv
for run in $(tail -n +2 data/meta/reads_four.tsv | cut -f 2); do
  for m in 1 2; do
    px seqkit fx2tab -n -i -l -g -q data/raw/${run}_$m.fastq.gz |
      awk -v run="$run" -v m="$m" 'BEGIN { OFS = "\t" } { print run, m, $0 }' \
        >> ch18/four_runs.tsv
  done
done
gzip -c ch18/four_runs.tsv > ch18/four_runs.tsv.gz
px python -c '
import pandas as pd
reads = pd.read_csv("ch18/four_runs.tsv", sep="\t",
                    dtype={"mate": "int32", "length": "int32"})
reads.to_parquet("ch18/four_runs.parquet")
print(reads["length"].value_counts().to_dict())'
wc -l ch18/four_runs.tsv
expect "four runs: bytes" "19518281 3547343 4581255" "$(bytes ch18/four_runs.tsv) $(bytes ch18/four_runs.tsv.gz) $(bytes ch18/four_runs.parquet)"

h "8. the pitfall: readVcf() given a BCF"
{
  printf '##fileformat=VCFv4.2\n##contig=<ID=I,length=230218>\n'
  printf '##INFO=<ID=DP,Number=1,Type=Integer,Description="Depth">\n'
  printf '#CHROM\tPOS\tID\tREF\tALT\tQUAL\tFILTER\tINFO\n'
  printf 'I\t100\t.\tA\tG\t50\tPASS\tDP=10\nI\t250\t.\tCT\tC\t60\tPASS\tDP=20\nI\t900\t.\tG\tT\t70\tPASS\tDP=30\n'
} > ch18/three.vcf
px bcftools view -Ob -o ch18/three.bcf ch18/three.vcf
px bcftools view -Oz -o ch18/three.vcf.gz ch18/three.bcf
expect "records in the BCF" 3 "$(px bcftools view -H ch18/three.bcf | wc -l | tr -d ' ')"
px Rscript -e '
  suppressPackageStartupMessages(library(VariantAnnotation))
  ok <- readVcf("ch18/three.vcf.gz"); bad <- suppressWarnings(readVcf("ch18/three.bcf"))
  print(start(ok)); print(start(bad)); print(as.character(ref(bad)))
  stopifnot(identical(start(ok), c(100L, 250L, 900L)), all(start(bad) == 0))'

h "7. HDF5 locks: another program while the file is open"
px python -c '
import h5py, subprocess, sys
def other(mode):   # can a second program open the file in this mode?
    code = "import h5py; h5py.File(%r, %r)" % ("ch18/counts.h5ad", mode)
    p = subprocess.run([sys.executable, "-c", code], capture_output=True, text=True)
    return "opens" if p.returncode == 0 else p.stderr.strip().splitlines()[-1]
seen = {}
for mine in ["r", "r+"]:
    with h5py.File("ch18/counts.h5ad", mine):
        for theirs in ["r", "r+"]:
            seen[mine, theirs] = other(theirs)
            print("open here as", mine, "| elsewhere as", theirs, "|", seen[mine, theirs])
assert seen["r", "r"] == "opens"
assert all(v != "opens" for k, v in seen.items() if k != ("r", "r"))'

# --- The R | Python tabs --------------------------------------------------------------
h "tabs: R"
px R --vanilla --quiet -f "$BOOK/scripts/ch18_values.R"
h "tabs: Python"
px python "$BOOK/scripts/ch18_values.py"
h done
