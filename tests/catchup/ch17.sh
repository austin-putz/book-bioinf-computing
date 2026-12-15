#!/usr/bin/env bash
# After Chapter 16: the STAR index in the shared folder (read-only, its
# main files there, its BUILD.txt exactly what a build now would say), and
# results/align/ made by src/08_align.sh: a BAM whose header and end pass
# quickcheck, a full read giving the book's counts and the saved flagstat,
# and an index spot-checked by a region query (a newer .bai alone proves
# nothing). Then the BAM read in R (Rsamtools) and Python (pysam), as
# section 10 does.
# shellcheck source=tests/catchup/_lib.sh
source "$(dirname "$0")/_lib.sh"
B=results/align/SRR6357070.sorted.bam

step "The STAR index in the shared folder"
[[ -s data/ref/star_index/Genome && -s data/ref/star_index/SA && -s data/ref/star_index/SAindex ]]
diff <(echo "star $(pixi run STAR --version)"
       echo "settings --genomeSAindexNbases 7, annotation genes.gtf.gz"
       cd data/ref && md5sum genome.fa genes.gtf.gz) data/ref/star_index/BUILD.txt
cannot_write data/ref/star_index

step "Chapter 16's check: the BAM, its counts, its index"
pixi run samtools quickcheck -v "$B"
[[ $(pixi run samtools view -c -F 0x904 "$B") -eq 83718 ]]
[[ $(pixi run samtools view -c "$B") -eq 103232 ]]
[[ $(pixi run samtools view -c "$B" I:164000-165000) -eq 13267 ]]
grep -qxF "83718 + 0 primary mapped (83.72% : N/A)" results/align/SRR6357070.flagstat.txt
diff <(pixi run samtools flagstat "$B") results/align/SRR6357070.flagstat.txt
grep -q 'Uniquely mapped reads % |	81.79%' results/align/SRR6357070_Log.final.out
[[ ! -e results/align/SRR6357070_Aligned.out.bam ]]
[[ -z $(find results/align -name '.tmp.*') ]]

step "Section 10: the same counts in R and in Python"
# shellcheck disable=SC2016  # $records is R code, in single quotes on purpose
r=$(pixi run Rscript --vanilla -e 'suppressPackageStartupMessages(library(Rsamtools))
  bf <- BamFile("results/align/SRR6357070.sorted.bam")
  region <- GenomicRanges::GRanges("I", IRanges::IRanges(164000, 165000))
  f <- scanBamFlag(isUnmappedQuery = FALSE, isSecondaryAlignment = FALSE, isSupplementaryAlignment = FALSE)
  cat(countBam(bf, param = ScanBamParam(which = region))$records,
      countBam(bf, param = ScanBamParam(flag = f))$records, "\n")')
[[ $r == "13267 83718 " ]]
py=$(pixi run python -c '
import pysam
with pysam.AlignmentFile("results/align/SRR6357070.sorted.bam", "rb") as bam:
    print(bam.count("I", 163999, 165000))')
[[ $py == 13267 ]]

step "Chapter 17's first commands: one gene in three files"
[[ $(gzip -dc data/ref/genes.gtf.gz | grep 'gene_name "CDC19"' | cut -f 1-5,7 | wc -l) -eq 5 ]]
[[ $(pixi run samtools faidx data/ref/genome.fa I:71786-71788 | tail -n 1) == ATG ]]
[[ $(pixi run samtools view -c results/align/SRR6357070.sorted.bam I:71786-73288) -eq 11093 ]]
[[ $(pixi run bedtools --version) == "bedtools v2.31.1" ]]
[[ $(pixi run bcftools --version | head -n 1) == "bcftools 1.24" ]]
