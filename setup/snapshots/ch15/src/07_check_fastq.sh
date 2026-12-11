#!/usr/bin/env bash
# 07_check_fastq.sh: check every run's pair of FASTQ files before using them.
# Run from the project folder:  pixi run bash src/07_check_fastq.sh [table] [outdir]
#   table   runs to check (default data/meta/reads.tsv: sample run fastq_1 fastq_2)
#   outdir  where fastq_checks.tsv goes (default results)
# Per run: both files complete (gzip -t) and readable as FASTQ (seqkit), with
# reads and no empty read, every quality byte in ASCII 33-126; mates in the
# same order (read IDs); read counts against results/read_counts.tsv.
# A problem with the table stops the script before any FASTQ is read and
# leaves fastq_checks.tsv as it was. Otherwise the table is replaced, with a
# row per run; exit status 1 if a check failed (counts only pending give 0).
# Not checked: a "+" line that repeats a different header; the quality
# encoding (Phred+33 is declared, not guessed); IDs that end in /1 and /2.
set -euo pipefail
[[ -f pixi.toml ]] || { echo "run from the project folder" >&2; exit 1; }

table=${1:-data/meta/reads.tsv}
outdir=${2:-results}
counts=results/read_counts.tsv
report=$outdir/fastq_checks.tsv
mkdir -p "$outdir" logs
log="$(mktemp "logs/07_check_fastq_$(date +%Y-%m-%dT%H%M%S)_XXXX.log")"
tmp="$(mktemp -d)"
part="$(mktemp -d "$outdir/.fastq_checks.XXXXXX")"
trap 'rm -rf "$tmp" "$part"' EXIT

{
  echo "started:  $(date "+%Y-%m-%d %H:%M:%S %z")"
  echo "script:   $(md5sum src/07_check_fastq.sh)"
  echo "seqkit:   $(seqkit version)"
  echo "table:    $table"
  # 1. The table: exact header, four filled fields per row, no run twice.
  [[ -f $table ]] || { echo "$table: not found" >&2; exit 1; }
  [[ ! -d $report ]] || { echo "$report: is a folder; move it out of the way" >&2; exit 1; }
  awk -F'\t' -v t="$table" -v out="$tmp/runs.tsv" '
    NR == 1 { if ($0 == "sample\trun\tfastq_1\tfastq_2") next
              print t ": header must be: sample run fastq_1 fastq_2 (tabs)" > "/dev/stderr"; exit 1 }
    NF != 4 || $1 == "" || $2 == "" || $3 == "" || $4 == "" {
              print t ": line " NR ": needs four fields, none empty (tabs)" > "/dev/stderr"; exit 1 }
    seen[$2]++ { print t ": line " NR ": run repeated: " $2 > "/dev/stderr"; exit 1 }
    { print > out }' "$table"
  [[ -s $tmp/runs.tsv ]] || { echo "$table: no runs" >&2; exit 1; }
  while IFS=$'\t' read -r _ run fq1 fq2; do
    [[ -f $fq1 && -f $fq2 ]] || { echo "$run: file not found: '$fq1' or '$fq2'" >&2; exit 1; }
    [[ $(gzip -dc "$fq1" 2> /dev/null | md5sum) != $(gzip -dc "$fq2" 2> /dev/null | md5sum) ]] ||
      { echo "$run: fastq_1 and fastq_2 hold the same data once decompressed" >&2; exit 1; }
  done < "$tmp/runs.tsv"

  printf 'run\tstructure\tmates\treads_1\treads_2\tencoding\tqual_min\tqual_max\tcounts\n' \
    > "$part/fastq_checks.tsv"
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
      if ! seqkit seq -q "$fq" > "$tmp/$i.q" 2> /dev/null; then
        structure="not readable as FASTQ: $fq"; break
      fi
      if [[ $(LC_ALL=C tr -d '!-~\n' < "$tmp/$i.q" | wc -c) -gt 0 ]]; then
        structure="quality byte outside ASCII 33-126: $fq"; break
      fi
      LC_ALL=C tr -d '\n' < "$tmp/$i.q" | LC_ALL=C fold -w 1 | LC_ALL=C sort -u > "$tmp/$i.qual"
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
      [[ $(printf '%d' "'$qmin") -lt 59 ]] ||   # nothing below ";" (59): Solexa+64 fits too
        encoding="phred+33 (declared; alphabet alone would be ambiguous)"
      # 5. Counts: each file's rows in results/read_counts.tsv, by exact path.
      counted=match
      for i in 1 2; do
        if [[ $i == 1 ]]; then fq=$fq1 n=$n1; else fq=$fq2 n=$n2; fi
        found="0 -"
        [[ ! -f $counts ]] || found=$(awk -F'\t' -v f="$fq" '$1 == f { k++; if (k == 1) v = $4 }
          END { print k + 0, (v == "" ? "(blank)" : v) }' "$counts")
        read -r k value <<< "$found"
        if [[ $k -eq 0 ]]; then r=pending
        elif [[ $k -gt 1 ]]; then r="duplicate rows for $fq"
        elif [[ ! $value =~ ^[0-9]+$ ]]; then r="not a count for $fq: $value"
        elif [[ $value != "$n" ]]; then r="mismatch for $fq"
        else r=match
        fi
        # Keep the worse of the two files' results: match, then pending, then a failure.
        [[ $counted != match && ($counted != pending || $r == match) ]] || counted=$r
      done
    fi
    printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$run" "$structure" "$mates" \
      "$n1" "$n2" "$encoding" "$qmin" "$qmax" "$counted" >> "$part/fastq_checks.tsv"
    echo "$run: structure $structure; mates $mates; counts $counted"
    if [[ $structure != ok || $mates != ok || ($counted != match && $counted != pending) ]]; then
      failed+=("$run")
    elif [[ $counted == pending ]]; then
      pending+=("$run")
    fi
  done < "$tmp/runs.tsv"
  mv -f "$part/fastq_checks.tsv" "$report"
  sum=$(md5sum "$report")
  echo "output:   $sum"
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
