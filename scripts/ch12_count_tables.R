# ch12_count_tables.R --------------------------------------------------------
# Makes the two book-made tables of Chapter 12 (data/derived/ and the
# catch-up snapshot setup/snapshots/ch12/data/counts/) from the yeast
# nf-core/rnaseq test data, pinned to one commit of nf-core/test-datasets
# (testdata-url in _variables.yml):
#
#   gene_counts.tsv     reads per gene (featureCounts, Rsubread) from the
#                       sorted STAR BAMs stored with the test data; read
#                       pairs for the three paired labels, single reads
#                       for the two single-end ones; reverse-stranded
#   deseq2_results.tsv  DESeq2, RAP1_UNINDUCED relative to WT (2 vs 2); used in the
#                       book as a table to filter, never interpreted
#
#   Rscript scripts/ch12_count_tables.R [outdir]     (default: data/derived)
#
# Author-only: needs Rsubread and DESeq2 (Bioconductor), which are not in
# the reader's environment. Run 2026-12-09 in a scratch pixi environment
# (conda-forge + bioconda, osx-64): R 4.4.3, Rsubread and DESeq2 versions
# as printed at the end (GenomeInfoDbData, a data package, installed from
# Bioconductor's annotation repository, since pixi skips its post-link
# download). Same steps as scripts/ch01_file_sizes.R, but from the pinned
# commit. The results table's last digits can differ between machines;
# readers download the file, so the book's copy is the reference.
#
# Inputs and checksums: data/README.md. Code: MIT (LICENSE-CODE).

args <- commandArgs(trailingOnly = TRUE)
outdir <- normalizePath(if (length(args) > 0) args[1] else "data/derived", mustWork = FALSE)
dir.create(outdir, showWarnings = FALSE, recursive = TRUE)
workdir <- file.path(tempdir(), "ch12-bams")
dir.create(workdir, showWarnings = FALSE)

base <- "https://raw.githubusercontent.com/nf-core/test-datasets/9dd6d014f560e182047992834a8d267214fbccd1"
paired <- c("WT_REP1", "WT_REP2", "RAP1_IAA_30M_REP1")
single <- c("RAP1_UNINDUCED_REP1", "RAP1_UNINDUCED_REP2")
for (s in c(paired, single)) {
  f <- file.path(workdir, paste0(s, ".sorted.bam"))
  if (!file.exists(f)) download.file(paste0(base, "/testdata/GSE110004/", s, ".sorted.bam"), f, mode = "wb")
}
gtf <- file.path(workdir, "genes.gtf")
if (!file.exists(gtf)) download.file(paste0(base, "/reference/genes.gtf"), gtf, mode = "wb")

count <- function(samples, pe) {
  fc <- Rsubread::featureCounts(
    file.path(workdir, paste0(samples, ".sorted.bam")),
    annot.ext = gtf, isGTFAnnotationFile = TRUE,
    isPairedEnd = pe, countReadPairs = pe, strandSpecific = 2,
    nthreads = 2, verbose = FALSE
  )
  m <- fc$counts
  colnames(m) <- samples
  m
}
counts <- cbind(count(paired, TRUE), count(single, FALSE))
storage.mode(counts) <- "integer"
write.table(data.frame(gene_id = rownames(counts), counts, check.names = FALSE),
            file.path(outdir, "gene_counts.tsv"), sep = "\t", quote = FALSE, row.names = FALSE)

suppressMessages(library(DESeq2))
keep <- c("WT_REP1", "WT_REP2", "RAP1_UNINDUCED_REP1", "RAP1_UNINDUCED_REP2")
coldata <- data.frame(row.names = keep,
                      cond = factor(c("WT", "WT", "RAP1", "RAP1"), levels = c("WT", "RAP1")))
dds <- DESeqDataSetFromMatrix(counts[, keep], coldata, ~cond)
dds <- suppressMessages(DESeq(dds, quiet = TRUE))
res <- as.data.frame(results(dds))
write.table(data.frame(gene_id = rownames(res), res),
            file.path(outdir, "deseq2_results.tsv"), sep = "\t", quote = FALSE, row.names = FALSE)

# Numbers the chapter quotes.
cat("genes:", nrow(counts), " samples:", ncol(counts), "\n")
cat("column totals:\n"); print(colSums(counts))
cat("genes with no counts in any sample:", sum(rowSums(counts) == 0), "\n")
cat("genes with >= 10 counts per sample:\n"); print(colSums(counts >= 10))
cat("padj NA:", sum(is.na(res$padj)), " padj < 0.05:", sum(res$padj < 0.05, na.rm = TRUE),
    " pvalue NA:", sum(is.na(res$pvalue)), "\n")
print(file.size(file.path(outdir, c("gene_counts.tsv", "deseq2_results.tsv"))))
cat(R.version.string, "| Rsubread", as.character(packageVersion("Rsubread")),
    "| DESeq2", as.character(packageVersion("DESeq2")), "\n")
