# ch16/bam_count.py: count and read a BAM with pysam
# (Chapter 16, section 10). Run from the project folder:
#   pixi run python ch16/bam_count.py
import pysam

path = "results/align/SRR6357070.sorted.bam"

# %% 1. The reference sequences named in the header (@SQ)
# "rb": read a binary file, a BAM; with closes it at the end
with pysam.AlignmentFile(path, "rb") as bam:
    print(bam.references, bam.lengths)

# %% 2. Records that overlap I:164000-165000
# (0-based start, end not included)
with pysam.AlignmentFile(path, "rb") as bam:
    print(bam.count("I", 163999, 165000))

# %% 3. Primary mapped records: not unmapped, not secondary,
# not supplementary
with pysam.AlignmentFile(path, "rb") as bam:
    n = sum(1 for a in bam.fetch(until_eof=True)
            if not (a.is_unmapped or a.is_secondary or a.is_supplementary))
print(n)

# %% 4. One record: Chapter 1's read
with pysam.AlignmentFile(path, "rb") as bam:
    for a in bam.fetch("I", 164477, 164478):
        if a.query_name == "SRR6357070.25017281":
            print(a.query_name, a.flag, a.reference_start, a.cigarstring,
                  a.mapping_quality, a.get_tag("NH"))
