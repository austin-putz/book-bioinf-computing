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
READS_FILE = "data/meta/reads.tsv"
SAMPLES_FILE = "data/meta/samples.tsv"
COUNTS_FILE = "results/read_counts.tsv"
OUT_FILE = "results/run_table.tsv"


def fail(*parts):
    print("run_table: " + "".join(str(p) for p in parts), file=sys.stderr)
    sys.exit(1)


def listed(values):
    return ", ".join(dict.fromkeys(values)) or "none"


def read_text(path, needed):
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
    n_fields = [line.count("\t") + 1 for line in lines]
    ragged = [str(i) for i, n in enumerate(n_fields, start=1) if n != n_fields[0]]
    if ragged:
        fail(path, ": line(s) ", listed(ragged), " do not have ", n_fields[0], " fields")
    df = pd.read_csv(path, sep="\t", dtype=str, keep_default_na=False, na_values=[])
    missing = [c for c in needed if c not in df.columns]
    if missing:
        fail(path, ": missing column(s) ", listed(missing))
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
for path, df in [(READS_FILE, reads), (SAMPLES_FILE, samples)]:
    if not df["run"].is_unique:
        fail(path, ": run repeated: ", listed(df.loc[df["run"].duplicated(), "run"]))
bad = samples.loc[~samples["replicate"].str.fullmatch(r"[0-9]{1,9}"), "replicate"]
if len(bad) > 0:
    fail(SAMPLES_FILE, ": replicate is not a whole number of up to 9 digits: ", listed(bad))

# Read counts: one row per (run, mate), both mates for every run.
parts = counts["file"].str.extract(r"(?:^|/)(SRR[0-9]+)_([12])\.fastq\.gz$")
if parts.isna().any(axis=None):
    fail(COUNTS_FILE, ": file not named like SRR..._1.fastq.gz: ",
         listed(counts.loc[parts[0].isna(), "file"]))
bad = counts.loc[~counts["num_seqs"].str.fullmatch(r"[0-9]{1,15}"), "num_seqs"]
if len(bad) > 0:
    fail(COUNTS_FILE, ": num_seqs is not a whole number of up to 15 digits: ", listed(bad))
counts = counts.assign(run=parts[0], mate=parts[1], num_seqs=counts["num_seqs"].astype("int64"))
twice = counts.loc[counts.duplicated(["run", "mate"])]
if len(twice) > 0:
    fail(COUNTS_FILE, ": counted more than once: ", listed(twice["run"] + "_" + twice["mate"]))
have = set(zip(counts["run"], counts["mate"]))
gap = [f"{r}: read {m} count missing" for r in sorted(set(counts["run"])) for m in "12" if (r, m) not in have]
if gap:
    fail("; ".join(gap))
wide = counts.pivot(index="run", columns="mate", values=["file", "num_seqs"])
wide.columns = [f"{value}_{mate}" for value, mate in wide.columns]
wide = wide.reset_index()

# The two metadata tables: the same runs, and the same sample label for each.
both = reads.merge(samples, on="run", how="outer", suffixes=("_reads", "_samples"),
                   validate="one_to_one", indicator=True)
only_reads = both.loc[both["_merge"] == "left_only", "run"]
only_samples = both.loc[both["_merge"] == "right_only", "run"]
if len(only_reads) + len(only_samples) > 0:
    fail("runs differ between the metadata tables\n  only in ", READS_FILE, ": ", listed(only_reads),
         "\n  only in ", SAMPLES_FILE, ": ", listed(only_samples))
meta = both.drop(columns="_merge")
if (meta["sample_reads"] != meta["sample_samples"]).any():
    fail("sample labels differ between the metadata tables for run(s) ",
         listed(meta.loc[meta["sample_reads"] != meta["sample_samples"], "run"]))

# The read counts: exactly the metadata's runs, from the files reads.tsv lists.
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
wrong = (table["file_1"] != table["fastq_1"]) | (table["file_2"] != table["fastq_2"])
if wrong.any():
    fail("read counts come from other files than ", READS_FILE, " lists, for run(s) ",
         listed(table.loc[wrong, "run"]))
fastqs = list(table["fastq_1"]) + list(table["fastq_2"])
gone = [f for f in fastqs if not Path(f).exists()]
if gone:
    fail("FASTQ files in ", READS_FILE, " not found: ", listed(gone))
if (table["num_seqs_1"] != table["num_seqs_2"]).any():
    fail("read 1 and read 2 counts differ for run(s) ",
         listed(table.loc[table["num_seqs_1"] != table["num_seqs_2"], "run"]))

# Write through a temporary name; report only when the file is in place.
out = pd.DataFrame({"run": table["run"], "sample": table["sample_samples"],
                    "geo_sample": table["geo_sample"], "condition": table["condition"],
                    "replicate": table["replicate"].astype("int64"),
                    "reads_1": table["num_seqs_1"].astype("int64"),
                    "reads_2": table["num_seqs_2"].astype("int64")}).sort_values("run")
Path(OUT_FILE).parent.mkdir(parents=True, exist_ok=True)
tmp = Path(f"{OUT_FILE}.{os.getpid()}.tmp")
out.to_csv(tmp, sep="\t", index=False, na_rep="NA", lineterminator="\n")
try:
    tmp.replace(OUT_FILE)
except OSError:
    tmp.unlink()
    fail("could not replace ", OUT_FILE)
n, k = len(out), out["sample"].nunique()
print(f"run table: {n} run{'' if n == 1 else 's'}, {k} sample label{'' if k == 1 else 's'}; "
      "every run has metadata and read counts; read 1 = read 2 for every run")
print(f"wrote {OUT_FILE}")
