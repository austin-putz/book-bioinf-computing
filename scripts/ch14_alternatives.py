#!/usr/bin/env python3
# ch14_alternatives.py ---------------------------------------------------------
# Checks the Python rows of Chapter 14's Alternatives boxes (tbl-alt-read,
# tbl-alt-join). It writes the chapter's toy files (the same lines as the
# chapter's printf) to a temporary folder, so it needs no project folder.
# Run it in the alternatives environment, not the book's:
#
#   pixi run --manifest-path scripts/alternatives/pixi.toml \
#     python scripts/ch14_alternatives.py
#
# Stops at the first value that differs from the box.
# Run 2026-12-17 on osx-64: Python 3.12, pandas 3.1.2, Polars 2.2.0.
# Code: MIT (LICENSE-CODE).

import os
import sys
import tempfile

import pandas as pd
import polars as pl

os.chdir(tempfile.mkdtemp(prefix="ch14alt-"))
os.mkdir("ch14")


def write(path, lines):
    with open(path, "w") as f:
        f.write("\n".join(lines) + "\n")


def tsv(words):
    return [f"{a}\t{b}" for a, b in zip(words[0::2], words[1::2])]


write("ch14/ids.csv", ["id,WT-REP1", "00123,10", "00456,", "00789,30",
                       "00456 ,n/a", "NA,12", ",7"])
write("ch14/ids_num.csv", ["id,WT-REP1", "00123,10", "00456,5", "00789,30"])
write("ch14/runs.tsv", tsv(["run", "sample", "run1", "WT_REP1", "run2", "WT_rep2",
                            "run3", "KO_REP1", "run4", "KO_REP2"]))
write("ch14/conditions.tsv", tsv(["sample", "condition", "WT_REP1", "wild_type",
                                  "WT_REP1", "wild_type", "WT_REP2", "wild_type",
                                  "KO_REP1", "knockout", "KO_REP2", "knockout"]))


def check(what, got, want):
    print(f"{what:55} {got!r}")
    if got != want:
        sys.exit(f"differs from the box: {what} (expected {want!r})")


print("=== tbl-alt-read: pandas read_table()")
t = pd.read_table("ch14/runs.tsv")
c = pd.read_csv("ch14/runs.tsv", sep="\t")
check("read_table equals read_csv(sep='\\t')", t.equals(c), True)
check("read_table: columns", list(t.columns), ["run", "sample"])

print("=== tbl-alt-read: Polars read_csv()")
p = pl.read_csv("ch14/ids.csv")
check("pl.read_csv: id type", str(p["id"].dtype), "String")
check("pl.read_csv: ids (NA text, space kept)", p["id"].to_list(),
      ["00123", "00456", "00789", "00456 ", "NA", None])
check("pl.read_csv: counts (n/a text)", p["WT-REP1"].to_list(),
      ["10", None, "30", "n/a", "12", "7"])
check("pl.read_csv: column names", p.columns, ["id", "WT-REP1"])
pn = pl.read_csv("ch14/ids_num.csv")
check("pl.read_csv, all-numeric IDs: id type", str(pn["id"].dtype), "Int64")
check("pl.read_csv, all-numeric IDs: ids", pn["id"].to_list(), [123, 456, 789])
po = pl.read_csv("ch14/ids_num.csv", schema_overrides={"id": pl.String})
check("schema_overrides: ids", po["id"].to_list(), ["00123", "00456", "00789"])

print("=== tbl-alt-join: Polars join()")
runs = pl.read_csv("ch14/runs.tsv", separator="\t")
conditions = pl.read_csv("ch14/conditions.tsv", separator="\t")
j = runs.join(conditions, on="sample", how="left", maintain_order="left")
check("left join, maintain_order='left': rows", j.height, 5)
check("left join: run", j["run"].to_list(), ["run1", "run1", "run2", "run3", "run4"])
check("how='anti': runs without a partner",
      runs.join(conditions, on="sample", how="anti")["run"].to_list(), ["run2"])
try:
    runs.join(conditions, on="sample", how="left", validate="m:1")
    stopped = False
except pl.exceptions.ComputeError:
    stopped = True
check("validate='m:1' stops on the repeated WT_REP1", stopped, True)

print("\nAll Python values match the boxes.")
