#!/usr/bin/env bash
# 07_check_fastq.sh: check every run's pair of FASTQ files before using them.
# Run from the project folder:  pixi run bash src/07_check_fastq.sh [table] [outdir]
#   table   runs to check (default data/meta/reads.tsv: sample run fastq_1 fastq_2)
#   outdir  where fastq_checks.tsv goes (default results)
# Per run: both files complete (gzip -t) and readable as FASTQ (seqkit), with
# reads and no empty read, every quality byte in ASCII 33-126; mates in the
# same order (read IDs); read counts against results/read_counts.tsv.
# Exit status 1 if a check fails; counts that are only pending give 0.
# Not checked: a "+" line that repeats a different header; the quality
# encoding (Phred+33 is declared, not guessed); IDs that end in /1 and /2.
set -euo pipefail
[[ -f pixi.toml ]] || { echo "run from the project folder" >&2; exit 1; }

table=${1:-data/meta/reads.tsv}
outdir=${2:-results}
counts=results/read_counts.tsv
mkdir -p "$outdir" logs
log="$(mktemp "logs/07_check_fastq_$(date +%Y-%m-%dT%H%M%S)_XXXX.log")"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

{
  echo "started:  $(date "+%Y-%m-%d %H:%M:%S %z")"
  echo "script:   $(md5sum src/07_check_fastq.sh)"
  echo "seqkit:   $(seqkit version)"
  echo "table:    $table"
  # 1. The table: header, at least one run, no run twice, two distinct files.
  [[ -f $table ]] || { echo "$table: not found" >&2; exit 1; }
  [[ $(head -n 1 "$table") == $'sample\trun\tfastq_1\tfastq_2' ]] ||
    { echo "$table: header must be: sample run fastq_1 fastq_2 (tabs)" >&2; exit 1; }
  [[ $(tail -n +2 "$table" | wc -l) -gt 0 ]] || { echo "$table: no runs" >&2; exit 1; }
  dup=$(tail -n +2 "$table" | cut -f 2 | sort | uniq -d)
  [[ -z $dup ]] || { echo "$table: run repeated: $dup" >&2; exit 1; }
  while IFS=$'\t' read -r _ run fq1 fq2; do
    [[ -f $fq1 && -f $fq2 ]] || { echo "$run: file not found: '$fq1' or '$fq2'" >&2; exit 1; }
    [[ $(md5sum < "$fq1") != $(md5sum < "$fq2") ]] ||
      { echo "$run: fastq_1 and fastq_2 are the same file" >&2; exit 1; }
  done < <(tail -n +2 "$table")

  printf 'run\tstructure\tmates\treads_1\treads_2\tencoding\tqual_min\tqual_max\tcounts\n' \
    > "$outdir/fastq_checks.tsv.tmp"
  runs=0 failed=() pending=()
  while IFS=$'\t' read -r _ run fq1 fq2; do
    runs=$((runs + 1))
    # 2. Structure, file by file; the first problem found is reported.
    structure=ok
    for i in 1 2; do
      if [[ $i == 1 ]]; then fq=$fq1; else fq=$fq2; fi
      if ! gzip -t "$fq" 2> /dev/null; then structure="incomplete gzip: $fq"; break; fi
      if ! seqkit seq -n -i "$fq" > "$tmp/$i.ids" 2> /dev/null; then
        structure="not readable as FASTQ: $fq"; break
      fi
      stats=$(seqkit stats -T "$fq" | awk -F'\t' 'NR == 2 { print $2 ":" $4 ":" $6 }')
      if [[ $stats != FASTQ:* ]]; then structure="not FASTQ: $fq"; break; fi
      if [[ $stats == FASTQ:0:* ]]; then structure="no reads: $fq"; break; fi
      if [[ $stats == *:0 ]]; then structure="a read with no bases: $fq"; break; fi
      seqkit fx2tab -i "$fq" | cut -f 3 | LC_ALL=C fold -w 1 | LC_ALL=C sort -u > "$tmp/$i.qual"
      if LC_ALL=C grep -q '[^!-~]' "$tmp/$i.qual"; then
        structure="quality byte outside ASCII 33-126: $fq"; break
      fi
    done
    mates=- n1=- n2=- encoding=- qmin=- qmax=- counted=-
    if [[ $structure == ok ]]; then
      # 3. Mates: the same read IDs, in the same order.
      n1=$(wc -l < "$tmp/1.ids") n2=$(wc -l < "$tmp/2.ids")
      if [[ $n1 != "$n2" ]]; then mates="read counts differ"
      elif cmp -s "$tmp/1.ids" "$tmp/2.ids"; then mates=ok
      else
        first=$(cmp "$tmp/1.ids" "$tmp/2.ids" || true)   # "... differ: char 20, line 3"
        mates="IDs out of step from read ${first##* }"
      fi
      # 4. Encoding: declared, with the lowest and highest quality character.
      LC_ALL=C sort -u "$tmp/1.qual" "$tmp/2.qual" > "$tmp/both.qual"
      qmin=$(head -n 1 "$tmp/both.qual") qmax=$(tail -n 1 "$tmp/both.qual")
      encoding="phred+33 (declared)"
      [[ $(printf '%d' "'$qmin") -lt 59 ]] ||   # nothing below ";": Phred+64 would fit too
        encoding="phred+33 (declared; alphabet alone would be ambiguous)"
      # 5. Counts: each file's row in results/read_counts.tsv, if there is one.
      counted=match
      for i in 1 2; do
        if [[ $i == 1 ]]; then fq=$fq1 n=$n1; else fq=$fq2 n=$n2; fi
        rows=""
        [[ ! -f $counts ]] || rows=$(awk -F'\t' -v f="$fq" '$1 == f { print $4 }' "$counts")
        if [[ -z $rows ]]; then [[ $counted != match ]] || counted=pending
        elif [[ $rows == *$'\n'* ]]; then counted="duplicate rows"
        elif [[ $rows != "$n" ]]; then counted=mismatch
        fi
      done
    fi
    printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$run" "$structure" "$mates" \
      "$n1" "$n2" "$encoding" "$qmin" "$qmax" "$counted" >> "$outdir/fastq_checks.tsv.tmp"
    echo "$run: structure $structure; mates $mates; counts $counted"
    if [[ $structure != ok || $mates != ok || $counted == mismatch || $counted == duplicate* ]]; then
      failed+=("$run")
    elif [[ $counted == pending ]]; then
      pending+=("$run")
    fi
  done < <(tail -n +2 "$table")
  mv "$outdir/fastq_checks.tsv.tmp" "$outdir/fastq_checks.tsv"
  echo "output:   $(md5sum "$outdir/fastq_checks.tsv")"
  echo "finished: $(date "+%Y-%m-%d %H:%M:%S %z")"

  s=s; [[ $runs -ne 1 ]] || s=""
  ps=s; [[ ${#pending[@]} -ne 1 ]] || ps=""
  if [[ ${#failed[@]} -gt 0 ]]; then
    echo "fastq checks: $runs run$s ($((2 * runs)) files): FAILED for ${failed[*]} (see above)"
    exit 1
  elif [[ ${#pending[@]} -gt 0 ]]; then
    echo "counts pending: ${pending[*]} not in $counts."
    echo "  If you downloaded Chapter 10's runs: update src/01_count_reads.sh to Chapter 10's"
    echo "  version (section \"Job arrays\"), then run: pixi run bash src/01_count_reads.sh"
    echo "fastq checks: $runs run$s ($((2 * runs)) files): structure and mates passed;" \
      "counts pending for ${#pending[@]} run$ps (see above)"
  else
    echo "fastq checks: $runs run$s ($((2 * runs)) files): all passed"
  fi
} 2>&1 | tee "$log"
