# ch16/bam_count.R: count and read a BAM with Rsamtools (Chapter 16, section 10).
# Run from the project folder: pixi run Rscript --vanilla ch16/bam_count.R
suppressPackageStartupMessages(library(Rsamtools))
bf <- BamFile("results/align/SRR6357070.sorted.bam")

# 1. The reference sequences named in the header (@SQ)
seqinfo(bf)

# 2. Records that overlap I:164000-165000 (1-based, as in samtools)
region <- GenomicRanges::GRanges("I", IRanges::IRanges(164000, 165000))
countBam(bf, param = ScanBamParam(which = region))$records

# 3. Primary mapped records: not unmapped, not secondary, not supplementary
primary <- scanBamFlag(isUnmappedQuery = FALSE, isSecondaryAlignment = FALSE,
                       isSupplementaryAlignment = FALSE)
countBam(bf, param = ScanBamParam(flag = primary))$records

# 4. One record: Chapter 1's read
at <- GenomicRanges::GRanges("I", IRanges::IRanges(164478, 164478))
fields <- c("qname", "flag", "pos", "cigar", "mapq")
rec <- scanBam(bf, param = ScanBamParam(which = at, what = fields, tag = "NH"))[[1]]
records <- data.frame(rec[fields], NH = rec$tag$NH)
records[records$qname == "SRR6357070.25017281", ]
