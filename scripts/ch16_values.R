# ch16/bam_count.R: count and read a BAM with Rsamtools
# (Chapter 16, section 10). Run from the project folder:
#   pixi run Rscript --vanilla ch16/bam_count.R
suppressPackageStartupMessages(library(Rsamtools))
# BamFile() (Rsamtools): a handle on the BAM; nothing read yet
bf <- BamFile("results/align/SRR6357070.sorted.bam")

# 1. The reference sequences named in the header (@SQ);
# seqinfo() (Rsamtools)
seqinfo(bf)

# 2. Records that overlap I:164000-165000 (1-based, as in samtools)
# The region: GRanges() (GenomicRanges), IRanges() (IRanges)
region <- GRanges("I", IRanges(164000, 165000))
# countBam(), ScanBamParam() (Rsamtools): count in the region
countBam(bf, param = ScanBamParam(which = region))$records

# 3. Primary mapped records: not unmapped, not secondary, not
# supplementary; scanBamFlag() (Rsamtools) turns that into bits
primary <- scanBamFlag(isUnmappedQuery = FALSE, isSecondaryAlignment = FALSE,
                       isSupplementaryAlignment = FALSE)
countBam(bf, param = ScanBamParam(flag = primary))$records

# 4. One record: Chapter 1's read
at <- GRanges("I", IRanges(164478, 164478))
fields <- c("qname", "flag", "pos", "cigar", "mapq")
# scanBam() (Rsamtools): these fields and the NH tag, per region
rec <- scanBam(bf, param = ScanBamParam(which = at, what = fields, tag = "NH"))[[1]]
records <- data.frame(rec[fields], NH = rec$tag$NH)
records[records$qname == "SRR6357070.25017281", ]
