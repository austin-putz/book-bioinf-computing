# ch15_values.py ---------------------------------------------------------------
# The Python tab of every Chapter 15 tabset, as the chapter shows it
# (ch15/explore.py), run from the stand-in project that
# scripts/ch15_values.sh builds:
#   pixi run --manifest-path setup/pixi.toml python -I scripts/ch15_values.py <project>
# Run 2026-12-10 on osx-64: Python 3.12.16, Biopython 1.88, pandas 3.1.2.
# Code: MIT (LICENSE-CODE).
import os
import sys

os.chdir(sys.argv[1])


def h(x):
    print("\n=== Python:", x)


h("2. records in a FASTA file")
import gzip
from Bio import SeqIO

for record in SeqIO.parse("ch15/toy.fa", "fasta"):
    print(record.id, "|", record.description, "|", len(record.seq))
with gzip.open("data/ref/genome.fa.gz", "rt") as handle:
    genome = list(SeqIO.parse(handle, "fasta"))
print([record.id for record in genome], [len(record.seq) for record in genome])

h("3. ten bases")
print(genome[0].seq[120:130])

h("4. names missing from the genome")
import pandas as pd

gtf_names = pd.read_csv("data/ref/genes.gtf.gz", sep="\t", comment="#", header=None,
                        usecols=[0], names=["name"]).drop_duplicates()
fai_names = pd.read_csv("data/ref/genome.fa.fai", sep="\t", header=None,
                        usecols=[0], names=["name"])
check = gtf_names.merge(fai_names, on="name", how="outer", indicator=True)
print(check.loc[check["_merge"] == "left_only", "name"].tolist())

h("5. FASTQ records")
for path in ["ch15/at_quality.fastq", "ch15/multi.fastq"]:
    records = list(SeqIO.parse(path, "fastq"))
    print(path, len(records), [len(record.seq) for record in records])

h("6. decode")
print([ord(c) - 33 for c in "BF"])

h("7. both averages over every base of R1")
import math

scores = []
with gzip.open("data/raw/SRR6357070_1.fastq.gz", "rt") as handle:
    for record in SeqIO.parse(handle, "fastq"):
        scores.extend(record.letter_annotations["phred_quality"])
print(len(scores))
print(sum(scores) / len(scores))
print(-10 * math.log10(sum(10 ** (-q / 10) for q in scores) / len(scores)))

h("exercise 6: R2")
scores2 = []
with gzip.open("data/raw/SRR6357070_2.fastq.gz", "rt") as handle:
    for record in SeqIO.parse(handle, "fastq"):
        scores2.extend(record.letter_annotations["phred_quality"])
print(round(sum(scores2) / len(scores2), 2),
      round(-10 * math.log10(sum(10 ** (-q / 10) for q in scores2) / len(scores2)), 2))
