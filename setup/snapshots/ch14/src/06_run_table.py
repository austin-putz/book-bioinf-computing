#!/usr/bin/env python3
"""06_run_table.py: check the run tables against each other and against the
read counts, then write one row per run.

Run from the project folder:  pixi run python src/06_run_table.py
Output: results/run_table.tsv (run, sample, geo_sample, condition,
  replicate, reads_1, reads_2), sorted by run; NA marks a missing value.
Every check stops with a message and exit status 1, and leaves the
previous output as it was. src/06_run_table.R does the same in R.
"""
import os
import sys
from pathlib import Path

import pandas as pd

# ---- settings: edit these ----
# The three inputs and the output. To test the script, change
# these in a copy of it, never in this file
READS_FILE = "data/meta/reads.tsv"
SAMPLES_FILE = "data/meta/samples.tsv"
COUNTS_FILE = "results/read_counts.tsv"
OUT_FILE = "results/run_table.tsv"


# fail(): print "run_table: ..." to standard error and exit
# with status 1; every check below uses it
def fail(*parts):
    print("run_table: " + "".join(str(p) for p in parts), file=sys.stderr)
    sys.exit(1)


# listed(): each value once, joined by commas, or "none"
def listed(values):
    return ", ".join(dict.fromkeys(values)) or "none"


# read_text(): check one input file, then read it as text
def read_text(path, needed):
    # First the file itself, line by line, before pandas can
    # repair it: data rows, no quotes, no repeated names
    lines = Path(path).read_text(encoding="utf-8").split("\n")
    if lines[-1] == "":
        lines.pop()
    if len(lines) < 2:
        fail(path, ": no data rows")
    if any('"' in line for line in lines):
        fail(path, ": quote character in the file")
    header = lines[0].split("\t")
    repeated = [c for c in header if header.count(c) > 1]
    if repeated:
        fail(path, ": column name repeated: ", listed(repeated))
    # Fields per line (tabs + 1): all as many as the header
    n_fields = [line.count("\t") + 1 for line in lines]
    ragged = [str(i) for i, n in enumerate(n_fields, start=1) if n != n_fields[0]]
    if ragged:
        fail(path, ": line(s) ", listed(ragged), " do not have ", n_fields[0], " fields")
    # Every column as text (dtype=str), no missing tokens, so
    # NA stays a name; pandas keeps spaces
    df = pd.read_csv(path, sep="\t", dtype=str, keep_default_na=False, na_values=[])
    missing = [c for c in needed if c not in df.columns]
    if missing:
        fail(path, ": missing column(s) ", listed(missing))
    # Each column the checks use: no empty value, no literal
    # NA (the reserved marker), no spaces around a value
    for col in needed:
        x = df[col]
        if (x.isna() | (x.str.strip(" \t\r\n") == "") | (x == "NA")).any():
            fail(path, ": empty or NA value in column ", col)
        spaced = x[x != x.str.strip(" \t\r\n")]
        if len(spaced) > 0:
            fail(path, ": spaces around a value in column ", col, ": ",
                 ", ".join(f'"{v}"' for v in dict.fromkeys(spaced)))
    return df[needed]


reads = read_text(READS_FILE, ["run", "sample", "fastq_1", "fastq_2"])
samples = read_text(SAMPLES_FILE, ["run", "sample", "geo_sample", "condition", "replicate"])
counts = read_text(COUNTS_FILE, ["file", "num_seqs"])
# run is the key: unique in both metadata tables
for path, df in [(READS_FILE, reads), (SAMPLES_FILE, samples)]:
    if not df["run"].is_unique:
        fail(path, ": run repeated: ", listed(df.loc[df["run"].duplicated(), "run"]))
# replicate: up to 9 digits, the same limit as the R script
bad = samples.loc[~samples["replicate"].str.fullmatch(r"[0-9]{1,9}"), "replicate"]
if len(bad) > 0:
    fail(SAMPLES_FILE, ": replicate is not a whole number of up to 9 digits: ", listed(bad))

# Read counts: one row per (run, mate), both mates for every run.
# Names like SRR..._1.fastq.gz; ( ) catch the run and mate
parts = counts["file"].str.extract(r"(?:^|/)(SRR[0-9]+)_([12])\.fastq\.gz$")
if parts.isna().any(axis=None):
    fail(COUNTS_FILE, ": file not named like SRR..._1.fastq.gz: ",
         listed(counts.loc[parts[0].isna(), "file"]))
# num_seqs: up to 15 digits, the limit the R script needs
bad = counts.loc[~counts["num_seqs"].str.fullmatch(r"[0-9]{1,15}"), "num_seqs"]
if len(bad) > 0:
    fail(COUNTS_FILE, ": num_seqs is not a whole number of up to 15 digits: ", listed(bad))
# run and mate from the name; num_seqs as whole numbers
counts = counts.assign(run=parts[0], mate=parts[1], num_seqs=counts["num_seqs"].astype("int64"))
# .duplicated(): a (run, mate) pair seen before is a repeat
twice = counts.loc[counts.duplicated(["run", "mate"])]
if len(twice) > 0:
    fail(COUNTS_FILE, ": counted more than once: ", listed(twice["run"] + "_" + twice["mate"]))
# The (run, mate) pairs present: a missing mate gets a message
have = set(zip(counts["run"], counts["mate"]))
gap = [f"{r}: read {m} count missing" for r in sorted(set(counts["run"])) for m in "12" if (r, m) not in have]
if gap:
    fail("; ".join(gap))
# One row per run; flatten the column names to file_1, ...
wide = counts.pivot(index="run", columns="mate", values=["file", "num_seqs"])
wide.columns = [f"{value}_{mate}" for value, mate in wide.columns]
wide = wide.reset_index()

# The two metadata tables: the same runs, the same sample labels.
# Outer, one-to-one merge; indicator: runs unmatched on a side
both = reads.merge(samples, on="run", how="outer", suffixes=("_reads", "_samples"),
                   validate="one_to_one", indicator=True)
only_reads = both.loc[both["_merge"] == "left_only", "run"]
only_samples = both.loc[both["_merge"] == "right_only", "run"]
if len(only_reads) + len(only_samples) > 0:
    fail("runs differ between the metadata tables\n  only in ", READS_FILE, ": ", listed(only_reads),
         "\n  only in ", SAMPLES_FILE, ": ", listed(only_samples))
# Then the sample labels must agree
meta = both.drop(columns="_merge")
if (meta["sample_reads"] != meta["sample_samples"]).any():
    fail("sample labels differ between the metadata tables for run(s) ",
         listed(meta.loc[meta["sample_reads"] != meta["sample_samples"], "run"]))

# Read counts: exactly the metadata's runs, from the listed files.
# Both ways; runs with metadata but no counts: what to run
cover = meta.merge(wide, on="run", how="outer", validate="one_to_one", indicator=True)
no_counts = cover.loc[cover["_merge"] == "left_only", "run"]
if len(no_counts) > 0:
    fail("runs without read counts in ", COUNTS_FILE, ": ", listed(no_counts),
         "\n  If you downloaded Chapter 10's runs: update src/01_count_reads.sh to Chapter 10's",
         "\n  version (section \"Job arrays\"), then run: pixi run bash src/01_count_reads.sh")
extra = cover.loc[cover["_merge"] == "right_only", "run"]
if len(extra) > 0:
    fail(COUNTS_FILE, ": runs not in the metadata: ", listed(extra))
table = cover.drop(columns="_merge")
# Counted files must be the ones reads.tsv lists for each run
wrong = (table["file_1"] != table["fastq_1"]) | (table["file_2"] != table["fastq_2"])
if wrong.any():
    fail("read counts come from other files than ", READS_FILE, " lists, for run(s) ",
         listed(table.loc[wrong, "run"]))
# Those files must exist, and read 1 must equal read 2
fastqs = list(table["fastq_1"]) + list(table["fastq_2"])
gone = [f for f in fastqs if not Path(f).exists()]
if gone:
    fail("FASTQ files in ", READS_FILE, " not found: ", listed(gone))
if (table["num_seqs_1"] != table["num_seqs_2"]).any():
    fail("read 1 and read 2 counts differ for run(s) ",
         listed(table.loc[table["num_seqs_1"] != table["num_seqs_2"], "run"]))

# Write via a temporary name; report once the file is in place.
# Fixed column order, counts as whole numbers, sorted by run
out = pd.DataFrame({"run": table["run"], "sample": table["sample_samples"],
                    "geo_sample": table["geo_sample"], "condition": table["condition"],
                    "replicate": table["replicate"].astype("int64"),
                    "reads_1": table["num_seqs_1"].astype("int64"),
                    "reads_2": table["num_seqs_2"].astype("int64")}).sort_values("run")
Path(OUT_FILE).parent.mkdir(parents=True, exist_ok=True)
# A temporary name in the same folder, with the process number
# (os.getpid()), so two runs at once never share it
tmp = Path(f"{OUT_FILE}.{os.getpid()}.tmp")
# lineterminator="\n": Linux line endings on every system
out.to_csv(tmp, sep="\t", index=False, na_rep="NA", lineterminator="\n")
# If the rename fails: delete the temporary file and stop
try:
    tmp.replace(OUT_FILE)
except OSError:
    tmp.unlink()
    fail("could not replace ", OUT_FILE)
# The summary line: reached only if every check passed
n, k = len(out), out["sample"].nunique()
print(f"run table: {n} run{'' if n == 1 else 's'}, {k} sample label{'' if k == 1 else 's'}; "
      "every run has metadata and read counts; read 1 = read 2 for every run")
print(f"wrote {OUT_FILE}")
