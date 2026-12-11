#!/usr/bin/env bash
# 08_align.sh: align one run's reads to the reference; sort, index, check.
# Run from the project folder:  pixi run bash src/08_align.sh
# Needs: the run's two FASTQ files in data/raw/; in data/ref/, genome.fa,
# genome.fa.fai, genes.gtf.gz, and star_index/ with its BUILD.txt (Chapter 16).
# Writes results/align/: RUN.sorted.bam, its .bai, RUN.flagstat.txt, and
# STAR's logs. Everything is made in a temporary folder and moved in at the
# end, the BAM last, so a run that stops leaves no half-made BAM there.
# Run one copy at a time for a run: two at once would mix their files.
set -euo pipefail
[[ -f pixi.toml ]] || { echo "run from the project folder" >&2; exit 1; }

RUN=SRR6357070                       # the run to align
SAMPLE=WT_REP1                       # its sample (data/meta/reads.tsv)
THREADS=${SLURM_CPUS_PER_TASK:-2}    # a job's CPUs, or 2 on a laptop
REF=data/ref
OUT=results/align
REGION=I:164000-165000               # a region with reads, for the last check

mkdir -p "$OUT" logs
log="$(mktemp "logs/08_align_$(date +%Y-%m-%dT%H%M%S)_XXXX.log")"
tmp="$(mktemp -d "$OUT/.tmp.XXXXXX")"                   # same disk as $OUT
sort_tmp="$(mktemp -d "${TMPDIR:-/tmp}/08_align.XXXXXX")" # sort's temporary files
trap 'rm -rf "$tmp" "$sort_tmp"' EXIT

{
  echo "started:  $(date "+%Y-%m-%d %H:%M:%S %z")"
  echo "script:   $(md5sum "$0")"
  echo "STAR:     $(STAR --version)"
  echo "samtools: $(samtools --version | head -n 1)"
  echo "run:      $RUN ($SAMPLE), $THREADS threads"

  # 1. Inputs: both reads files, the reference, and an index built from it.
  fq1=data/raw/${RUN}_1.fastq.gz fq2=data/raw/${RUN}_2.fastq.gz
  for f in "$fq1" "$fq2" "$REF"/{genome.fa,genome.fa.fai,genes.gtf.gz} \
           "$REF"/star_index/{Genome,SA,SAindex}; do
    [[ -s $f ]] || { echo "$f: not found or empty" >&2; exit 1; }
  done
  build_record() {   # what BUILD.txt says for an index built now
    echo "star $(STAR --version)"
    echo "settings --genomeSAindexNbases 7, annotation genes.gtf.gz"
    (cd "$REF" && md5sum genome.fa genes.gtf.gz)
  }
  diff <(build_record) "$REF/star_index/BUILD.txt" >&2 ||
    { echo "$REF/star_index: not built by this STAR from this reference" >&2; exit 1; }

  # 2. Align: STAR writes an unsorted BAM, unmapped reads kept.
  STAR --runThreadN "$THREADS" --runRNGseed 777 \
    --genomeDir "$REF/star_index" \
    --readFilesIn "$fq1" "$fq2" --readFilesCommand gzip -dc \
    --outSAMtype BAM Unsorted --outSAMunmapped Within \
    --outSAMattrRGline ID:"$RUN" SM:"$SAMPLE" \
    --outFileNamePrefix "$tmp/${RUN}_"

  # 3. Sort by position, index, count, and check: still in the temporary folder.
  bam=$tmp/$RUN.sorted.bam
  samtools sort -@ "$THREADS" -T "$sort_tmp/part" -o "$bam" "$tmp/${RUN}_Aligned.out.bam"
  rm "$tmp/${RUN}_Aligned.out.bam"
  samtools index "$bam"
  samtools flagstat "$bam" > "$tmp/$RUN.flagstat.txt"
  samtools quickcheck "$bam"
  n_region=$(samtools view -c "$bam" "$REGION")
  [[ $n_region -gt 0 ]] ||
    { echo "no records in $REGION: is this the right reference?" >&2; exit 1; }

  # 4. Move in together, the BAM last; never an old BAM beside a new index.
  # (.csi files: an old index of another kind, which samtools would prefer.)
  rm -f "$OUT/$RUN.sorted.bam" "$OUT/$RUN.sorted.bam.csi" "$OUT/$RUN.sorted.csi"
  mv -f "$tmp/${RUN}_Log.final.out" "$tmp/${RUN}_Log.out" "$tmp/${RUN}_SJ.out.tab" \
    "$tmp/$RUN.flagstat.txt" "$bam.bai" "$OUT"/
  mv -f "$bam" "$OUT"/
  [[ $(samtools view -c "$OUT/$RUN.sorted.bam" "$REGION") == "$n_region" ]] ||
    { echo "$OUT: the BAM and its index disagree after the move" >&2; exit 1; }
  unique=$(grep 'Uniquely mapped reads %' "$OUT/${RUN}_Log.final.out" | cut -f 2)
  primary=$(samtools view -c -F 0x904 "$OUT/$RUN.sorted.bam")
  echo "output:   $(md5sum "$OUT/$RUN.sorted.bam")"
  echo "finished: $(date "+%Y-%m-%d %H:%M:%S %z")"
  echo "$RUN: $unique of read pairs uniquely mapped; $primary primary mapped records"
} 2>&1 | tee "$log"
