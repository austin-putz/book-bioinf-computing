#!/usr/bin/env bash
# ch17_values.sh -------------------------------------------------------------
# Rebuilds every value Chapter 17 (intervals, annotation, and variants)
# shows: one gene in three files; the toy and YAL069W coordinates; GTF
# lines, feature counts, CDC19's stop codon, PAU8's start codon, TFC3's
# exons; the fixture's GFF3 and BED (downloaded, MD5 checked); the
# transcript BED; bedtools intersect, merge, complement, getfasta, and
# mismatched names; the toy VCF and a real one called from Chapter 16's
# BAM; normalization; plain gzip vs BGZF, unsorted and stale indexes;
# the supplied src/09_check_annotation.sh and its breakages; the
# exercises' answers. Then runs scripts/ch17_values.R and
# scripts/ch17_values.py (the R | Python tabs).
# Selected values, exit statuses, and key words of quoted messages are
# checked with expect(), status() and says() (the "ok" lines): the script
# stops at the first one that differs. Other output is only printed, to
# compare with the chapter by eye.
#
#   bash scripts/ch17_values.sh [workdir]      (from the book repo)
#
# In [workdir] (default: a new temporary folder) it builds a stand-in
# home as Chapter 16 leaves it: ~/bioinf-computing with the SRR6357070
# pair from the pinned test data, the stand-in shared reference
# (genome.fa.gz, genes.gtf.gz, genome.fa and its .fai, the STAR index),
# linked as data/ref, and results/align/ made by Chapter 16's
# src/08_align.sh. Commands run with the repository's environment
# (setup/pixi.toml).
#
# Run 2026-12-14 on osx-64, and on linux-64 (Nova, Ceres, Ubuntu 26.04):
# samtools, bgzip, tabix, bcftools 1.24 (HTSlib 1.24), bedtools 2.31.1,
# pixi 0.84.2. Revised after the chapter review and run again 2026-12-15
# on osx-64 only.
# Inputs and checksums: data/README.md. Code: MIT (LICENSE-CODE).
set -euo pipefail
BOOK=$(cd "$(dirname "$0")/.." && pwd)
W=${1:-$(mktemp -d)}
TESTDATA="https://raw.githubusercontent.com/nf-core/test-datasets/9dd6d014f560e182047992834a8d267214fbccd1"
# The book environment, activated once (pixi run before every command
# took seconds each); px marks the commands the chapter runs with pixi run
set +u   # its activation scripts read unset variables
eval "$(pixi shell-hook --manifest-path "$BOOK/setup/pixi.toml")"
set -u
px() { "$@"; }
h() { printf '\n=== %s\n' "$*"; }
status() {   # expected-status command...: show the output and the status; check it
  local want=$1 got=0; shift
  "$@" || got=$?
  echo "status $got"
  expect "status of ${*: -1}" "$want" "$got"
}
says() {   # expected-status fragment command...: show the output (stdout and stderr); check both
  local want=$1 frag=$2 out got=0; shift 2
  out=$("$@" 2>&1) || got=$?
  printf '%s\n' "$out"
  [[ $got == "$want" ]] || { echo "MISMATCH status with '$frag': expected $want, got $got" >&2; exit 1; }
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
seq_of() { px samtools faidx "$@" | tail -n +2 | tr -d '\n'; }   # fasta region...: bases only

# --- The stand-in home, as Chapter 16 leaves it ------------------------------------
P="$W/bioinf-computing"; S="$W/bioinf-computing-shared/references/yeast_R64-1-1_test"
mkdir -p "$P/data/raw" "$P/results" "$P/src" "$P/ch17" "$S"
[[ -w $S ]] || chmod u+w "$S"
fetch "$TESTDATA/testdata/GSE110004/SRR6357070_1.fastq.gz" "$P/data/raw/SRR6357070_1.fastq.gz" d19f3c7a8b4016fa641458257b99a1a1
fetch "$TESTDATA/testdata/GSE110004/SRR6357070_2.fastq.gz" "$P/data/raw/SRR6357070_2.fastq.gz" d126cc66ed169f69af2c07da0dd73e02
fetch "$TESTDATA/reference/genome.fa.gz" "$S/genome.fa.gz" 4222a07bf01b12782245e0ff774459fe
fetch "$TESTDATA/reference/genes.gtf.gz" "$S/genes.gtf.gz" 504334f6741ee771c665ae845429087f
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
cp -f "$BOOK/setup/snapshots/ch16/src/08_align.sh" "$P/src/"
cp -f "$BOOK/setup/snapshots/ch17/src/09_check_annotation.sh" "$P/src/"
cp -f "$BOOK/setup/pixi.toml" "$P/"   # the scripts want a project folder
[[ -e $P/data/ref ]] || ln -s "$S" "$P/data/ref"
chmod a-w "$S"/genome.fa* "$S"/genes.gtf.gz "$S" "$P"/data/raw/* 2>/dev/null || true
cd "$P"
B=results/align/SRR6357070.sorted.bam
[[ -f $B ]] || px bash src/08_align.sh > /dev/null
expect "primary mapped (Chapter 16)" 83718 "$(px samtools view -c -F 0x904 $B)"

# --- Section 1 ------------------------------------------------------------------------
h "1. one gene in three files"
gzip -dc data/ref/genes.gtf.gz | grep 'gene_name "CDC19"' | cut -f 1-5,7
expect "CDC19 lines" 5 "$(gzip -dc data/ref/genes.gtf.gz | grep -c 'gene_name "CDC19"')"
px samtools faidx data/ref/genome.fa I:71786-71788
expect "CDC19 start codon" ATG "$(seq_of data/ref/genome.fa I:71786-71788)"
expect "records in CDC19" 11093 "$(px samtools view -c $B I:71786-73288)"
echo 11093

# --- Section 2 ------------------------------------------------------------------------
h "2. the toy"
printf '>toy\nACGTACGTAC\n' > ch17/toy.fa
px samtools faidx ch17/toy.fa
px samtools faidx ch17/toy.fa toy:3-5
expect "toy 3-5" GTA "$(seq_of ch17/toy.fa toy:3-5)"
printf 'toy\t2\t5\n' > ch17/toy.bed
px bedtools getfasta -fi ch17/toy.fa -bed ch17/toy.bed
expect "BED toy 2 5" ">toy:2-5 GTA" "$(px bedtools getfasta -fi ch17/toy.fa -bed ch17/toy.bed | paste -s -d ' ' -)"
printf 'toy\t3\t5\n' > ch17/toy35.bed
expect "BED toy 3 5" TA "$(px bedtools getfasta -fi ch17/toy.fa -bed ch17/toy35.bed | tail -n 1)"
h "2. YAL069W's start codon"
px samtools faidx data/ref/genome.fa I:335-337
expect "GTF 335-337" ATG "$(seq_of data/ref/genome.fa I:335-337)"
printf 'I\t334\t337\n' > ch17/start.bed
printf 'I\t335\t337\n' > ch17/start_copied.bed
printf 'I\t335\t338\n' > ch17/start_shifted.bed
for f in start start_copied start_shifted; do px bedtools getfasta -fi data/ref/genome.fa -bed ch17/$f.bed; done
expect "BED 334 337" ATG "$(px bedtools getfasta -fi data/ref/genome.fa -bed ch17/start.bed | tail -n 1)"
expect "BED 335 337 (start copied)" TG "$(px bedtools getfasta -fi data/ref/genome.fa -bed ch17/start_copied.bed | tail -n 1)"
expect "BED 335 338 (both shifted)" TGA "$(px bedtools getfasta -fi data/ref/genome.fa -bed ch17/start_shifted.bed | tail -n 1)"
h "2. tabix converts a region string for a BED"
rm -f ch17/one.bed.gz.tbi
printf 'I\t100\t200\n' | px bgzip > ch17/one.bed.gz
px tabix -p bed ch17/one.bed.gz
expect "I:101-101 finds BED 100 200" "$(printf 'I\t100\t200')" "$(px tabix ch17/one.bed.gz I:101-101)"
expect "I:100-100 does not" "" "$(px tabix ch17/one.bed.gz I:100-100)"

# --- Section 3 ------------------------------------------------------------------------
h "3. CDC19's exon line"
gzip -dc data/ref/genes.gtf.gz | grep 'gene_name "CDC19"' | awk -F'\t' '$3 == "exon"'
h "3. feature counts"
gzip -dc data/ref/genes.gtf.gz | cut -f 3 | sort | uniq -c
expect "features" "118 CDS 129 exon 115 start_codon 114 stop_codon 124 transcript" \
  "$(gzip -dc data/ref/genes.gtf.gz | cut -f 3 | sort | uniq -c | awk '{ printf "%s%s %s", (NR > 1 ? " " : ""), $1, $2 }')"
h "3. CDC19's CDS end and stop codon; PAU8's start codon"
px samtools faidx data/ref/genome.fa I:73286-73288
expect "CDC19 stop" TAA "$(seq_of data/ref/genome.fa I:73286-73288)"
gzip -dc data/ref/genes.gtf.gz | grep 'gene_name "PAU8"' | awk -F'\t' '$3 == "start_codon"' | cut -f 1-5,7
px samtools faidx data/ref/genome.fa I:2167-2169
px samtools faidx -i data/ref/genome.fa I:2167-2169
expect "PAU8 +" CAT "$(seq_of data/ref/genome.fa I:2167-2169)"
expect "PAU8 -i" ATG "$(seq_of -i data/ref/genome.fa I:2167-2169)"
h "3. TFC3"
gzip -dc data/ref/genes.gtf.gz | grep 'gene_name "TFC3"' | awk -F'\t' '$3 == "transcript" || $3 == "exon"' | cut -f 1,3-5,7
awk_tfc3=$(gzip -dc data/ref/genes.gtf.gz | awk -F'\t' '
  /gene_name "TFC3"/ && $3 == "transcript" { span = $5 - $4 + 1 }
  /gene_name "TFC3"/ && $3 == "exon" { spliced += $5 - $4 + 1 }
  END { print "span", span, "spliced", spliced }')
echo "$awk_tfc3"
expect "TFC3" "span 3573 spliced 3483" "$awk_tfc3"
h "3. two-exon transcripts"
two=$(gzip -dc data/ref/genes.gtf.gz | awk -F'\t' '$3 == "exon" { match($9, /transcript_id "[^"]+"/); n[substr($9, RSTART + 15, RLENGTH - 16)]++ }
  END { for (t in n) if (n[t] == 2) print t }' | LC_ALL=C sort | paste -s -d ' ' -)
echo "$two"
expect "two-exon transcripts" 5 "$(wc -w <<<"$two")"
h "3. GFF3"
fetch "$TESTDATA/reference/genes.gff.gz" ch17/genes.gff.gz d673b6276a02a6c425def5555e5f271a
md5sum ch17/genes.gff.gz
gzip -dc ch17/genes.gff.gz | sed -n '1,5p'
gzip -dc ch17/genes.gff.gz | grep 'Parent=YAL038W' | cut -f 1-8
gzip -dc ch17/genes.gff.gz | grep 'Parent=YAL038W' | awk -F'\t' '$3 == "exon" { print $9 }'
gzip -dc ch17/genes.gff.gz | grep -v '^#' | cut -f 3 | sort | uniq -c
expect "GFF3 self-parented transcripts" 124 "$(gzip -dc ch17/genes.gff.gz | awk -F'\t' '$3 == "transcript" { id = ""; par = ""; k = split($9, a, ";"); for (i = 1; i <= k; i++) { if (a[i] ~ /^ID=/) id = substr(a[i], 4); if (a[i] ~ /^Parent=/) par = substr(a[i], 8) }; if (id != "" && id == par) n++ } END { print n }')"
expect "GFF3 CDC19 CDS end" 73288 "$(gzip -dc ch17/genes.gff.gz | awk -F'\t' '$3 == "CDS" && /Parent=YAL038W/ { print $5 }')"
h "3. GFF3 toy"
{
  printf '##gff-version 3\n'
  printf 'I\tbook\tgene\t1000\t2000\t.\t+\t.\tID=gene1;Name=toyA\n'
  printf 'I\tbook\tmRNA\t1000\t2000\t.\t+\t.\tID=mRNA1;Parent=gene1\n'
  printf 'I\tbook\texon\t1000\t1200\t.\t+\t.\tID=exon1;Parent=mRNA1\n'
  printf 'I\tbook\texon\t1800\t2000\t.\t+\t.\tID=exon2;Parent=mRNA1\n'
} > ch17/toy.gff3
cat ch17/toy.gff3
md5sum ch17/toy.gff3

# --- Section 4 ------------------------------------------------------------------------
h "4. the fixture's BED"
fetch "$TESTDATA/reference/ngscheckmate.bed" ch17/ngscheckmate.bed 36446763bb683a429771a297cf0c1a59
md5sum ch17/ngscheckmate.bed
cat ch17/ngscheckmate.bed
h "4. mixed field counts"
printf 'I\t10\t20\nI\t30\t40\tx\n' > ch17/mixed.bed
says 1 "Differing number of BED fields encountered at line: 2" px bedtools sort -i ch17/mixed.bed
says 1 "wrong number of fields" px bedtools merge -i ch17/mixed.bed
h "4. GTF to BED"
gzip -dc data/ref/genes.gtf.gz |
  awk -F'\t' 'BEGIN { OFS = "\t" }
    $3 == "transcript" { match($9, /transcript_id "[^"]+"/)
      print $1, $4 - 1, $5, substr($9, RSTART + 15, RLENGTH - 16), 0, $7 }' |
  LC_ALL=C sort -k1,1 -k2,2n > ch17/transcripts.bed
wc -l ch17/transcripts.bed
head -n 3 ch17/transcripts.bed
expect "BED lines" 124 "$(wc -l < ch17/transcripts.bed)"
expect "first BED line" "$(printf 'I\t334\t649\tYAL069W\t0\t+')" "$(head -n 1 ch17/transcripts.bed)"
h "4. sorted as text"
LC_ALL=C sort -k1,1 -k2,2 ch17/transcripts.bed | sed -n '1,3p'
h "4. same answer two ways"
awk -F'\t' '$4 == "YAL038W"' ch17/transcripts.bed > ch17/cdc19.bed
expect "grep -w also takes YAL038W-A" 2 "$(printf 'YAL038W\nYAL038W-A\n' | grep -c -w YAL038W)"
cat ch17/cdc19.bed
px samtools view -c -L ch17/cdc19.bed $B
expect "-L cdc19" 11093 "$(px samtools view -c -L ch17/cdc19.bed $B)"
printf 'I\t71786\t73288\n' > ch17/cdc19_copied.bed
expect "-L start copied" 11093 "$(px samtools view -c -L ch17/cdc19_copied.bed $B)"

# --- Section 5 ------------------------------------------------------------------------
h "5. intersect with the whole GTF"
px bedtools intersect -a ch17/ngscheckmate.bed -b data/ref/genes.gtf.gz -wa -wb | cut -f 1-3,9-11 | sed -n '1,3p'
expect "-wa -wb lines" 15 "$(px bedtools intersect -a ch17/ngscheckmate.bed -b data/ref/genes.gtf.gz -wa -wb | wc -l)"
expect "features" "5 CDS 5 exon 5 transcript" "$(px bedtools intersect -a ch17/ngscheckmate.bed -b data/ref/genes.gtf.gz -wa -wb | cut -f 9 | sort | uniq -c | awk '{ printf "%s%s %s", (NR > 1 ? " " : ""), $1, $2 }')"
px bedtools intersect -a ch17/ngscheckmate.bed -b data/ref/genes.gtf.gz -u
expect "-u" 5 "$(px bedtools intersect -a ch17/ngscheckmate.bed -b data/ref/genes.gtf.gz -u | wc -l)"
h "5. intersect with transcripts"
px bedtools intersect -a ch17/ngscheckmate.bed -b ch17/transcripts.bed -wa -wb
expect "transcript intersect" "5 YAL038W" "$(px bedtools intersect -a ch17/ngscheckmate.bed -b ch17/transcripts.bed -wa -wb | cut -f 10 | uniq -c | awk '{ print $1, $2 }')"
h "5. merge"
px bedtools merge -i ch17/transcripts.bed > ch17/merged.bed
wc -l < ch17/merged.bed
awk '{ bp += $3 - $2 } END { print bp }' ch17/merged.bed
expect "merged" "105 145831" "$(wc -l < ch17/merged.bed) $(awk '{ bp += $3 - $2 } END { print bp }' ch17/merged.bed)"
printf 'I\t10\t20\nI\t20\t30\n' > ch17/touch.bed
px bedtools merge -i ch17/touch.bed
expect "touching merge" "$(printf 'I\t10\t30')" "$(px bedtools merge -i ch17/touch.bed)"
expect "overlapping pairs (each counted once)" 19 "$(px bedtools intersect -a ch17/transcripts.bed -b ch17/transcripts.bed -wa -wb | awk '$4 < $10' | wc -l)"
h "5. complement"
cut -f 1,2 data/ref/genome.fa.fai > ch17/genome.txt
cat ch17/genome.txt
px bedtools complement -i ch17/transcripts.bed -g ch17/genome.txt > ch17/outside.bed
wc -l < ch17/outside.bed
awk '{ bp += $3 - $2 } END { print bp }' ch17/outside.bed
expect "outside" "106 84387" "$(wc -l < ch17/outside.bed) $(awk '{ bp += $3 - $2 } END { print bp }' ch17/outside.bed)"
expect "inside + outside" 230218 $((145831 + 84387))
h "5. getfasta, strand"
printf 'I\t2166\t2169\tPAU8_start\t0\t-\n' > ch17/pau8.bed
px bedtools getfasta -fi data/ref/genome.fa -bed ch17/pau8.bed -name
px bedtools getfasta -fi data/ref/genome.fa -bed ch17/pau8.bed -name -s
expect "PAU8 -s" ATG "$(px bedtools getfasta -fi data/ref/genome.fa -bed ch17/pau8.bed -name -s | tail -n 1)"
h "5. names that do not match"
printf 'chrI\t71839\t71841\n' > ch17/chr.bed
status 0 px bedtools intersect -a ch17/chr.bed -b data/ref/genes.gtf.gz
expect "chr overlaps" 0 "$(px bedtools intersect -a ch17/chr.bed -b data/ref/genes.gtf.gz 2>/dev/null | wc -l)"
says 0 "inconsistent naming convention" px bedtools intersect -a ch17/chr.bed -b data/ref/genes.gtf.gz

# --- Section 6 ------------------------------------------------------------------------
h "6. the toy VCF"
{
  printf '##fileformat=VCFv4.2\n'
  printf '##contig=<ID=I,length=230218>\n'
  printf '##FILTER=<ID=LowQual,Description="Quality below 30">\n'
  printf '##INFO=<ID=DP,Number=1,Type=Integer,Description="Read depth">\n'
  printf '##FORMAT=<ID=GT,Number=1,Type=String,Description="Genotype">\n'
  printf '#CHROM\tPOS\tID\tREF\tALT\tQUAL\tFILTER\tINFO\tFORMAT\tA\tB\n'
  printf 'I\t335\t.\tA\tG\t50\tPASS\tDP=31\tGT\t0/1\t1/1\n'
  printf 'I\t1309\t.\tCA\tC\t40\tPASS\tDP=20\tGT\t0/1\t0/0\n'
  printf 'I\t71841\t.\tG\tGT\t35\tPASS\tDP=25\tGT\t1/1\t./.\n'
  printf 'I\t71842\t.\tA\tT,G\t20\tLowQual\tDP=9\tGT\t1/2\t0/1\n'
} > ch17/toy.vcf
md5sum ch17/toy.vcf
px bcftools norm -c e -f data/ref/genome.fa ch17/toy.vcf -o /dev/null
status 0 px bcftools norm -c e -f data/ref/genome.fa ch17/toy.vcf -o /dev/null
px bcftools stats ch17/toy.vcf | grep '^SN'
expect "toy stats" "4 2 2 1" "$(px bcftools stats ch17/toy.vcf | awk -F'\t' '$1 == "SN" && $3 ~ /^number of (records|SNPs|indels|multiallelic sites):/ { printf "%s%s", (n++ ? " " : ""), $4 }')"
expect "toy 1309 REF span" CA "$(seq_of data/ref/genome.fa I:1309-1310)"
expect "toy 71841" G "$(seq_of data/ref/genome.fa I:71841-71841)"
expect "toy 71842" A "$(seq_of data/ref/genome.fa I:71842-71842)"
h "6. undefined FILTER and a wrong REF (exercise 5's bad.vcf)"
grep -v '^##FILTER' ch17/toy.vcf | awk 'BEGIN { FS = OFS = "\t" } $2 == 71841 { $4 = "A"; $5 = "AT" } { print }' > ch17/bad.vcf
md5sum ch17/bad.vcf
says 0 "FILTER 'LowQual' at I:71842 is not defined in the header" px bcftools view -H ch17/bad.vcf
says 255 "Reference allele mismatch at I:71841 .. REF_SEQ:'G' vs VCF:'A'" px bcftools norm -c e -f data/ref/genome.fa ch17/bad.vcf -o /dev/null
status 255 px bcftools norm -c e -f data/ref/genome.fa ch17/bad.vcf -o /dev/null 2>/dev/null
h "6. the real VCF"
rm -f ch17/calls.vcf.gz.tbi ch17/calls.vcf.gz.csi
px bcftools mpileup -f data/ref/genome.fa -a AD,DP $B 2> ch17/mpileup.log |
  px bcftools call -mv -Oz -o ch17/calls.vcf.gz 2> ch17/call.log
cat ch17/mpileup.log ch17/call.log
says 0 "assuming all sites are diploid" cat ch17/call.log
says 0 "maximum number of reads per input file set to -d 250" cat ch17/mpileup.log
h "6. header"
px bcftools view -h ch17/calls.vcf.gz 2>&1 | grep -E '^##(contig|reference)|^#CHROM|MQ'
px bcftools view -h ch17/calls.vcf.gz 2>/dev/null | wc -l
says 0 "MQ should be declared as Type=Float" px bcftools view -h ch17/calls.vcf.gz
h "6. records"
expect "records" 239 "$(px bcftools view -H ch17/calls.vcf.gz 2>/dev/null | wc -l)"
expect "SNPs" 235 "$(px bcftools view -H -v snps ch17/calls.vcf.gz 2>/dev/null | wc -l)"
expect "indels" 4 "$(px bcftools view -H -v indels ch17/calls.vcf.gz 2>/dev/null | wc -l)"
px bcftools query -f '%CHROM\t%POS\t%REF\t%ALT\t%QUAL[\t%GT]\n' ch17/calls.vcf.gz 2>/dev/null | sed -n '1,3p'
px bcftools view -v indels ch17/calls.vcf.gz 2>/dev/null |
  px bcftools query -f '%CHROM\t%POS\t%REF\t%ALT\t%INFO/DP[\t%GT\t%DP]\n' 2>/dev/null
expect "164036" "$(printf 'I\t164036\tATTT\tATT\t145\t1/1\t142')" \
  "$(px bcftools view -v indels ch17/calls.vcf.gz 2>/dev/null | px bcftools query -f '%CHROM\t%POS\t%REF\t%ALT\t%INFO/DP[\t%GT\t%DP]\n' 2>/dev/null | grep 164036)"
expect "164036 REF" ATTT "$(seq_of data/ref/genome.fa I:164036-164039)"
expect "164036..164040" ATTTG "$(seq_of data/ref/genome.fa I:164036-164040)"
h "6. one variant, two spellings"
{
  printf '##fileformat=VCFv4.2\n'
  printf '##contig=<ID=I,length=230218>\n'
  printf '#CHROM\tPOS\tID\tREF\tALT\tQUAL\tFILTER\tINFO\n'
  printf 'I\t228855\tstart\tCAAAAA\tCAAAA\t.\t.\t.\n'
  printf 'I\t228859\tend\tAA\tA\t.\t.\t.\n'
} > ch17/norm.vcf
px samtools faidx data/ref/genome.fa I:228850-228865
px bcftools norm -f data/ref/genome.fa ch17/norm.vcf | grep -v '^##'
says 0 "2/0/0/2/0" px bcftools norm -f data/ref/genome.fa ch17/norm.vcf -o /dev/null
expect "normalized" "228855 CA C;228855 CA C;" "$(px bcftools norm -f data/ref/genome.fa ch17/norm.vcf 2>/dev/null | grep -v '^#' | awk '{ printf "%s %s %s;", $2, $4, $5 }')"
h "6. pysam without an index"
says 0 "Could not retrieve index file for 'ch17/calls.vcf.gz'" px python -c '
import pysam
with pysam.VariantFile("ch17/calls.vcf.gz") as vcf:
    print(sum(1 for r in vcf))'

# --- Section 7 ------------------------------------------------------------------------
# tabix and bgzip ask before overwriting; a rerun starts without them
rm -f ch17/*.tbi ch17/*.csi ch17/genes.gtf.bgz ch17/genes.sorted.gtf.gz ch17/plain.bed.gz \
  ch17/unsorted.bed.gz ch17/stale.bed.gz ch17/aged.bed.gz
h "7. plain gzip"
gzip -c ch17/transcripts.bed > ch17/plain.bed.gz
status 1 px tabix -p bed ch17/plain.bed.gz
says 1 "is not BGZF" px tabix -p bed ch17/plain.bed.gz
h "7. bgzip and tabix"
rm -f ch17/transcripts.bed.gz ch17/transcripts.bed.gz.tbi
px bgzip -k ch17/transcripts.bed
px tabix -p bed ch17/transcripts.bed.gz
ls ch17/transcripts.bed*
px tabix ch17/transcripts.bed.gz I:71786-71786
expect "tabix 71786" "$(printf 'I\t71785\t73288\tYAL038W\t0\t+')" "$(px tabix ch17/transcripts.bed.gz I:71786-71786)"
expect "tabix 71785" "" "$(px tabix ch17/transcripts.bed.gz I:71785-71785)"
expect "tabix 73288" "YAL038W YAL037C-B" "$(px tabix ch17/transcripts.bed.gz I:73288-73288 | cut -f 4 | paste -s -d ' ' -)"
expect "tabix 73289" "YAL037C-B" "$(px tabix ch17/transcripts.bed.gz I:73289-73289 | cut -f 4 | paste -s -d ' ' -)"
h "7. still gzip; htsfile"
gzip -t ch17/transcripts.bed.gz && echo "gzip -t: ok"
gzip -dc ch17/transcripts.bed.gz | sed -n '1,1p'
px htsfile ch17/plain.bed.gz ch17/transcripts.bed.gz ch17/calls.vcf.gz
expect "htsfile" "BED gzip-compressed genomic region data;BED BGZF-compressed genomic region data;VCF version 4.2 BGZF-compressed variant calling data;" \
  "$(px htsfile ch17/plain.bed.gz ch17/transcripts.bed.gz ch17/calls.vcf.gz | cut -f 2 | tr '\n' ';')"
h "7. the GTF, sorted and bgzipped"
gzip -dc data/ref/genes.gtf.gz | px bgzip > ch17/genes.gtf.bgz
status 0 px tabix -p gff ch17/genes.gtf.bgz
gzip -dc data/ref/genes.gtf.gz | grep -v '^#' | LC_ALL=C sort -t $'\t' -k1,1 -k4,4n | px bgzip > ch17/genes.sorted.gtf.gz
px tabix -p gff ch17/genes.sorted.gtf.gz
ls -l data/ref/genes.gtf.gz ch17/genes.sorted.gtf.gz | awk '{ print $5, $NF }'
expect "sizes" "10452 11226" "$(wc -c < data/ref/genes.gtf.gz | tr -d ' ') $(wc -c < ch17/genes.sorted.gtf.gz | tr -d ' ')"
px tabix ch17/genes.sorted.gtf.gz I:71786-71786 | cut -f 1-5
h "7. unsorted"
printf 'I\t500\t600\nI\t100\t200\n' | px bgzip > ch17/unsorted.bed.gz
status 1 px tabix -p bed ch17/unsorted.bed.gz
says 1 "Unsorted positions on sequence #1: 501 followed by 101" px tabix -p bed ch17/unsorted.bed.gz
h "7. a stale index: the file rewritten"
printf 'I\t100\t200\ta\nI\t300\t400\tb\nI\t500\t600\tc\n' | px bgzip > ch17/stale.bed.gz
px tabix -p bed ch17/stale.bed.gz
touch -d '1 minute ago' ch17/stale.bed.gz.tbi
printf 'I\t100\t200\ta\nI\t250\t260\tnew\nI\t300\t400\tb\nI\t500\t600\tc\n' | px bgzip > ch17/stale.bed.gz
status 0 px tabix ch17/stale.bed.gz I:301-301
says 0 "The index file is older than the data file" px tabix ch17/stale.bed.gz I:301-301
h "7. a stale index: the file untouched, only its date newer"
printf 'I\t100\t200\ta\nI\t300\t400\tb\nI\t500\t600\tc\n' | px bgzip > ch17/aged.bed.gz
px tabix -p bed ch17/aged.bed.gz
touch -d '+1 minute' ch17/aged.bed.gz 2>/dev/null || touch -d "$(date -d '+1 minute' '+%Y-%m-%d %H:%M:%S')" ch17/aged.bed.gz
says 0 "The index file is older than the data file" px tabix ch17/aged.bed.gz I:301-301
h "7. tabix -f rebuilds"
px tabix -f -p bed ch17/stale.bed.gz
expect "the new line, index rebuilt" "$(printf 'I\t250\t260\tnew')" "$(px tabix ch17/stale.bed.gz I:251-251 2>&1)"
h "7. a position a .tbi cannot hold"
printf 'I\t600000000\t600000100\n' | px bgzip > ch17/long.bed.gz
says 1 "cannot be stored in a tbi index" px tabix -p bed ch17/long.bed.gz
px tabix -C -p bed ch17/long.bed.gz
h "6. which records -r and -t find (toy deletion, POS 1309, REF CA)"
px bgzip -c ch17/toy.vcf > ch17/toy.vcf.gz
px tabix -p vcf ch17/toy.vcf.gz
expect "-r I:1310 finds it" 1309 "$(px bcftools view -H -r I:1310-1310 ch17/toy.vcf.gz | cut -f 2)"
expect "-t I:1310 does not" "" "$(px bcftools view -H -t I:1310-1310 ch17/toy.vcf.gz | cut -f 2)"
h "7. VCF index and region"
px bcftools index -t ch17/calls.vcf.gz 2>/dev/null
ls ch17/calls.vcf.gz*
expect "region records" 9 "$(px bcftools view -H -r I:164000-165000 ch17/calls.vcf.gz 2>/dev/null | wc -l)"

# --- Section 8 ------------------------------------------------------------------------
h "8. the script"
rm -rf results/annotation
px bash src/09_check_annotation.sh
expect "summary" "annotation: 124 transcripts on 1 sequence, all within the genome; 1 line on a sequence not in the genome (not_in_genome), left out" \
  "$(tail -n 1 "$(ls -t logs/09_check_annotation_*.log | sed -n 1p)")"
ls results/annotation
px tabix results/annotation/transcripts.bed.gz I:71786-71786
expect "outcome 71786" "$(printf 'I\t71785\t73288\tYAL038W\t0\t+')" "$(px tabix results/annotation/transcripts.bed.gz I:71786-71786)"
expect "outcome 71785" "" "$(px tabix results/annotation/transcripts.bed.gz I:71785-71785)"
expect "outcome 73288" "YAL038W YAL037C-B" "$(px tabix results/annotation/transcripts.bed.gz I:73288-73288 | cut -f 4 | paste -s -d ' ' -)"
expect "outcome 73289" "YAL037C-B" "$(px tabix results/annotation/transcripts.bed.gz I:73289-73289 | cut -f 4 | paste -s -d ' ' -)"
expect "script BED = section 4's" "$(md5sum < ch17/transcripts.bed)" "$(gzip -dc results/annotation/transcripts.bed.gz | md5sum)"
px shellcheck src/09_check_annotation.sh && echo "shellcheck: clean"
h "8. the breakages"
rm -rf ch17/breaks && mkdir -p ch17/breaks
gzip -dc data/ref/genes.gtf.gz | awk 'BEGIN { FS = OFS = "\t" } NR == 2 { $5 = 230219 } { print }' | gzip > ch17/breaks/past_end.gtf.gz
gzip -dc data/ref/genes.gtf.gz | awk 'BEGIN { FS = OFS = "\t" } NR == 2 { $4 = 649; $5 = 335 } { print }' | gzip > ch17/breaks/start_after_end.gtf.gz
gzip -dc data/ref/genes.gtf.gz | awk 'BEGIN { FS = OFS = "\t" } NR == 2 { print $1, $2, $3, $4, $5, $6, $7, $9; next } { print }' | gzip > ch17/breaks/eight_fields.gtf.gz
gzip -dc data/ref/genes.gtf.gz | awk 'BEGIN { FS = OFS = "\t" } $1 == "I" { $1 = "chrI" } { print }' | gzip > ch17/breaks/chr_names.gtf.gz
cat data/ref/genome.fa.fai data/ref/genome.fa.fai > ch17/breaks/twice.fai
gzip -dc data/ref/genes.gtf.gz | sed -n 2p | cut -f 1-8
breaks() {   # gtf fai: the script's last line and exit status, which must be 1
  local st
  set +e; px bash src/09_check_annotation.sh "$1" "$2" ch17/breaks/out 2>&1 | tail -n 1
  st=${PIPESTATUS[0]}; set -e
  echo "status $st"; expect "status for $1 $2" 1 "$st"
}
for b in past_end start_after_end eight_fields chr_names; do
  breaks ch17/breaks/$b.gtf.gz data/ref/genome.fa.fai
done
breaks data/ref/genes.gtf.gz ch17/breaks/twice.fai
expect "nothing published" "" "$(ls -A ch17/breaks/out)"

# --- Exercises ----------------------------------------------------------------------
h "exercise 1: YAL068W-A"
gzip -dc data/ref/genes.gtf.gz | grep 'gene_id "YAL068W-A"' | awk -F'\t' '$3 == "transcript"' | cut -f 1,4,5,7
expect "ex1 faidx" ATG "$(seq_of data/ref/genome.fa I:538-540)"
printf 'I\t537\t540\n' > ch17/ex1.bed
expect "ex1 getfasta" ATG "$(px bedtools getfasta -fi data/ref/genome.fa -bed ch17/ex1.bed | tail -n 1)"
h "exercise 2: spliced lengths"
gzip -dc data/ref/genes.gtf.gz | awk -F'\t' '
  { match($9, /transcript_id "[^"]+"/); id = substr($9, RSTART + 15, RLENGTH - 16) }
  $3 == "transcript" { span[id] = $5 - $4 + 1 }
  $3 == "exon" { spliced[id] += $5 - $4 + 1; n[id]++ }
  END { for (t in n) if (n[t] == 2) print t, span[t], spliced[t] }' | LC_ALL=C sort
h "exercise 3: exons to BED and back"
gzip -dc data/ref/genes.gtf.gz | awk -F'\t' 'BEGIN { OFS = "\t" } $3 == "exon" { print $1, $4 - 1, $5 }' > ch17/exons.bed
expect "ex3 diff" "" "$(diff <(awk 'BEGIN { OFS = "\t" } { print $1, $2 + 1, $3 }' ch17/exons.bed) <(gzip -dc data/ref/genes.gtf.gz | awk -F'\t' 'BEGIN { OFS = "\t" } $3 == "exon" { print $1, $4, $5 }'))"
expect "ex3 lines" 129 "$(wc -l < ch17/exons.bed)"
h "exercise 4: VCF records in transcript spans"
expect "ex4 -u" 114 "$(px bedtools intersect -a ch17/calls.vcf.gz -b ch17/transcripts.bed -u 2>/dev/null | wc -l)"
expect "ex4 -v" 125 "$(px bedtools intersect -a ch17/calls.vcf.gz -b ch17/transcripts.bed -v 2>/dev/null | wc -l)"
expect "ex4 snps" 113 "$(px bcftools view -v snps ch17/calls.vcf.gz 2>/dev/null | px bedtools intersect -a stdin -b ch17/transcripts.bed -u | wc -l)"
expect "ex4 bedtools prints no warning" "" "$(px bedtools intersect -a ch17/calls.vcf.gz -b ch17/transcripts.bed -u 2>&1 > /dev/null)"
h "exercise 6: TFC3's region"
tfc3() { px tabix "$1" I:147594-151166 2>/dev/null | cut -f 3 | sort | uniq -c | awk '{ printf "%s%s %s", (NR > 1 ? " " : ""), $1, $2 }'; }
expect "ex6 original" "2 CDS 2 exon 1 start_codon 1 transcript" "$(tfc3 ch17/genes.sorted.gtf.gz)"
command cp -f ch17/genes.sorted.gtf.gz ch17/copy.gtf.gz
px tabix -f -p gff ch17/copy.gtf.gz
touch -d '1 minute ago' ch17/copy.gtf.gz.tbi
gzip -dc ch17/genes.sorted.gtf.gz | awk -F'\t' '!($3 == "start_codon" && $4 == 151164)' | px bgzip > ch17/copy.gtf.gz
says 0 "The index file is older than the data file" px tabix ch17/copy.gtf.gz I:147594-151166
expect "ex6 old index" "2 CDS 2 exon 1 transcript" "$(tfc3 ch17/copy.gtf.gz)"
px tabix -f -p gff ch17/copy.gtf.gz
expect "ex6 rebuilt" "2 CDS 2 exon 1 transcript" "$(tfc3 ch17/copy.gtf.gz)"

# --- The R | Python tabs --------------------------------------------------------------
h "tabs: R"
px Rscript --vanilla "$BOOK/scripts/ch17_values.R"
h "tabs: Python"
px python "$BOOK/scripts/ch17_values.py"
h done
