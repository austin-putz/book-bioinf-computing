#!/usr/bin/env bash
# ch16_values.sh -------------------------------------------------------------
# Rebuilds every value Chapter 16 (SAM, BAM, CRAM) shows: the STAR index
# and its BUILD.txt, the supplied src/08_align.sh, the SAM record and
# header, FLAG, MAPQ and CIGAR tables, flagstat, sizes of SAM, BAM and
# CRAM, idxstats, the sorting and index errors, the six cases of section 9
# (copies only), the CIGAR toy, and exercise 3's bgzip check. Then runs
# scripts/ch16_values.R and scripts/ch16_values.py (the section 10 tabs).
# Every number the chapter's text depends on, the exit statuses it shows,
# and the key words of the messages it quotes are checked with expect(),
# status() and says(): the script stops at the first one that differs.
#
#   bash scripts/ch16_values.sh [workdir]      (from the book repo)
#
# In [workdir] (default: a new temporary folder) it builds a stand-in
# home: ~/bioinf-computing with the SRR6357070 pair from the pinned test
# data, and the stand-in shared reference (genome.fa.gz, genes.gtf.gz,
# Chapter 3's checksums.md5, Chapter 15's genome.fa and genome.fa.fai,
# read-only), linked as data/ref. Commands run with the repository's
# environment (setup/pixi.toml). Section 9(f) downloads nf-core's own
# WT_REP1.sorted.bam (6.6 MB) into the stand-in ch16/.
#
# Run 2026-12-10 on osx-64: STAR 2.7.11b, samtools 1.24, pixi 0.84.2.
# Inputs and checksums: data/README.md. Code: MIT (LICENSE-CODE).
set -euo pipefail
BOOK=$(cd "$(dirname "$0")/.." && pwd)
W=${1:-$(mktemp -d)}
TESTDATA="https://raw.githubusercontent.com/nf-core/test-datasets/9dd6d014f560e182047992834a8d267214fbccd1"
px() { pixi run --manifest-path "$BOOK/setup/pixi.toml" "$@"; }
h() { printf '\n=== %s\n' "$*"; }
status() {   # expected-status command...: show the output and the status; check it
  local want=$1 got=0; shift
  "$@" || got=$?
  echo "status $got"
  expect "status of ${*: -1}" "$want" "$got"
}
says() {   # fragment command...: show the output (stdout and stderr); it must contain fragment
  local frag=$1 out; shift
  out=$("$@" 2>&1 || true); printf '%s\n' "$out"
  [[ $out == *"$frag"* ]] && echo "ok  message: $frag" || { echo "MISSING message '$frag'" >&2; exit 1; }
}
expect() {   # what expected actual
  if [[ $2 == "$3" ]]; then echo "ok  $1: $3"
  else echo "MISMATCH $1: expected '$2', got '$3'" >&2; exit 1; fi
}
fetch() {   # url dest md5
  [[ -f $2 && $(md5sum < "$2" | cut -c1-32) == "$3" ]] && return
  curl -fsSL --retry 2 -o "$2" "$1"
  [[ $(md5sum < "$2" | cut -c1-32) == "$3" ]] || { echo "checksum: $2" >&2; exit 1; }
}

# --- The stand-in home ---------------------------------------------------------
P="$W/bioinf-computing"; S="$W/bioinf-computing-shared/references/yeast_R64-1-1_test"
mkdir -p "$P/data/raw" "$P/results" "$P/src" "$P/ch16" "$S"
[[ -w $S ]] || chmod u+w "$S"
fetch "$TESTDATA/testdata/GSE110004/SRR6357070_1.fastq.gz" "$P/data/raw/SRR6357070_1.fastq.gz" d19f3c7a8b4016fa641458257b99a1a1
fetch "$TESTDATA/testdata/GSE110004/SRR6357070_2.fastq.gz" "$P/data/raw/SRR6357070_2.fastq.gz" d126cc66ed169f69af2c07da0dd73e02
fetch "$TESTDATA/reference/genome.fa.gz" "$S/genome.fa.gz" 4222a07bf01b12782245e0ff774459fe
fetch "$TESTDATA/reference/genes.gtf.gz" "$S/genes.gtf.gz" 504334f6741ee771c665ae845429087f
if [[ ! -f $S/genome.fa.fai ]]; then   # Chapter 15's indexed genome
  gzip -dc "$S/genome.fa.gz" > "$S/genome.fa"
  px seqkit faidx "$S/genome.fa"
  { cat "$BOOK/setup/snapshots/ch03/_shared/checksums.md5"
    (cd "$S" && md5sum genome.fa genome.fa.fai); } > "$S/checksums.md5"
fi
cp "$BOOK/setup/snapshots/ch16/src/08_align.sh" "$P/src/"
cp "$BOOK/setup/pixi.toml" "$P/"   # the script wants a project folder
[[ -e $P/data/ref ]] || ln -s "$S" "$P/data/ref"
chmod a-w "$S"/* "$S" "$P"/data/raw/* 2>/dev/null || true
cd "$P"
B=results/align/SRR6357070.sorted.bam

# --- Section 1 ---------------------------------------------------------------------
h "1. versions"
px samtools --version | head -n 2
expect "STAR" 2.7.11b "$(px STAR --version)"

# --- Section 2: the index, then the script ---------------------------------------------
h "2. STAR index, staged"
SHARED=$S
if [[ ! -e $S/star_index ]]; then
  command rm -rf ch16/stage
  mkdir -p ch16/stage/star_index
  gzip -dc data/ref/genes.gtf.gz > ch16/stage/genes.gtf &&
  px STAR --runMode genomeGenerate --runThreadN 2 \
    --genomeDir ch16/stage/star_index \
    --genomeFastaFiles data/ref/genome.fa \
    --sjdbGTFfile ch16/stage/genes.gtf \
    --genomeSAindexNbases 7 \
    --outFileNamePrefix ch16/stage/ | tail -n 1 &&
  { echo "star $(px STAR --version)"
    echo "settings --genomeSAindexNbases 7, annotation genes.gtf.gz"
    (cd data/ref && md5sum genome.fa genes.gtf.gz)
  } > ch16/stage/star_index/BUILD.txt
  cat ch16/stage/star_index/BUILD.txt
  du -sh ch16/stage/star_index
  chmod u+w "$SHARED"
  mv ch16/stage/star_index "$SHARED"/ && chmod -R a-w "$SHARED/star_index"
  chmod a-w "$SHARED"
fi
ls data/ref/star_index | head -n 4

h "2. the script"
if [[ ! -f $B ]]; then time px bash src/08_align.sh 2>&1 | tail -n 6; fi
ls -l results/align/ | awk 'NR > 1 { print $5, $9 }'
grep -E 'input reads|Uniquely mapped reads|multiple loci|too many loci' results/align/SRR6357070_Log.final.out
expect "unique %" "81.79%" "$(grep 'Uniquely mapped reads %' results/align/SRR6357070_Log.final.out | cut -f 2)"
expect "unique pairs" 40895 "$(grep 'Uniquely mapped reads number' results/align/SRR6357070_Log.final.out | cut -f 2)"
expect "multi pairs" 964 "$(grep 'Number of reads mapped to multiple loci' results/align/SRR6357070_Log.final.out | cut -f 2)"

h "2. the script refuses an index that does not match (in a copy of the project)"
command rm -rf ch16/badproj && mkdir -p ch16/badproj/data/raw ch16/badproj/src ch16/badproj/data/ref
cp pixi.toml ch16/badproj/ && cp src/08_align.sh ch16/badproj/src/
ln -s "$P"/data/raw/SRR6357070_?.fastq.gz ch16/badproj/data/raw/
cp -R "$S"/star_index "$S"/genome.fa "$S"/genome.fa.fai "$S"/genes.gtf.gz ch16/badproj/data/ref/
chmod -R u+w ch16/badproj/data/ref
sed -i 's/^[0-9a-f]\{32\}  genes.gtf.gz/00000000000000000000000000000000  genes.gtf.gz/' ch16/badproj/data/ref/star_index/BUILD.txt
says "not built by this STAR from this reference" bash -c "cd ch16/badproj && pixi run --manifest-path '$BOOK/setup/pixi.toml' bash src/08_align.sh"
command rm ch16/badproj/data/ref/star_index/SA   # an incomplete index
says "star_index/SA: not found or empty" bash -c "cd ch16/badproj && pixi run --manifest-path '$BOOK/setup/pixi.toml' bash src/08_align.sh"
[[ ! -e ch16/badproj/results/align/SRR6357070.sorted.bam ]] && echo "ok  no BAM written"

# --- Section 3 ---------------------------------------------------------------------
h "3. Chapter 1's read, both mates"
px samtools view $B I:164478-164567 | awk '$1 == "SRR6357070.25017281"' | cut -f 1-9
px samtools view $B I:164478-164567 | awk '$1 == "SRR6357070.25017281"' > ch16/read.sam
expect "mates" "99 164478 101M 255 189;147 164566 101M 255 -189;" \
  "$(awk '{ printf "%s %s %s %s %s;", $2, $4, $6, $5, $9 }' ch16/read.sam)"
expect "narrow region" "99" "$(px samtools view $B I:164478-164478 | awk '$1 == "SRR6357070.25017281" { print $2 }')"
h "3. full first record"
head -n 1 ch16/read.sam
h "3. faidx"
px samtools faidx data/ref/genome.fa I:164478-164578
expect "SEQ = reference" "$(px samtools faidx data/ref/genome.fa I:164478-164578 | tail -n +2 | tr -d '\n')" "$(head -n 1 ch16/read.sam | cut -f 10)"
expect "mate SEQ = reference" "$(px samtools faidx data/ref/genome.fa I:164566-164666 | tail -n +2 | tr -d '\n')" "$(tail -n 1 ch16/read.sam | cut -f 10)"
q2=$(gzip -dc data/raw/SRR6357070_2.fastq.gz | awk 'NR % 4 == 1 && $1 == "@SRR6357070.25017281" { getline; getline; getline; print }')
expect "mate QUAL reversed" "$(printf '%s' "$q2" | rev)" "$(tail -n 1 ch16/read.sam | cut -f 11)"
h "3. header"
px samtools view --no-PG -H $B
cut -f 1,2 data/ref/genome.fa.fai

# --- Section 4 ---------------------------------------------------------------------
h "4. samtools flags"
for f in 99 147 77 141 355 163 83; do px samtools flags $f; done
h "4. FLAG values"
px samtools view $B | cut -f 2 | sort | uniq -c | sort -k1,1nr
expect "flag table" "32910 99;32910 147;8949 83;8949 163;8141 77;8141 141;1522 355;1522 403;94 339;94 419;" \
  "$(px samtools view $B | cut -f 2 | sort | uniq -c | sort -k1,1nr -k2,2n | awk '{ printf "%s %s;", $1, $2 }')"
expect "-f 4" 16282 "$(px samtools view -c -f 4 $B)"
expect "-F 4" 86950 "$(px samtools view -c -F 4 $B)"
expect "-F 0x904" 83718 "$(px samtools view -c -F 0x904 $B)"
expect "-f 0x100" 3232 "$(px samtools view -c -f 0x100 $B)"
h "4. flagstat"
cat results/align/SRR6357070.flagstat.txt

# --- Section 5 ---------------------------------------------------------------------
h "5. the spliced read"
px samtools view $B I:142204-142204 | awk '$1 == "SRR6357070.42692509"' | cut -f 1-6
sort -k7,7nr results/align/SRR6357070_SJ.out.tab | head -n 3
h "5. CIGAR operations in primary mapped records"
px samtools view -F 0x904 $B | cut -f 6 | grep -o '[0-9]*[MIDNSHP=X]' | sed 's/[0-9]*//' | sort | uniq -c | sort -k1,1nr
expect "spliced records" 720 "$(px samtools view -F 0x904 $B | cut -f 6 | grep -c N)"
expect "CIGAR table" "85978 M;11839 S;1138 D;792 N;330 I;" \
  "$(px samtools view -F 0x904 $B | cut -f 6 | grep -o '[0-9]*[MIDNSHP=X]' | sed 's/[0-9]*//' | sort | uniq -c | sort -k1,1nr | awk '{ printf "%s %s;", $1, $2 }')"
h "5. MAPQ"
px samtools view $B | cut -f 5 | sort | uniq -c | sort -k1,1nr
expect "MAPQ table" "81790 255;16410 0;3500 1;1532 3;" \
  "$(px samtools view $B | cut -f 5 | sort | uniq -c | sort -k1,1nr | awk '{ printf "%s %s;", $1, $2 }')"
expect "MAPQ of unmapped" "16282 0" "$(px samtools view -f 4 $B | cut -f 5 | sort | uniq -c | awk '{ print $1, $2 }')"
h "5. a multi-mapped pair: its primary and secondary records"
px samtools view $B | awk '$1 == "SRR6357070.14517941"' | cut -f 1-6,12-
expect "multi-mapped pair" "419 12622 3 58M48N43M HI:i:2;163 12670 3 101M HI:i:1;83 12903 3 101M HI:i:1;339 12903 3 101M HI:i:2;" \
  "$(px samtools view $B | awk '$1 == "SRR6357070.14517941" { printf "%s %s %s %s %s;", $2, $4, $5, $6, $13 }')"
h "5. what a region returns: the first record for I:164478"
px samtools view $B I:164478-164478 | awk 'NR <= 1' | cut -f 1-6

# --- Section 6 ---------------------------------------------------------------------
h "6. SAM, gzip, CRAM"
cp data/ref/genome.fa ch16/genome.fa && chmod u+w ch16/genome.fa && px samtools faidx ch16/genome.fa
px samtools view -h --no-PG -o ch16/SRR6357070.sam $B
px samtools view -h --no-PG $B | gzip > ch16/SRR6357070.sam.gz
px samtools view -C -T ch16/genome.fa -o ch16/SRR6357070.cram $B
px samtools index ch16/SRR6357070.cram
ls -l data/raw/SRR6357070_?.fastq.gz ch16/SRR6357070.sam ch16/SRR6357070.sam.gz $B $B.bai ch16/SRR6357070.cram ch16/SRR6357070.cram.crai | awk '{ print $5, $9 }'
for f in ch16/SRR6357070.sam $B ch16/SRR6357070.cram; do
  expect "records in $f" 103232 "$(px samtools view -c "$f")"
  printf '%s  ' "$f"; head -c 4 "$f" | xxd -p
done
file ch16/SRR6357070.sam $B ch16/SRR6357070.cram || true
h "6. index a plain .sam.gz"
status 1 px samtools index ch16/SRR6357070.sam.gz
h "6. CRAM header"
px samtools view --no-PG -H ch16/SRR6357070.cram | grep '^@SQ' | tr '\t' '\n'
h "6. samtools dict: the same M5"
px samtools dict data/ref/genome.fa | cut -f 1-4
expect "M5 dict = CRAM" "$(px samtools view --no-PG -H ch16/SRR6357070.cram | grep -o 'M5:[0-9a-f]*')" \
  "$(px samtools dict data/ref/genome.fa | grep -o 'M5:[0-9a-f]*')"
h "6. decoded CRAM vs BAM, first record"
px samtools view $B | awk 'NR <= 1' | cut -f 12-
px samtools view ch16/SRR6357070.cram | awk 'NR <= 1' | cut -f 12-
expect "11 fields same" "$(px samtools view $B | cut -f 1-11 | md5sum)" "$(px samtools view ch16/SRR6357070.cram | cut -f 1-11 | md5sum)"

# --- Section 7 ---------------------------------------------------------------------
cp $B ch16/noindex.bam && command rm -f ch16/noindex.bam.bai ch16/noindex.bam.csi
h "7. idxstats"
px samtools idxstats $B
expect "idxstats" "I 230218 86950 0;* 0 0 16282;" "$(px samtools idxstats $B | awk '{ printf "%s %s %s %s;", $1, $2, $3, $4 }')"
expect "idxstats without index" "I 230218 86950 0;* 0 0 16282;" "$(px samtools idxstats ch16/noindex.bam 2>/dev/null | awk '{ printf "%s %s %s %s;", $1, $2, $3, $4 }')"
h "7. view | head"
px samtools view $B | awk 'NR <= 2' | cut -f 1-6

# --- Section 8 ---------------------------------------------------------------------
h "8. region"
expect "region" 13267 "$(px samtools view -c $B I:164000-165000)"
h "8. name-sorted copy"
px samtools sort -n -o ch16/byname.bam $B
px samtools view --no-PG -H ch16/byname.bam | head -n 1
status 1 px samtools index ch16/byname.bam
h "8. sorted BAM without its index"
status 1 px samtools view -c ch16/noindex.bam I:164000-165000

# --- Section 9 ---------------------------------------------------------------------
h "9a. truncated"
head -c 2000000 $B > ch16/trunc.bam
status 16 px samtools quickcheck -v ch16/trunc.bam
status 1 px samtools view -c ch16/trunc.bam
h "9b. damage inside"
cp $B ch16/damaged.bam
printf 'XXXXXXXX' | dd of=ch16/damaged.bam bs=1 seek=1800000 conv=notrunc 2>/dev/null
status 0 px samtools quickcheck -v ch16/damaged.bam
status 1 px samtools view -c ch16/damaged.bam
h "9c. an index an hour older than its BAM"
cp $B ch16/stale.bam && cp $B.bai ch16/stale.bam.bai && touch -d '1 hour ago' ch16/stale.bam.bai
says "The index file is older than the data file" px samtools view -c ch16/stale.bam I:164000-165000
expect "stale count" 13267 "$(px samtools view -c ch16/stale.bam I:164000-165000 2>/dev/null)"
h "9c. a recompressed BAM with the old index, newer"
px samtools view --no-PG -O bam,level=1 -o ch16/recomp.bam $B
cp $B.bai ch16/recomp.bam.bai && touch ch16/recomp.bam.bai
expect "recompressed records" 103232 "$(px samtools view -c ch16/recomp.bam)"
status 0 px samtools quickcheck ch16/recomp.bam
status 1 px samtools view -c ch16/recomp.bam I:164000-165000
px samtools index ch16/recomp.bam
expect "re-indexed" 13267 "$(px samtools view -c ch16/recomp.bam I:164000-165000)"
h "9d. wrong chromosome name, and an empty region"
says "invalid region or unknown reference" px samtools view -c $B chrI:164000-165000
status 0 px samtools view -c $B chrI:164000-165000
expect "empty region" 0 "$(px samtools view -c $B I:1-1000 2>&1)"
status 0 px samtools view -c $B I:1-1000
h "9e. CRAM without its reference, and with a wrong one"
mkdir -p ch16/no-refs
(
  trap 'mv ch16/genome.fa.away ch16/genome.fa; mv ch16/genome.fa.fai.away ch16/genome.fa.fai' EXIT
  mv ch16/genome.fa ch16/genome.fa.away && mv ch16/genome.fa.fai ch16/genome.fa.fai.away
  export REF_PATH="$PWD/ch16/no-refs/%s" REF_CACHE="$PWD/ch16/no-refs/%s"
  says "Unable to fetch reference" px samtools view -o /dev/null ch16/SRR6357070.cram
  status 1 px samtools view -o /dev/null ch16/SRR6357070.cram
  expect "CRAM count without reference" 103232 "$(px samtools view -c ch16/SRR6357070.cram 2>/dev/null)"
)
[[ -f ch16/genome.fa && -f ch16/genome.fa.fai ]] && echo "ok  reference moved back"
status 0 px samtools view -T ch16/genome.fa -o /dev/null ch16/SRR6357070.cram
command rm -f ch16/wrong.fa ch16/wrong.fa.fai   # as a reader who starts here
awk 'NR == 100 { $0 = (substr($0, 1, 1) == "A" ? "C" : "A") substr($0, 2) } { print }' ch16/genome.fa > ch16/wrong.fa
says "MD5 checksum reference mismatch" px samtools view -T ch16/wrong.fa -o /dev/null ch16/SRR6357070.cram
status 1 px samtools view -T ch16/wrong.fa -o /dev/null ch16/SRR6357070.cram
h "9f. nf-core's WT_REP1.sorted.bam"
[[ -f ch16/WT_REP1.sorted.bam ]] || curl -fsSL -o ch16/WT_REP1.sorted.bam "$TESTDATA/testdata/GSE110004/WT_REP1.sorted.bam"
expect "nf-core BAM sha256" 9d17fefdd5e1b4e3af57636941cfe198037d6b26db7756efa285522e8810e25f "$(shasum -a 256 ch16/WT_REP1.sorted.bam | cut -c1-64)"
md5sum ch16/WT_REP1.sorted.bam
px samtools view --no-PG -H ch16/WT_REP1.sorted.bam
expect "nf-core STAR input: one pair named after the sample" 1 "$(px samtools view --no-PG -H ch16/WT_REP1.sorted.bam | grep -c 'readFilesIn input1/WT_REP1_trimmed_1_val_1.fq.gz   input2/WT_REP1_trimmed_2_val_2.fq.gz')"
expect "nf-core samtools cat: one input" "CL:samtools cat WT_REP1.Aligned.out.bam" "$(px samtools view --no-PG -H ch16/WT_REP1.sorted.bam | grep -o 'CL:samtools cat.*')"
px samtools index ch16/WT_REP1.sorted.bam
px samtools idxstats ch16/WT_REP1.sorted.bam
px samtools flagstat ch16/WT_REP1.sorted.bam
says "Enabling embed_ref=2" px samtools view -C -T data/ref/genome.fa -o ch16/nfcore.cram ch16/WT_REP1.sorted.bam
status 0 px samtools view -C -T data/ref/genome.fa -o ch16/nfcore.cram ch16/WT_REP1.sorted.bam

# --- Section 11 -------------------------------------------------------------------
h "11. sort's temporary files go beside the output unless -T"
mkdir -p ch16/sorttest
TMPDIR=$W/elsewhere; mkdir -p "$TMPDIR"; export TMPDIR
( px samtools sort -m 1M -o ch16/sorttest/out.bam ch16/byname.bam ) &
pid=$!; seen=0
while kill -0 "$pid" 2>/dev/null; do
  n=$(find ch16/sorttest -name 'out.bam.tmp.*' | wc -l)
  [[ $n -gt $seen ]] && seen=$n
done
wait "$pid"
echo "temporary files seen beside the output: $seen; in TMPDIR: $(find "$TMPDIR" -type f | wc -l)"
unset TMPDIR

# --- The CIGAR toy -------------------------------------------------------------------
h "toy: five reads on a 30-base reference"
cat > ch16/toy.sam <<'SAM'
@HD	VN:1.6	SO:coordinate
@SQ	SN:toy	LN:30
m	0	toy	3	60	10M	*	0	0	GTACCTTGGA	*
i	0	toy	5	60	4M2I4M	*	0	0	ACCAGGTGGA	*
d	0	toy	7	60	4M2D4M	*	0	0	CATGCTTC	*
n	0	toy	9	60	3M12N3M	*	0	0	TGGATT	*
s	0	toy	12	60	3S7M	*	0	0	TTTACTTCAG	*
SAM
printf '>toy\nACGTACCATGGACTTCAGGTACCATTGCAA\n' > ch16/toy.fa
px samtools faidx ch16/toy.fa
expect "toy records" 5 "$(px samtools view -c ch16/toy.sam)"
px samtools calmd ch16/toy.sam ch16/toy.fa 2>/dev/null | grep -v '^@' | cut -f 1,4,6,10,12-

# --- Exercise 3 -----------------------------------------------------------------------
h "exercise 3: bgzip a sorted SAM"
px bgzip -c ch16/SRR6357070.sam > ch16/SRR6357070.sam.bgz
status 0 px samtools index ch16/SRR6357070.sam.bgz
ls ch16/SRR6357070.sam.bgz.* 2>/dev/null || true
expect "bgzip region" 13267 "$(px samtools view -c ch16/SRR6357070.sam.bgz I:164000-165000)"

# --- Section 10 -----------------------------------------------------------------------
h "10. R (Rsamtools)"
px Rscript --vanilla "$BOOK/scripts/ch16_values.R"
h "10. Python (pysam)"
px python "$BOOK/scripts/ch16_values.py"
h done
h "10. pysam pitfall: two iterators on one open file"
cd "$P" && px python -c '
import pysam
with pysam.AlignmentFile("results/align/SRR6357070.sorted.bam", "rb") as bam:
    first = next(bam.fetch("I", 163999, 165000))
    print(sum(1 for a in bam.fetch(until_eof=True)
              if not (a.is_unmapped or a.is_secondary or a.is_supplementary)))'
