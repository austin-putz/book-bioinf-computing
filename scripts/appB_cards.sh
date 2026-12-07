#!/usr/bin/env bash
# appB_cards.sh: run every Appendix B tool card once, from a clean folder,
# and record what the appendix shows: versions, output files, sanity
# checks, timings (index builds separate from analysis), and peak memory.
#
# Usage (from anywhere):
#   bash appB_cards.sh <pixi-manifest> <output-folder> [threads]
#   e.g. bash appB_cards.sh ~/bioinf-computing-checks/appB/pixi.toml \
#          ~/bioinf-computing-checks/appB/run 2
#
# Needs: pixi, curl, and the manifest's `tools` environment
# (pixi install -e tools --locked). Downloads about 10 MB.
# Writes <output-folder>/summary-<host>.txt; everything else in the
# folder is the cards' own output. Safe to rerun: it refuses a non-empty
# output folder rather than overwrite it.
#
# Code: MIT (LICENSE-CODE).

set -euo pipefail

manifest=${1:?usage: appB_cards.sh <pixi-manifest> <output-folder> [threads]}
out=${2:?usage: appB_cards.sh <pixi-manifest> <output-folder> [threads]}
threads=${3:-2}

manifest=$(cd "$(dirname "$manifest")" && pwd)/$(basename "$manifest")
if [ -e "$out" ] && [ -n "$(ls -A "$out" 2>/dev/null)" ]; then
  echo "Output folder $out is not empty; give a new one." >&2
  exit 1
fi
mkdir -p "$out/logs" && cd "$out"
out=$(pwd)
summary=$out/summary-$(hostname -s).txt

run() { pixi run --manifest-path "$manifest" -e tools "$@"; }
say() { printf '%s\n' "$*" | tee -a "$summary"; }
head1() { printf '\n=== %s\n' "$*" | tee -a "$summary"; }

# --- Peak memory and time: GNU time (Linux) or BSD time (macOS) ----------
if /usr/bin/time -v true >/dev/null 2>&1; then timekind=gnu
elif /usr/bin/time -l true >/dev/null 2>&1; then timekind=bsd
else timekind=none; fi

# The screen, kept as fd 3: cards send their own output (stdout and
# stderr) to log files, and measure's line must still reach the screen.
exec 3>&1

# measure <label> <command...>: runs the command in the tools environment,
# appends "label  seconds  peak-MB" to the summary.
measure() {
  local label=$1; shift
  local log=$out/logs/time_${label}.txt
  mkdir -p "$out/logs"
  local start end secs
  start=$(date +%s)
  case $timekind in
    gnu) run /usr/bin/time -v -o "$log" "$@" ;;
    bsd) run /usr/bin/time -l -o "$log" "$@" ;;
    none) run "$@" ;;
  esac
  end=$(date +%s)
  # The tool's own wall time (without pixi's start-up), where the timer
  # gives it; otherwise the whole call, marked with ~.
  local mb="n/a"
  case $timekind in
    gnu) mb=$(awk -F: '/Maximum resident set size/ {printf "%.0f", $2/1024}' "$log")
         secs=$(awk -F': ' '/Elapsed \(wall clock\)/ {n=split($2,t,":"); s=0;
                for (i=1;i<=n;i++) s=s*60+t[i]; printf "%.1f", s}' "$log") ;;
    bsd) mb=$(awk '/maximum resident set size/ {printf "%.0f", $1/1048576}' "$log")
         secs=$(awk '/ real / {printf "%.1f", $1}' "$log") ;;
    none) secs="~$((end - start))" ;;
  esac
  # To the screen (fd 3), since a card may send its output to a file.
  printf '%-22s %7s s %8s MB peak\n' "$label" "$secs" "$mb" | tee -a "$summary" >&3
}

# --- Inputs: pinned sources only -----------------------------------------
yeast=https://raw.githubusercontent.com/nf-core/test-datasets/9dd6d014f560e182047992834a8d267214fbccd1
modules=https://raw.githubusercontent.com/nf-core/test-datasets/b0a0c57889483a816d42483b412bb919bc3d546d
chloro_acc=NC_000932.1

fetch() { [ -f "$2" ] || curl -fsSL --retry 3 -o "$2" "$1"; }

head1 "machine"
say "host:     $(hostname -s)"
say "os:       $(uname -sr) $( (sw_vers -productVersion 2>/dev/null || grep PRETTY_NAME /etc/os-release 2>/dev/null) | tr '\n' ' ')"
say "arch:     $(uname -m)"
say "threads:  $threads   (cpus seen: $(getconf _NPROCESSORS_ONLN))"
say "timer:    $timekind"
say "pixi:     $(pixi --version)"
say "date:     $(date -u +%Y-%m-%dT%H:%MZ)"

mkdir -p inputs && cd inputs
fetch "$yeast/testdata/GSE110004/SRR6357070_1.fastq.gz" SRR6357070_1.fastq.gz
fetch "$yeast/testdata/GSE110004/SRR6357070_2.fastq.gz" SRR6357070_2.fastq.gz
fetch "$yeast/reference/genome.fa.gz"                    genome.fa.gz
fetch "$yeast/reference/genes.gtf.gz"                    genes.gtf.gz
fetch "$yeast/reference/transcriptome_match_gtf.fa"      transcriptome.fa
fetch "$modules/data/genomics/eukaryotes/arabidopsis_thaliana/plastid/ddAraThal4.HiFi.reads.fasta" \
      chloroplast_hifi_reads.fa
fetch "https://eutils.ncbi.nlm.nih.gov/entrez/eutils/efetch.fcgi?db=nuccore&id=${chloro_acc}&rettype=fasta&retmode=text" \
      chloroplast.fa
gzip -dc genome.fa.gz > genome.fa
gzip -dc genes.gtf.gz > genes.gtf

# Tiny VCF: a stand-in made for the book (not real variants), on yeast
# chromosome I. To be replaced by Chapter 17's fixture once it exists.
# Written with printf (the same commands as the appendix's setup block):
# pasted tabs are less reliable than \t.
printf '%s\n' \
  '##fileformat=VCFv4.2' \
  '##contig=<ID=I,length=230218>' \
  '##INFO=<ID=DP,Number=1,Type=Integer,Description="Read depth">' \
  '##FORMAT=<ID=GT,Number=1,Type=String,Description="Genotype">' > tiny.vcf
printf '#CHROM\tPOS\tID\tREF\tALT\tQUAL\tFILTER\tINFO\tFORMAT\tsampleA\n' >> tiny.vcf
printf 'I\t%s\t.\t%s\t%s\t%s\tPASS\tDP=%s\tGT\t%s\n' \
  1200 A G 50 31 0/1 \
  5400 C T 12 6 0/1 \
  20150 G GA 45 28 1/1 \
  88001 T C 60 40 0/1 \
  150300 AT A 8 4 0/1 >> tiny.vcf
cd "$out"

head1 "input checksums (md5)"
(cd inputs && for f in *.fastq.gz genome.fa.gz genes.gtf.gz transcriptome.fa \
   chloroplast_hifi_reads.fa chloroplast.fa; do
   printf '%s  %s\n' "$(run md5sum "$f" 2>/dev/null | cut -d' ' -f1 || md5 -q "$f")" "$f"
 done) | tee -a "$summary"

head1 "versions"
{
  run fastqc --version
  run fastp --version 2>&1
  run multiqc --version
  printf 'STAR %s\n' "$(run STAR --version)"
  run salmon --version 2>&1
  run samtools --version | head -n 1
  printf 'minimap2 %s\n' "$(run minimap2 --version)"
  run bcftools --version | head -n 1
  run java -version 2>&1 | head -n 1
  # Which java FastQC finds: the first `java` on PATH. The conda openjdk
  # package sets JAVA_HOME but (on osx-64 at least) puts no java in bin/.
  # shellcheck disable=SC2016
  run bash -c 'echo "java on PATH: $(command -v java || echo none)"; echo "JAVA_HOME: $JAVA_HOME"'
} | tee -a "$summary"

# --- Prerequisites (index builds) ---------------------------------------
head1 "prerequisites: index builds (label, wall time, peak memory)"
# STAR's manual: for small genomes, --genomeSAindexNbases
# min(14, log2(GenomeLength)/2 - 1). Chromosome I: 230,218 bp -> 7.9 -> 7.
mkdir -p star_index
measure star_index STAR --runMode genomeGenerate --runThreadN "$threads" \
  --genomeDir star_index --genomeFastaFiles inputs/genome.fa \
  --sjdbGTFfile inputs/genes.gtf --genomeSAindexNbases 7 \
  --outFileNamePrefix star_index/ > logs/star_index.out 2>&1
measure salmon_index salmon index -t inputs/transcriptome.fa -i salmon_index \
  -p "$threads" > logs/salmon_index.out 2>&1

# --- Cards ---------------------------------------------------------------
head1 "cards: focal commands (label, wall time, peak memory)"
mkdir -p fastqc fastp star salmon minimap2 bcftools multiqc
measure fastqc fastqc --threads "$threads" --outdir fastqc \
  inputs/SRR6357070_1.fastq.gz inputs/SRR6357070_2.fastq.gz > logs/fastqc.out 2>&1
measure fastp fastp --thread "$threads" \
  -i inputs/SRR6357070_1.fastq.gz -I inputs/SRR6357070_2.fastq.gz \
  -o fastp/SRR6357070_1.trimmed.fastq.gz -O fastp/SRR6357070_2.trimmed.fastq.gz \
  --json fastp/SRR6357070.fastp.json --html fastp/SRR6357070.fastp.html \
  > logs/fastp.out 2>&1
measure star_align STAR --runThreadN "$threads" --genomeDir star_index \
  --readFilesIn inputs/SRR6357070_1.fastq.gz inputs/SRR6357070_2.fastq.gz \
  --readFilesCommand gzip -dc --outSAMtype BAM Unsorted \
  --outFileNamePrefix star/SRR6357070_ > logs/star_align.out 2>&1
measure samtools_sort samtools sort -@ "$threads" -o star/SRR6357070.sorted.bam \
  star/SRR6357070_Aligned.out.bam
measure samtools_index samtools index star/SRR6357070.sorted.bam
measure samtools_flagstat samtools flagstat star/SRR6357070.sorted.bam > star/SRR6357070.flagstat.txt
measure salmon_quant salmon quant -i salmon_index -l A \
  -1 inputs/SRR6357070_1.fastq.gz -2 inputs/SRR6357070_2.fastq.gz \
  -p "$threads" -o salmon/SRR6357070 > logs/salmon_quant.out 2>&1
measure minimap2 minimap2 -ax map-hifi -t "$threads" \
  -o minimap2/chloroplast.sam inputs/chloroplast.fa inputs/chloroplast_hifi_reads.fa \
  > logs/minimap2.out 2>&1
run samtools sort -o minimap2/chloroplast.sorted.bam minimap2/chloroplast.sam 2>/dev/null
run samtools index minimap2/chloroplast.sorted.bam
run samtools flagstat minimap2/chloroplast.sorted.bam > minimap2/chloroplast.flagstat.txt
measure bcftools bcftools view -i 'QUAL>=20 && INFO/DP>=10' \
  -o bcftools/tiny.filtered.vcf inputs/tiny.vcf
measure multiqc multiqc --force --outdir multiqc fastqc fastp star salmon \
  > logs/multiqc.out 2>&1

# --- Sanity checks -------------------------------------------------------
head1 "sanity checks"
say "fastqc reports:        $(find fastqc -name '*_fastqc.html' | wc -l | tr -d ' ') (expect 2)"
say "fastp reads before:    $(grep -m1 -A1 '"before_filtering"' fastp/SRR6357070.fastp.json | grep -o '"total_reads":[0-9]*')"
say "fastp reads after:     $(grep -m1 -A1 '"after_filtering"' fastp/SRR6357070.fastp.json | grep -o '"total_reads":[0-9]*')"
say "STAR input reads:      $(grep 'Number of input reads' star/SRR6357070_Log.final.out | cut -f2)"
say "STAR uniquely mapped:  $(grep 'Uniquely mapped reads %' star/SRR6357070_Log.final.out | cut -f2)"
say "STAR multi-mapped:     $(grep '% of reads mapped to multiple loci' star/SRR6357070_Log.final.out | cut -f2)"
say "STAR unmapped short:   $(grep '% of reads unmapped: too short' star/SRR6357070_Log.final.out | cut -f2)"
say "flagstat (STAR):       $(head -n 1 star/SRR6357070.flagstat.txt)"
say "BAM index exists:      $(find star -name 'SRR6357070.sorted.bam.*' | tr '\n' ' ')"
say "salmon quant.sf rows:  $(($(wc -l < salmon/SRR6357070/quant.sf) - 1)) (expect 124 transcripts)"
say "salmon mapping rate:   $(grep -h -o '"percent_mapped": *[0-9.]*' salmon/SRR6357070/aux_info/meta_info.json || echo 'see logs/salmon_quant.out')"
say "salmon library type:   $(grep -h -o '"expected_format": *"[A-Z]*"' salmon/SRR6357070/lib_format_counts.json || echo 'see salmon/SRR6357070/lib_format_counts.json')"
say "minimap2 reads:        $(grep -c '>' inputs/chloroplast_hifi_reads.fa)"
say "flagstat (minimap2):   $(grep -m1 'primary mapped' minimap2/chloroplast.flagstat.txt)"
say "bcftools kept:         $(grep -vc '^#' bcftools/tiny.filtered.vcf) of $(grep -vc '^#' inputs/tiny.vcf) (expect 3 of 5)"
say "multiqc report:        $(find multiqc -maxdepth 1 -name '*.html' | tr '\n' ' ')"

# --- Output files and sizes ----------------------------------------------
head1 "output files (bytes)"
find fastqc fastp star salmon minimap2 bcftools multiqc -maxdepth 2 -type f \
  -exec ls -ln {} + | awk '{printf "%12s  %s\n", $5, $9}' | sort -k2 | tee -a "$summary"
head1 "index sizes"
du -sh star_index salmon_index | tee -a "$summary"

echo
echo "Done. Summary: $summary"
