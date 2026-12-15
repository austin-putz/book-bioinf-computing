#!/usr/bin/env bash
# After Chapter 17: its supplied script, src/09_check_annotation.sh, is
# in place as the chapter prints it (the catch-up script installs it but
# does not run it: no later chapter reads its output). The script's own
# behavior is tested here by running it: on the project's GTF (the
# chapter's summary line, 124 BED lines, CDC19 at its first base and
# nothing at the base before), on a small valid GTF with two sequences
# (so no number of the test data is built into the script), and on each
# breakage (exit 1, its message, nothing published), and for what an
# earlier run left behind (kept when a later run fails; an old .csi
# removed; a folder with an output's name refused). Then Chapter 18's
# first command.
# shellcheck disable=SC2016  # broken() takes awk programs, in single quotes on purpose
# shellcheck source=tests/catchup/_lib.sh
source "$(dirname "$0")/_lib.sh"

step "Chapter 17's script is in place"
cmp -s src/09_check_annotation.sh "$BOOK_REPO/setup/snapshots/ch17/src/09_check_annotation.sh"

step "Chapter 17's check: src/09_check_annotation.sh on the project"
t=ch17/ci; rm -rf "$t"; mkdir -p "$t"
out=$(pixi run bash src/09_check_annotation.sh 2>&1)
grep -qxF "annotation: 124 transcripts on 1 sequence, all within the genome; 1 line on a sequence not in the genome (not_in_genome), left out" <<<"$out"
B=results/annotation/transcripts.bed.gz
[[ -s $B.tbi ]]
[[ $(gzip -dc "$B" | wc -l) -eq 124 ]]
[[ $(pixi run tabix "$B" I:71786-71786) == "$(printf 'I\t71785\t73288\tYAL038W\t0\t+')" ]]
[[ -z $(pixi run tabix "$B" I:71785-71785) ]]

step "A small valid GTF: two sequences, a gene line, a comment"
printf 'A\t1000\t3\t60\t61\nB\t500\t1023\t60\t61\n' > "$t/small.fai"
{
  printf '#!a comment\n'
  printf 'B\tx\tgene\t10\t400\t.\t-\t.\tgene_id "g3";\n'
  printf 'B\tx\ttranscript\t10\t400\t.\t-\t.\tgene_id "g3"; transcript_id "t3";\n'
  printf 'A\tx\ttranscript\t500\t900\t.\t+\t.\tgene_id "g2"; transcript_id "t2";\n'
  printf 'A\tx\texon\t500\t900\t.\t+\t.\tgene_id "g2"; transcript_id "t2";\n'
  printf 'A\tx\ttranscript\t1\t1000\t.\t.\t.\tgene_id "g1"; transcript_id "t1";\n'
} | gzip > "$t/small.gtf.gz"
out=$(pixi run bash src/09_check_annotation.sh "$t/small.gtf.gz" "$t/small.fai" "$t/small" 2>&1)
grep -qxF "annotation: 3 transcripts on 2 sequences, all within the genome" <<<"$out"
diff <(gzip -dc "$t/small/transcripts.bed.gz") <(printf 'A\t0\t1000\tt1\t0\t.\nA\t499\t900\tt2\t0\t+\nB\t9\t400\tt3\t0\t-\n')
[[ $(pixi run tabix "$t/small/transcripts.bed.gz" B:10-10 | cut -f 4) == t3 ]]

step "Chapter 17's check refuses broken inputs (exit 1, its message, nothing published)"
expect_fail() {   # gtf fai message
  local out got=0
  out=$(pixi run bash src/09_check_annotation.sh "$1" "$2" "$t/out" 2>&1) || got=$?
  [[ $got -eq 1 ]] || { echo "FAIL: $1 $2 exited $got, not 1" >&2; exit 1; }
  grep -qF "$3" <<<"$out" || { echo "FAIL: $1 $2: $out" >&2; exit 1; }
  [[ -z $(ls -A "$t/out") ]] || { echo "FAIL: $1 $2 published something" >&2; exit 1; }
  step "  $3"
}
gtf=data/ref/genes.gtf.gz fai=data/ref/genome.fa.fai
broken() {   # name awk-program: a copy of the GTF changed by awk
  gzip -dc "$gtf" | awk 'BEGIN { FS = OFS = "\t" } '"$2" | gzip > "$t/$1.gtf.gz"
}
broken past_end 'NR == 2 { $5 = 230219 } { print }'
expect_fail "$t/past_end.gtf.gz" "$fai" "line 2: end 230219 is past the end of I (230218)"
broken start_after_end 'NR == 2 { $4 = 649; $5 = 335 } { print }'
expect_fail "$t/start_after_end.gtf.gz" "$fai" "line 2: start 649 is after end 335"
broken eight_fields 'NR == 2 { print $1, $2, $3, $4, $5, $6, $7, $9; next } { print }'
expect_fail "$t/eight_fields.gtf.gz" "$fai" "line 2: needs nine tab-separated fields, has 8"
broken chr_names '$1 == "I" { $1 = "chrI" } { print }'
expect_fail "$t/chr_names.gtf.gz" "$fai" "no transcript on a sequence named in"
broken bad_strand 'NR == 2 { $7 = "?" } { print }'
expect_fail "$t/bad_strand.gtf.gz" "$fai" "line 2: strand must be + - or ."
broken no_id '$3 == "transcript" && !d { sub(/transcript_id "[^"]+";/, ""); d = 1 } { print }'
expect_fail "$t/no_id.gtf.gz" "$fai" "transcript line without a transcript_id"
broken other_key '$3 == "transcript" && !d { sub(/transcript_id/, "my_transcript_id"); d = 1 } { print }'
expect_fail "$t/other_key.gtf.gz" "$fai" "transcript line without a transcript_id"
broken two_ids '$3 == "transcript" && !d { $9 = $9 " transcript_id \"b\";"; d = 1 } { print }'
expect_fail "$t/two_ids.gtf.gz" "$fai" "transcript line with more than one transcript_id"
broken gff_style '$3 == "transcript" && !d { $9 = "ID=a;Parent=b"; d = 1 } { print }'
expect_fail "$t/gff_style.gtf.gz" "$fai" 'attributes must be key "value"; pairs'
cat "$fai" "$fai" > "$t/twice.fai"
expect_fail "$gtf" "$t/twice.fai" "line 2: name repeated: I"
head -c 2000 "$gtf" > "$t/cut.gtf.gz"
expect_fail "$t/cut.gtf.gz" "$fai" "not a complete gzip file"

step "A failed run leaves the earlier pair as it was"
before=$(md5sum "$t"/small/*)
got=0; pixi run bash src/09_check_annotation.sh "$t/past_end.gtf.gz" "$fai" "$t/small" > /dev/null 2>&1 || got=$?
[[ $got -eq 1 ]]
[[ $(md5sum "$t"/small/*) == "$before" ]]

step "An old .csi is removed, so tabix uses the new index"
mkdir -p "$t/csi"
printf 'I\t10\t20\told\n' | pixi run bgzip > "$t/csi/transcripts.bed.gz"
pixi run tabix -C -p bed "$t/csi/transcripts.bed.gz"
pixi run bash src/09_check_annotation.sh "$gtf" "$fai" "$t/csi" > /dev/null 2>&1
[[ ! -e $t/csi/transcripts.bed.gz.csi ]]
[[ $(pixi run tabix "$t/csi/transcripts.bed.gz" I:203403-203403 | cut -f 4) == YAR050W ]]

step "A folder with an output's name is refused, and left empty"
for name in transcripts.bed.gz transcripts.bed.gz.tbi; do
  mkdir -p "$t/dir/$name"
  got=0; out=$(pixi run bash src/09_check_annotation.sh "$gtf" "$fai" "$t/dir" 2>&1) || got=$?
  [[ $got -eq 1 ]]
  grep -qF "$name: exists and is not a file" <<<"$out"
  [[ $(ls -A "$t/dir") == "$name" && -z $(ls -A "$t/dir/$name") ]]
  rmdir "$t/dir/$name"
done
rm -rf "$t"

step "Chapter 18's first command: file"
f=$(file data/meta/reads.tsv data/raw/SRR6357070_1.fastq.gz results/align/SRR6357070.sorted.bam results/align/SRR6357070.sorted.bam.bai)
grep -qE 'SRR6357070_1.fastq.gz: +gzip compressed data' <<<"$f"
# Newer file versions name BGZF; older ones say gzip
grep -qE 'SRR6357070.sorted.bam: +(Blocked GNU Zip Format|gzip compressed data)' <<<"$f"
grep -q 'SRR6357070.sorted.bam.bai: .*BAI' <<<"$f"
