#!/usr/bin/env python3
# ch13_values.py --------------------------------------------------------------
# Rebuilds every value Chapter 13 (Python essentials) shows, and its plot
# (fig-quality-hist), from the yeast nf-core/rnaseq test data, pinned to one
# commit of nf-core/test-datasets (testdata-url in _variables.yml).
#
#   pixi run python scripts/ch13_values.py [workdir]
#
# Run from the book repo. In [workdir] (default: a new temporary folder) it
# builds a stand-in project folder: downloads the four input files, rebuilds
# results/read_counts.tsv and results/gtf_feature_counts.tsv the way
# Chapters 3 and 8 do, then
#
#   1. prints the values of sections 2 and 4-8 (the "# ->" comments and
#      captured outputs in the chapter);
#   2. runs scripts/ch13_read_quality.py, the reader's
#      src/05_read_quality.py byte for byte, as the chapter tells readers
#      to (Outcome check, the _2 adaptation, MAX_READS = 1000, the three
#      breakages, the empty-input exit), and checks GC against seqkit;
#   3. copies the script's PNG to figures/quality-hist.png.
#
# Tracebacks print the real paths of the work folder and the environment;
# they are replaced by /home/you/bioinf-computing and its .pixi/envs/default,
# the paths the chapter shows.
#
# Needs the book environment (setup/pixi.toml): Python, pandas, matplotlib,
# seaborn, biopython, pysam, and seqkit:
#   pixi run --manifest-path setup/pixi.toml python scripts/ch13_values.py
# Run 2026-12-09 on osx-64: Python 3.12.16, pandas 3.1.2, Biopython 1.88,
# pysam 0.24.1, matplotlib 3.11.2, seaborn 0.13.2. The line numbers inside
# pandas in the KeyError traceback depend on the pandas version: after the
# lock changes, compare them with the chapter and fig-traceback-anatomy.
#
# Inputs and checksums: data/README.md. Code: MIT (LICENSE-CODE).

import gzip
import hashlib
import math
import os
import re
import shutil
import subprocess
import sys
import tempfile
import urllib.request
from pathlib import Path

BASE = "https://raw.githubusercontent.com/nf-core/test-datasets/9dd6d014f560e182047992834a8d267214fbccd1"
INPUTS = {
    "data/raw/SRR6357070_1.fastq.gz": "testdata/GSE110004/SRR6357070_1.fastq.gz",
    "data/raw/SRR6357070_2.fastq.gz": "testdata/GSE110004/SRR6357070_2.fastq.gz",
    "data/ref/genes.gtf.gz": "reference/genes.gtf.gz",
    "data/meta/samplesheet_upstream.csv": "samplesheet/v3.10/samplesheet_test.csv",
}
BOOK = Path(__file__).resolve().parent.parent
SHOWN = "/home/you/bioinf-computing"


def heading(text):
    print(f"\n=== {text}", flush=True)


def run(cmd, work, **kw):
    """Run a command in the work folder; print its output with the path replaced."""
    p = subprocess.run(cmd, cwd=work, capture_output=True, text=True, **kw)
    out = (p.stdout + p.stderr).replace(sys.prefix, f"{SHOWN}/.pixi/envs/default")
    out = out.replace(str(work), SHOWN)
    print(out, end="")
    print(f"[exit status {p.returncode}]")
    return p


def setup(work):
    heading("inputs from the pinned commit")
    for dest, src in INPUTS.items():
        path = work / dest
        path.parent.mkdir(parents=True, exist_ok=True)
        if not path.exists():
            urllib.request.urlretrieve(f"{BASE}/{src}", path)
        print(hashlib.md5(path.read_bytes()).hexdigest(), dest)
    for d in ("results", "src", "ch13"):
        (work / d).mkdir(exist_ok=True)
    # Chapter 3 / Chapter 8's way
    with open(work / "results/read_counts.tsv", "w") as fh:
        subprocess.run(["seqkit", "stats", "-T", "data/raw/SRR6357070_1.fastq.gz",
                        "data/raw/SRR6357070_2.fastq.gz"], cwd=work, stdout=fh,
                       stderr=subprocess.DEVNULL, check=True)
    subprocess.run(
        "{ printf 'feature\\tcount\\n'; gunzip -c data/ref/genes.gtf.gz | cut -f3 | sort |"
        " uniq -c | sort -k1,1nr | awk -v OFS='\\t' '{print $2, $1}'; } > results/gtf_feature_counts.tsv",
        shell=True, cwd=work, check=True, executable="/bin/bash")
    (work / "ch13/toy_counts.csv").write_text("id,count\n00123,10\n00456,\n00789,30\n")
    print((work / "results/read_counts.tsv").read_text(), end="")


def show(label, f):
    try:
        print(f"{label:30s} -> {f()!r}")
    except Exception as e:  # the chapter shows the error type and message
        print(f"{label:30s} -> {type(e).__name__}: {e}")


def values(work):
    import statistics
    import warnings

    import numpy as np
    import pandas as pd
    import pysam
    from Bio import SeqIO
    from Bio.SeqUtils import gc_fraction

    os.chdir(work)
    heading("section 2: hello.py run by python and by bash")
    (work / "ch13/hello.py").write_text("n_reads = 200000 // 4\nn_reads\n")
    run([sys.executable, "ch13/hello.py"], work)
    run(["bash", "ch13/hello.py"], work)

    heading("sections 4 and 5")
    run_id = "SRR6357070"
    show("len(run)", lambda: len(run_id))
    show("removesuffix", lambda: "SRR6357070_1.fastq.gz".removesuffix(".fastq.gz"))
    show("round(35.21487, 2)", lambda: round(35.21487, 2))
    show("re.search", lambda: re.search(r"^SRR[0-9]+", run_id))
    show("type(50000)", lambda: type(50000))
    show("200000 / 4", lambda: 200000 / 4)
    show("200000 // 4", lambda: 200000 // 4)
    show('"50000" + 1', lambda: "50000" + 1)
    show('int("50,000")', lambda: int("50,000"))
    show("0.1 + 0.2", lambda: 0.1 + 0.2)
    show("0.1 + 0.2 == 0.3", lambda: 0.1 + 0.2 == 0.3)
    show("math.isclose", lambda: math.isclose(0.1 + 0.2, 0.3))
    show("nan == nan", lambda: float("nan") == float("nan"))
    show("np.isclose(1e-10, 2e-10)", lambda: bool(np.isclose(1e-10, 2e-10)))

    heading("section 6")
    show("[10, 20] * 2", lambda: [10, 20] * 2)
    sample_of = {"SRR6357070": "WT_REP1"}
    show('sample_of["SRR0000000"]', lambda: sample_of["SRR0000000"])

    heading("section 7")
    rc = pd.read_csv("results/read_counts.tsv", sep="\t")
    print("shape", rc.shape)
    print(rc.dtypes.to_string())
    print(rc.loc[rc["num_seqs"] == 50000, ["file", "num_seqs"]])
    sheet = pd.read_csv("data/meta/samplesheet_upstream.csv")
    print("sheet", sheet.shape, "is_unique:", sheet["sample"].is_unique,
          "missing fastq_2:", sheet["fastq_2"].isna().sum())
    print(sheet["sample"].value_counts().to_string())
    res = pd.DataFrame({"gene": ["g1", "g2", "g3", "g4"],
                        "padj": [0.01, float("nan"), 0.20, 0.03]})
    print(res.loc[res["padj"].notna() & (res["padj"] < 0.05)])
    cols = ["seqname", "source", "feature", "start", "end", "score", "strand", "frame", "attribute"]
    gtf = pd.read_csv("data/ref/genes.gtf.gz", sep="\t", comment="#", header=None, names=cols)
    mine = gtf["feature"].value_counts().sort_index()
    shell = pd.read_csv("results/gtf_feature_counts.tsv", sep="\t",
                        index_col="feature")["count"].sort_index()
    print("gtf", gtf.shape, "| mine.equals(shell):", mine.equals(shell))
    tx = gtf["feature"] == "transcript"
    gtf.loc[tx, "genomic_span_bp"] = gtf.loc[tx, "end"] - gtf.loc[tx, "start"] + 1
    print(gtf.loc[tx, "genomic_span_bp"].describe().round(1).to_string())
    with warnings.catch_warnings(record=True) as caught:
        warnings.simplefilter("always")
        gtf[gtf["feature"] == "transcript"]["score"] = 0
    print("chained assignment:", [f"{w.category.__name__}" for w in caught])
    toy = "ch13/toy_counts.csv"
    print("toy default:", pd.read_csv(toy)["count"].tolist(),
          "| Int64:", pd.read_csv(toy, dtype={"count": "Int64"})["count"].tolist(),
          "| id:", pd.read_csv(toy)["id"].tolist())

    heading("section 8")
    path = "data/raw/SRR6357070_1.fastq.gz"
    with gzip.open(path, "rt") as handle:
        first = next(SeqIO.parse(handle, "fastq"))
    print(first.id, "|", first.description, "|", len(first.seq))
    print(first.seq[:20], first.letter_annotations["phred_quality"][:20])
    n, quals, gcs = 0, [], []
    with gzip.open(path, "rt") as handle:
        for record in SeqIO.parse(handle, "fastq"):
            n += 1
            quals.append(statistics.mean(record.letter_annotations["phred_quality"]))
            gcs.append(gc_fraction(record.seq))
    print(n, round(statistics.mean(quals), 2), "min", round(min(quals), 2),
          "max", round(max(quals), 2), "GC", round(statistics.mean(gcs), 6))
    gc = called = other = other_reads = 0
    with gzip.open(path, "rt") as handle:
        for record in SeqIO.parse(handle, "fastq"):
            s = str(record.seq).upper()
            k = sum(s.count(b) for b in "ACGT")
            gc += s.count("G") + s.count("C")
            called += k
            other += len(s) - k
            other_reads += len(s) > k
    print(f"pooled GC {100 * gc / called:.4f}% vs mean of fractions"
          f" {100 * statistics.mean(gcs):.4f}%; non-ACGT bases {other} in {other_reads} reads")
    with pysam.FastxFile(path) as fh:
        r = next(iter(fh))
    print("pysam:", r.name, len(r.sequence), r.quality[:10])


def gzip_lines(path, n):
    """The first n lines of a gzip file, as text."""
    with gzip.open(path, "rt") as fh:
        return "".join(next(fh) for _ in range(n))


def script_runs(work):
    script = work / "src/05_read_quality.py"
    original = (BOOK / "scripts/ch13_read_quality.py").read_text()

    def use(old, new):
        assert original.count(old) == 1, old
        script.write_text(original.replace(old, new))

    py = [sys.executable, "src/05_read_quality.py"]
    heading("section 10: the Outcome check")
    script.write_text(original)
    run(py, work)
    tsv = work / "results/read_quality_SRR6357070_1.tsv"
    print(sum(1 for _ in open(tsv)), "lines; md5", hashlib.md5(tsv.read_bytes()).hexdigest())
    shutil.copy(work / "results/read_quality_SRR6357070_1.png", BOOK / "figures/quality-hist.png")
    print("copied the PNG to figures/quality-hist.png")

    heading("adapt: SRR6357070_2")
    use('"data/raw/SRR6357070_1.fastq.gz"', '"data/raw/SRR6357070_2.fastq.gz"')
    run(py, work)
    heading("quick test: MAX_READS = 1000")
    use("MAX_READS = None\n", "MAX_READS = 1000\n")
    run(py, work)
    print("full TSV kept:", sum(1 for _ in open(tsv)), "lines; md5",
          hashlib.md5(tsv.read_bytes()).hexdigest())
    for f in sorted((work / "results").glob("*_first1000.*")):
        f.unlink()
    heading("MAX_READS = 1 on a file whose second record is truncated")
    good = gzip_lines(work / "data/raw/SRR6357070_1.fastq.gz", 4)
    trunc = work / "ch13/truncated.fastq.gz"
    with gzip.open(trunc, "wt") as fh:
        fh.write(good + "@broken\nACGT\n")
    s1 = original.replace("MAX_READS = None\n", "MAX_READS = 1\n")
    script.write_text(s1.replace('"data/raw/SRR6357070_1.fastq.gz"', '"ch13/truncated.fastq.gz"'))
    run(py, work)
    for f in sorted((work / "results").glob("read_quality_truncated*")):
        f.unlink()
    heading("break (a): misspelled path")
    use('"data/raw/SRR6357070_1.fastq.gz"', '"data/raw/SRR6357070_3.fastq.gz"')
    run(py, work)
    heading("break (b): wrong column name")
    use("table['mean_quality'].mean()", "table['Mean_quality'].mean()")
    run(py, work)
    heading("break (c): misspelled import")
    use("from Bio import SeqIO\n", "from Bio import SeqIo\n")
    run(py, work)
    heading("an empty input file")
    empty = work / "ch13/empty.fastq.gz"
    subprocess.run(f"printf '' | gzip > {empty}", shell=True, check=True)
    use('"data/raw/SRR6357070_1.fastq.gz"', '"ch13/empty.fastq.gz"')
    run(py, work)

    heading("restore, rerun, and check GC against seqkit")
    script.write_text(original)
    run(py, work)
    print("md5", hashlib.md5(tsv.read_bytes()).hexdigest())
    import pandas as pd
    sk = subprocess.run(["seqkit", "fx2tab", "-n", "-i", "-g", "data/raw/SRR6357070_1.fastq.gz"],
                        cwd=work, capture_output=True, text=True, check=True).stdout
    rows = [line.split("\t")[:2] for line in sk.splitlines()]
    seqkit_gc = pd.DataFrame(rows, columns=["read_id", "gc_pct"]).astype({"gc_pct": float})
    mine = pd.read_csv(tsv, sep="\t")
    both = mine.merge(seqkit_gc, on="read_id", how="outer", indicator=True)
    diff = (100 * both["gc_fraction"] - both["gc_pct"]).abs()
    print("rows", len(mine), len(seqkit_gc), "| matched", (both["_merge"] == "both").sum(),
          "| beyond seqkit's rounding (0.005):", (diff > 0.005 + 1e-9).sum())


def main():
    work = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(tempfile.mkdtemp(prefix="ch13-values-"))
    work = work.resolve()
    work.mkdir(parents=True, exist_ok=True)
    print("work folder:", work)
    setup(work)
    values(work)
    script_runs(work)


if __name__ == "__main__":
    main()
