# ch17_values.py: the Python tabs of Chapter 17 (pyranges1, pysam), as
# the reader's ch17/explore.py. Run by scripts/ch17_values.sh from the
# stand-in project folder. Code: MIT (LICENSE-CODE).
import pyranges1 as pr
import pysam

# %% Section 2: the toy, counted from 0
s = "ACGTACGTAC"
print(s[2:5])
toy = pr.PyRanges({"Chromosome": ["toy"], "Start": [2], "End": [5]})
print(toy)

# %% Section 3: the GTF as a table of ranges
gtf = pr.read_gtf("data/ref/genes.gtf.gz")
print(gtf.shape)
cdc19 = gtf[(gtf["Feature"] == "transcript") & (gtf["gene_name"] == "CDC19")]
print(cdc19[["Chromosome", "Start", "End", "Strand", "transcript_id"]])

# %% Section 5: overlaps
bed = pr.read_bed("ch17/ngscheckmate.bed")
print(bed)
print(len(bed.overlap(cdc19)))

# %% Section 6: the real VCF, read from start to end (no index needed)
with pysam.VariantFile("ch17/calls.vcf.gz") as vcf:
    for rec in vcf:
        if rec.pos == 164036:
            print(rec.chrom, rec.pos, rec.start, rec.stop, rec.ref, rec.alts,
                  rec.samples["WT_REP1"]["GT"])
