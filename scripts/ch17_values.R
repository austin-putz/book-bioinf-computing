# ch17_values.R: the R tabs of Chapter 17 (rtracklayer, GenomicRanges,
# VariantAnnotation), as the reader's ch17/explore.R. Run by
# scripts/ch17_values.sh from the stand-in project folder.
# Code: MIT (LICENSE-CODE).

# Section 2: the toy, counted from 1
s <- "ACGTACGTAC"
substr(s, 3, 5)
suppressPackageStartupMessages(library(GenomicRanges))
IRanges(start = 3, end = 5)

# Section 3: the GTF as ranges
suppressPackageStartupMessages(library(rtracklayer))
gtf <- import("data/ref/genes.gtf.gz")
length(gtf)
head(names(mcols(gtf)), 8)
cdc19 <- gtf[gtf$type == "transcript" & gtf$gene_name %in% "CDC19"]
granges(cdc19)
cdc19$transcript_id

# Section 5: overlaps
bed <- import("ch17/ngscheckmate.bed")
bed
length(subsetByOverlaps(bed, cdc19))

# Section 6: the real VCF
suppressPackageStartupMessages(library(VariantAnnotation))
vcf <- readVcf("ch17/calls.vcf.gz", "R64-1-1")
dim(vcf)
del <- vcf[start(vcf) == 164036]
start(del)
width(del)
ref(del)
alt(del)
geno(del)$GT

# Masks: what the two packages hide when loaded after dplyr
suppressPackageStartupMessages(library(dplyr))
invisible(capture.output(library(VariantAnnotation)))
conflicts(detail = TRUE)[["package:dplyr"]]
