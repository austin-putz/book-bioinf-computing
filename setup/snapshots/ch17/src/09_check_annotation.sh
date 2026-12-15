#!/usr/bin/env bash
# 09_check_annotation.sh: check an annotation (GTF) against the genome's
# .fai index, then write its transcripts as a sorted, indexed BED file.
# Run from the project folder:
#   pixi run bash src/09_check_annotation.sh [gtf] [fai] [outdir]
#   gtf     the annotation, gzipped (default data/ref/genes.gtf.gz)
#   fai     the genome's index (default data/ref/genome.fa.fai)
#   outdir  where transcripts.bed.gz and its .tbi go
#           (default results/annotation)
# Fails (exit 1, earlier output left as it was) on: an output name
# taken by something that is not a file; a missing or incomplete input;
# a .fai line that is not a name and four whole numbers, or a name
# twice; a GTF line without nine tab-separated fields, a start or end
# that is not a whole number, start < 1 or start > end, a strand other
# than + - or .; a transcript line whose attributes are not key "value";
# pairs, or without exactly one transcript_id, or with an ID used
# before; a line that ends past its sequence's length; no
# transcript left. Lines on sequences the .fai does not name are left
# out, counted, and named in the summary (exit 0).
# A check of these fields only: it does not prove that the GTF was
# made for this genome assembly. Run one at a time per output folder.
# Stop at an error, an unset variable, or a failed step of a pipe
set -euo pipefail
[[ -f pixi.toml ]] || { echo "run from the project folder" >&2; exit 1; }

# ${1:-default}: the first argument if given, else the default. The
# breakages in section 8 give other files and an output folder of
# their own, so results/ is left alone
gtf=${1:-data/ref/genes.gtf.gz}
fai=${2:-data/ref/genome.fa.fai}
outdir=${3:-results/annotation}
bed=$outdir/transcripts.bed.gz
mkdir -p "$outdir" logs
log="$(mktemp "logs/09_check_annotation_$(date +%Y-%m-%dT%H%M%S)_XXXX.log")"
# Everything is built in a staging folder inside outdir, and moved
# into place only after it passed every check
stage="$(mktemp -d "$outdir/.stage.XXXXXX")"
# Delete the staging folder when the script ends, however it ends
trap 'rm -rf "$stage"' EXIT

# Everything in { } goes to the screen and to the log (tee),
# error messages too (2>&1)
{
  echo "started:  $(date "+%Y-%m-%d %H:%M:%S %z")"
  echo "script:   $(md5sum src/09_check_annotation.sh)"
  echo "tabix:    $(tabix --version | head -n 1)"
  echo "gtf:      $gtf"
  echo "fai:      $fai"

  # 1. The output names: free, or files from an earlier run (moving a
  # file onto a folder's name would put it inside the folder).
  for f in "$bed" "$bed.tbi" "$bed.csi"; do
    [[ ! -e $f || -f $f ]] || { echo "$f: exists and is not a file" >&2; exit 1; }
  done
  # The inputs: both there, the GTF a complete gzip file, and the
  # .fai five tab-separated columns: a name, then four whole numbers
  # (length > 0), every name once.
  [[ -f $gtf ]] || { echo "$gtf: not found" >&2; exit 1; }
  [[ -s $fai ]] || { echo "$fai: not found or empty" >&2; exit 1; }
  gzip -t "$gtf" 2> /dev/null || { echo "$gtf: not a complete gzip file" >&2; exit 1; }
  awk -F'\t' -v f="$fai" '
    NF != 5 || $1 == "" { print f ": line " NR ": needs five tab-separated columns" > "/dev/stderr"; exit 1 }
    $2 !~ /^[0-9]+$/ || $3 !~ /^[0-9]+$/ || $4 !~ /^[0-9]+$/ || $5 !~ /^[0-9]+$/ {
      print f ": line " NR ": columns 2-5 must be whole numbers" > "/dev/stderr"; exit 1 }
    $2 == 0 { print f ": line " NR ": length 0 for " $1 > "/dev/stderr"; exit 1 }
    seen[$1]++ { print f ": line " NR ": name repeated: " $1 > "/dev/stderr"; exit 1 }' "$fai"

  # 2. The syntax of every line that is not a comment, on any sequence.
  # A gene line has only gene_id, so only transcript lines must have a
  # transcript_id. id_of() takes the attributes off one key "value"; pair
  # at a time, so only a key that is exactly transcript_id counts. The
  # IDs go to ids.tsv (line number, ID) for step 3.
  gzip -dc "$gtf" > "$stage/genes.gtf"
  awk -F'\t' -v f="$gtf" -v out="$stage/ids.tsv" '
    function fail(why) { print f ": line " NR ": " why > "/dev/stderr"; exit 1 }
    function id_of(rest,   key, value, id, n) {
      while (rest ~ /[^ ]/) {
        # A key, spaces, a value (quoted or not), and ; (or the end)
        if (!match(rest, /^ *[^ ";]+ +("[^"]*"|[^ ";]+) *(;|$)/))
          fail("attributes must be key \"value\"; pairs")
        key = value = substr(rest, 1, RLENGTH)
        rest = substr(rest, RLENGTH + 1)
        sub(/^ */, "", key); sub(/ .*/, "", key)
        if (key != "transcript_id") continue
        sub(/^ *[^ ]+ +"?/, "", value); sub(/"? *;?$/, "", value)
        id = value; n++
      }
      if (id == "") fail("transcript line without a transcript_id")
      if (n > 1) fail("transcript line with more than one transcript_id")
      return id
    }
    /^#/ { next }
    NF != 9 { fail("needs nine tab-separated fields, has " NF) }
    $4 !~ /^[0-9]+$/ || $5 !~ /^[0-9]+$/ { fail("start and end must be whole numbers") }
    # +0: compare as numbers, not as text
    $4 + 0 < 1 { fail("start below 1") }
    $4 + 0 > $5 + 0 { fail("start " $4 " is after end " $5) }
    $7 !~ /^[-+.]$/ { fail("strand must be + - or .") }
    $3 == "transcript" {
      id = id_of($9)
      if (seen[id]++) fail("transcript_id used twice: " id)
      print NR "\t" id > out
    }' "$stage/genes.gtf"
  touch "$stage/ids.tsv"   # no transcript line: an empty file

  # 3. Names and bounds, for well-formed lines. Three files in turn, and
  # file= says which one awk is in: the .fai, step 2's IDs, the GTF. A
  # line on a sequence the .fai does not name is left out and counted; a
  # line past its sequence's end fails. Each transcript goes to
  # accepted.tsv with the GTF's own numbers (ID, sequence, start, end,
  # strand), for the BED and for step 5.
  awk -F'\t' -v f="$gtf" -v out="$stage/accepted.tsv" -v miss="$stage/missing.txt" '
    BEGIN { OFS = "\t" }
    file == "fai" { len[$1] = $2; next }
    file == "ids" { id[$1] = $2; next }
    /^#/ { next }
    !($1 in len) { print $1 > miss; next }
    $5 + 0 > len[$1] { print f ": line " FNR ": end " $5 " is past the end of " $1 \
                       " (" len[$1] ")" > "/dev/stderr"; exit 1 }
    $3 == "transcript" { print id[FNR], $1, $4, $5, $7 > out }
  ' file=fai "$fai" file=ids "$stage/ids.tsv" file=gtf "$stage/genes.gtf"
  touch "$stage/accepted.tsv" "$stage/missing.txt"
  n=$(wc -l < "$stage/accepted.tsv")
  [[ $n -gt 0 ]] || { echo "$gtf: no transcript on a sequence named in $fai" >&2; exit 1; }

  # 4. The BED: start - 1 (BED counts from 0), the same end, the ID,
  # score 0, the strand. LC_ALL=C sort: sequence names as text (-k1,1),
  # then starts as numbers (-k2,2n). Then compress in blocks (bgzip)
  # and index (tabix -p bed: the columns of a BED file).
  awk -F'\t' 'BEGIN { OFS = "\t" } { print $2, $3 - 1, $4, $1, 0, $5 }' "$stage/accepted.tsv" |
    LC_ALL=C sort -k1,1 -k2,2n > "$stage/transcripts.bed"
  bgzip "$stage/transcripts.bed"
  tabix -p bed "$stage/transcripts.bed.gz"

  # 5. Read the staged BED back and check it before publishing: as many
  # lines as accepted transcripts, and every ID once (delete: a second
  # line with the same ID finds nothing left to match), on the same
  # sequence and strand, with start - 1 and the same end (a BED with both
  # ends shifted fails); and tabix finds the first transcript at its first base.
  [[ $(gzip -dc "$stage/transcripts.bed.gz" | wc -l) -eq $n ]] ||
    { echo "staged BED: line count differs from $n transcripts" >&2; exit 1; }
  gzip -dc "$stage/transcripts.bed.gz" | awk -F'\t' '
    NR == FNR { want[$1] = $2 "\t" ($3 - 1) "\t" $4 "\t" $5; next }
    !($4 in want) || want[$4] != $1 "\t" $2 "\t" $3 "\t" $6 {
      print "staged BED: " $4 " does not match the GTF" > "/dev/stderr"; exit 1 }
    { delete want[$4] }' "$stage/accepted.tsv" -
  IFS=$'\t' read -r id1 seq1 start1 _ < "$stage/accepted.tsv"
  tabix "$stage/transcripts.bed.gz" "$seq1:$start1-$start1" | cut -f 4 | grep -qxF "$id1" ||
    { echo "staged BED: tabix does not find $id1 at $seq1:$start1" >&2; exit 1; }

  # 6. Publish: remove the old indexes first (.tbi, and a .csi, which
  # tabix would use before the .tbi), then move the BED, then its index.
  # A run that stops in this step leaves a BED without an index, which
  # tabix refuses, and prints no summary; run the script again.
  rm -f "$bed.tbi" "$bed.csi"
  mv -f "$stage/transcripts.bed.gz" "$bed"
  mv -f "$stage/transcripts.bed.gz.tbi" "$bed.tbi"
  # sum=$( ): a failed md5sum stops the script; inside echo it would not
  sum=$(md5sum "$bed")
  echo "output:   $sum"
  echo "finished: $(date "+%Y-%m-%d %H:%M:%S %z")"

  # 7. The summary: transcripts, sequences, and any lines left out
  k=$(cut -f 2 "$stage/accepted.tsv" | sort -u | wc -l)
  s=s; [[ $n -ne 1 ]] || s=""
  ks=s; [[ $k -ne 1 ]] || ks=""
  summary="annotation: $n transcript$s on $k sequence$ks, all within the genome"
  m=$(wc -l < "$stage/missing.txt")
  if [[ $m -gt 0 ]]; then
    # The names left out, once each, separated by commas
    names=$(LC_ALL=C sort -u "$stage/missing.txt" | paste -s -d, -)
    ls=s; [[ $m -ne 1 ]] || ls=""
    seqs="a sequence"; [[ $names != *,* ]] || seqs="sequences"
    summary="$summary; $m line$ls on $seqs not in the genome ($names), left out"
  fi
  echo "$summary"
} 2>&1 | tee "$log"
