#!/usr/bin/env bash
# ch15_archives.sh -----------------------------------------------------------
# Rebuilds the values of Chapter 15, section 10 (reads from SRA and ENA):
# ENA's filereport for the book's run and for SRR3198504, the download of
# SRR3198504's two FASTQ files checked against ENA's MD5s, their seqkit
# summary and first headers, exercise 7 (every run of PRJNA421472), and
# the SRA Toolkit listings: prefetch, the .sra file, fasterq-dump, and the
# same run as SRA Lite.
#
#   bash scripts/ch15_archives.sh [workdir]      (from the book repo)
#
# Needs the internet. The book's own SRA Toolkit (pixi run -e sra) comes
# only in Chapter 20, so this builds its own small pixi environment in [workdir]
# (sra-tools 3.4.1, seqkit 2.14.0) and runs the toolkit with HOME set to a
# folder in [workdir]: its vdb-config settings never touch your own home.
# Output differs from the chapter only in timestamps, and in curl's
# "Failed to connect" lines when ENA's server drops a connection.
#
# Run 2026-12-10 on osx-64, pixi 0.84.2.
# Inputs and checksums: data/README.md. Code: MIT (LICENSE-CODE).
# shellcheck disable=SC2218  # false alarm: px is defined above every use
set -euo pipefail
W=${1:-$(mktemp -d)}
ENA="https://www.ebi.ac.uk/ena/portal/api/filereport"
px() { HOME="$W/home" pixi run --manifest-path "$W/env/pixi.toml" "$@"; }
h() { printf '\n=== %s\n' "$*"; }

mkdir -p "$W/env" "$W/home" "$W/proj/ch15/ena"
cat > "$W/env/pixi.toml" <<'EOF'
[workspace]
name = "ch15-archives"
channels = ["conda-forge", "bioconda"]
platforms = ["linux-64", "osx-64"]

[dependencies]
sra-tools = "==3.4.1"
seqkit = "==2.14.0"
EOF
px prefetch --version
cd "$W/proj"

h "10. the book's run at ENA"
curl -fsS --retry 3 "$ENA?accession=SRR6357070&result=read_run&fields=sample_alias,experiment_accession,library_layout,read_count,fastq_bytes"
h "10. accessions of tbl-archive-accessions"
curl -fsS --retry 3 "$ENA?accession=SRR6357070&result=read_run&fields=study_accession,secondary_study_accession,sample_accession,secondary_sample_accession,experiment_accession,sample_alias"

h "10. SRR3198504 from ENA"
curl -fsS --retry 3 "$ENA?accession=SRR3198504&result=read_run&fields=fastq_ftp,fastq_md5" > ch15/ena/SRR3198504.tsv
cat ch15/ena/SRR3198504.tsv
cd ch15/ena
tail -n +2 SRR3198504.tsv | cut -f2 | tr ';' '\n' |
  while read -r url; do
    curl -fsSL --retry 3 --retry-connrefused -O "https://$url" && echo "downloaded ${url##*/}"
  done
tail -n +2 SRR3198504.tsv |
  awk -F'\t' '{ n = split($2, f, ";"); split($3, m, ";")
                for (i = 1; i <= n; i++) { sub(".*/", "", f[i]); print m[i] "  " f[i] } }' > SRR3198504.md5
md5sum -c SRR3198504.md5
wc -c SRR3198504_1.fastq.gz SRR3198504_2.fastq.gz
sha256sum SRR3198504_1.fastq.gz SRR3198504_2.fastq.gz
cd ../..
px seqkit stats -T ch15/ena/SRR3198504_1.fastq.gz ch15/ena/SRR3198504_2.fastq.gz
gzip -dc ch15/ena/SRR3198504_1.fastq.gz > ch15/ena/r1.fastq
gzip -dc ch15/ena/SRR3198504_2.fastq.gz > ch15/ena/r2.fastq
head -n 4 ch15/ena/r1.fastq
head -n 1 ch15/ena/r2.fastq

h "10. SRA Toolkit: prefetch, the .sra file, fasterq-dump"
px vdb-config -Q no
px prefetch -O ch15/sra SRR3198504
wc -c ch15/sra/SRR3198504/SRR3198504.sra
head -c 8 ch15/sra/SRR3198504/SRR3198504.sra; echo
if gzip -dc ch15/sra/SRR3198504/SRR3198504.sra > /dev/null; then echo "status 0"; else echo "status $?"; fi
px fasterq-dump -O ch15/sra ch15/sra/SRR3198504
ls ch15/sra
wc -c ch15/sra/SRR3198504_1.fastq ch15/sra/SRR3198504_2.fastq
head -n 4 ch15/sra/SRR3198504_1.fastq
echo "-- same bases and qualities as ENA's file (two equal digests):"
for f in ch15/ena/SRR3198504_1.fastq.gz ch15/sra/SRR3198504_1.fastq; do
  px seqkit fx2tab "$f" | cut -f2,3 | md5sum
done

h "10. SRA Lite"
px vdb-config -Q yes
px prefetch -O ch15/lite SRR3198504
px fasterq-dump -O ch15/lite ch15/lite/SRR3198504
wc -c ch15/lite/SRR3198504/SRR3198504.sralite
head -n 4 ch15/lite/SRR3198504_1.fastq
px seqkit seq -q ch15/lite/SRR3198504_1.fastq | tr -d '\n' | fold -w1 | sort | uniq -c
px vdb-config -Q no
h "10. size of the book's run as .sra"
px vdb-dump --info SRR6357070 | grep -E '^(acc|size|SEQ) '

h "exercise 7: every run of PRJNA421472"
curl -fsS --retry 3 "$ENA?accession=PRJNA421472&result=read_run&fields=sample_alias,library_layout,read_count" > ch15/ena/PRJNA421472.tsv
tail -n +2 ch15/ena/PRJNA421472.tsv | wc -l
tail -n +2 ch15/ena/PRJNA421472.tsv | cut -f3 | sort | uniq -c
sort ch15/ena/PRJNA421472.tsv
curl -fsS --retry 3 "$ENA?accession=PRJNA421472&result=read_run&fields=fastq_bytes" |
  tail -n +2 | cut -f2 | tr ';' '\n' | awk '{ s += $1 } END { printf "%.1f GB in all\n", s / 1e9 }'
echo "-- GEO accession (an error message, not a table):"
curl -sS "$ENA?accession=GSE107813&result=read_run&fields=sample_alias"; echo
echo "-- the whole paper's BioProject (GSE110004, the SuperSeries), number of runs:"
curl -fsS --retry 3 "$ENA?accession=PRJNA432544&result=read_run&fields=study_accession" | tail -n +2 | wc -l
