#!/usr/bin/env python3
"""05_read_quality.py: per-read mean quality and GC for one FASTQ file.

Run from the project folder:  pixi run python src/05_read_quality.py
Written for the 50,000-read teaching file: it keeps one summary row per
read in memory (Chapter 35 covers large files).
Output:  results/read_quality_<run>.tsv  (read_id, mean_quality, gc_fraction)
         results/read_quality_<run>.png  (histogram of mean_quality)
         A test run (MAX_READS set) adds _first<N> to <run>.
"""
# The standard library first, then the installed packages (PEP 8)
import gzip
import sys
from itertools import islice
from pathlib import Path

import matplotlib.pyplot as plt
import pandas as pd
import seaborn as sns
from Bio import SeqIO
from Bio.SeqUtils import gc_fraction

# ---- settings: edit these ----
# Path(): a path object, so INPUT.name is the file name alone
INPUT = Path("data/raw/SRR6357070_1.fastq.gz")
OUTDIR = Path("results")
# e.g. 1000 for a quick test run; None = all reads
MAX_READS = None


# The script's one function: def names it and its input, record;
# return hands back three values
def read_stats(record):
    """Return (read ID, mean base quality, GC fraction) for one read."""
    quals = record.letter_annotations["phred_quality"]
    return record.id, sum(quals) / len(quals), gc_fraction(record.seq)


# The run's name: the file name without .fastq.gz
run = INPUT.name.removesuffix(".fastq.gz")
# A test run (MAX_READS set) gets its own output names, such as
# _first1000, so it never replaces the full run's files
if MAX_READS is not None:
    run += f"_first{MAX_READS}"
rows = []
# One row per read; islice() hands on at most MAX_READS records,
# then stops (None: all of them)
with gzip.open(INPUT, "rt") as handle:
    for record in islice(SeqIO.parse(handle, "fastq"), MAX_READS):
        rows.append(read_stats(record))
# No reads: stop with this message, and exit status 1
if not rows:
    sys.exit(f"no reads found in {INPUT}")

# The rows become a DataFrame with named columns
table = pd.DataFrame(rows, columns=["read_id", "mean_quality", "gc_fraction"])

# Make the folder if needed (like mkdir -p)
OUTDIR.mkdir(parents=True, exist_ok=True)
tsv = OUTDIR / f"read_quality_{run}.tsv"
png = OUTDIR / f"read_quality_{run}.png"
# Write under a temporary name, renamed only when complete: a crash
# cannot leave half a table under the real name
table.to_csv(f"{tsv}.tmp", sep="\t", index=False)
Path(f"{tsv}.tmp").replace(tsv)

# The histogram of mean qualities, titled with the input's name
fig, ax = plt.subplots(figsize=(6, 4))
edges = range(int(table["mean_quality"].min()), int(table["mean_quality"].max()) + 2)
sns.histplot(x=table["mean_quality"], bins=edges, color="#0072B2", ax=ax)
ax.set_xlabel("Mean base quality per read (Phred)")
ax.set_ylabel("Reads")
ax.set_title(INPUT.name)
fig.savefig(png, dpi=150)
plt.close(fig)

# The summary line, printed only after both files are saved; it
# says when MAX_READS was set. :.2f: two decimals
note = f" (test run: MAX_READS = {MAX_READS})" if MAX_READS is not None else ""
print(f"{INPUT.name}: {len(table)} reads{note}; "
      f"mean of per-read mean base quality {table['mean_quality'].mean():.2f} (Phred); "
      f"mean per-read GC {100 * table['gc_fraction'].mean():.2f}%")
print(f"wrote {tsv} and {png}")
