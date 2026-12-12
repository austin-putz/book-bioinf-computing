#!/usr/bin/env bash
# After Chapter 14: its two supplied scripts (src/06_run_table.R and .py),
# run as the chapter's Outcome check in a fresh process; their outputs are
# the same bytes (the four-run MD5 the chapter prints; a fresh catch-up
# home is always in the four-run state, and scripts/ch14_values.py checks
# the one-run MD5). Then the breakage sets of the chapter's "Break it on
# purpose", plus eight more (bad values, malformed files): each must exit
# nonzero with its message and leave the previous output alone. Then an
# output that cannot be replaced: a nonzero exit and no temporary file
# left. Then Biostrings loads (Chapter 15's post-link setting, made by
# the setup script) and Chapter 15's first command.
# shellcheck source=tests/catchup/_lib.sh
source "$(dirname "$0")/_lib.sh"
summary='run table: 4 runs, 3 sample labels; every run has metadata and read counts; read 1 = read 2 for every run'
step "Chapter 14's check: both scripts in a fresh process, from the project folder"
out=$(pixi run Rscript --vanilla src/06_run_table.R 2>&1)
grep -qxF "$summary" <<<"$out"
has_md5 results/run_table.tsv b42d6732b17f54090837cd77f8fb65cb
rm -f results/run_table.tsv
out=$(pixi run python src/06_run_table.py 2>&1)
grep -qxF "$summary" <<<"$out"
has_md5 results/run_table.tsv b42d6732b17f54090837cd77f8fb65cb
rm -f results/run_table.tsv

step "Chapter 14's breakage sets (one run each), in a scratch folder"
mkdir -p ch14
scratch=$(mktemp -d ch14/test.XXXXXX)   # inside the project: the FASTQ paths are relative
trap 'rm -rf "$scratch"' EXIT
(
  mkdir -p "$scratch/breaks/good" && cd "$scratch/breaks"
  printf '%s\t%s\t%s\t%s\n' sample run fastq_1 fastq_2 \
    WT_REP1 SRR6357070 data/raw/SRR6357070_1.fastq.gz data/raw/SRR6357070_2.fastq.gz > good/reads.tsv
  printf '%s\t%s\t%s\t%s\t%s\n' sample run geo_sample condition replicate \
    WT_REP1 SRR6357070 GSM2879618 wild_type 1 > good/samples.tsv
  printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' file format type num_seqs sum_len min_len avg_len max_len \
    data/raw/SRR6357070_1.fastq.gz FASTQ DNA 50000 5050000 101 101.0 101 \
    data/raw/SRR6357070_2.fastq.gz FASTQ DNA 50000 5050000 101 101.0 101 > good/read_counts.tsv
  for set in a_typo b_space c_dup d_mate e_count f_path g_ragged h_header i_empty j_quote k_big; do
    mkdir -p "$set" && cp good/*.tsv "$set"/
  done
  sed -i 's/SRR6357070/SRR6357007/' a_typo/samples.tsv
  sed -i 's/^WT_REP1\tSRR6357070\t/WT_REP1\tSRR6357070 \t/' b_space/reads.tsv
  last=$(tail -n 1 c_dup/samples.tsv) && printf '%s\n' "$last" >> c_dup/samples.tsv
  sed -i '/_2\.fastq\.gz/d' d_mate/read_counts.tsv
  sed -i 's/\t50000\t5050000\t/\t-1\t5050000\t/' e_count/read_counts.tsv
  sed -i 's#\tdata/raw/SRR6357070_2\.fastq\.gz$#\tdata/raw/SRR6357071_2.fastq.gz#' f_path/reads.tsv
  sed -i '2s/\t101$//' g_ragged/read_counts.tsv
  sed -i '1s/$/\treplicate/; 2s/$/\t2/' h_header/samples.tsv
  sed -i '2,$d' i_empty/samples.tsv
  sed -i '2s/^WT_REP1/"WT_REP1"/' j_quote/reads.tsv
  sed -i '2s/\t1$/\t2147483648/' k_big/samples.tsv
)
good_md5=e7aa4f27d5e38c0b3b17a4e503699340
for ext in R py; do
  if [[ $ext == R ]]; then run=(pixi run Rscript --vanilla); else run=(pixi run python); fi
  copy() {   # set: the script with its settings block pointed at that set
    sed -e "s#\"data/meta/#\"$scratch/breaks/$1/#" \
        -e "s#\"results/read_counts.tsv\"#\"$scratch/breaks/$1/read_counts.tsv\"#" \
        -e "s#\"results/run_table.tsv\"#\"$scratch/run_table_test.tsv\"#" \
        "src/06_run_table.$ext" > "$scratch/run_table_break.$ext"
    grep -q "$scratch/breaks/$1/reads.tsv" "$scratch/run_table_break.$ext"
  }
  copy good
  "${run[@]}" "$scratch/run_table_break.$ext" > /dev/null
  has_md5 "$scratch/run_table_test.tsv" "$good_md5"
  while IFS='|' read -r set message; do
    copy "$set"
    if err=$("${run[@]}" "$scratch/run_table_break.$ext" 2>&1); then
      echo "FAIL: $set ($ext) exited 0" >&2; exit 1
    fi
    grep -qF "$message" <<<"$err" || { echo "FAIL: $set ($ext): $err" >&2; exit 1; }
    has_md5 "$scratch/run_table_test.tsv" "$good_md5"
    step "  $set ($ext): stopped, output unchanged"
  done <<'EOF'
a_typo|a_typo/samples.tsv: SRR6357007
b_space|spaces around a value in column run: "SRR6357070 "
c_dup|run repeated: SRR6357070
d_mate|SRR6357070: read 2 count missing
e_count|num_seqs is not a whole number of up to 15 digits: -1
f_path|read counts come from other files than
g_ragged|read_counts.tsv: line(s) 2 do not have 8 fields
h_header|samples.tsv: column name repeated: replicate
i_empty|samples.tsv: no data rows
j_quote|reads.tsv: quote character in the file
k_big|replicate is not a whole number of up to 9 digits: 2147483648
EOF
  copy good
  mkdir -p "$scratch/out_dir"
  sed -i "s#$scratch/run_table_test.tsv#$scratch/out_dir#" "$scratch/run_table_break.$ext"
  if err=$("${run[@]}" "$scratch/run_table_break.$ext" 2>&1); then
    echo "FAIL: unreplaceable output ($ext) exited 0" >&2; exit 1
  fi
  grep -qF "could not replace $scratch/out_dir" <<<"$err" || { echo "FAIL: unreplaceable output ($ext): $err" >&2; exit 1; }
  if compgen -G "$scratch/out_dir.*.tmp" > /dev/null; then echo "FAIL: temporary file left ($ext)" >&2; exit 1; fi
  rmdir "$scratch/out_dir"
  step "  output cannot be replaced ($ext): stopped, no temporary file left"
done

step "Chapter 15's setting and Biostrings (the setup script made the setting)"
grep -q '^run-post-link-scripts *= *"insecure"' .pixi/config.toml
pixi run Rscript -e 'suppressPackageStartupMessages(library(Biostrings))'

step "Chapter 15's first command"
pixi run seqkit stats -T data/raw/SRR6357070_1.fastq.gz data/ref/genome.fa.gz
