---
title: "Chapter 13: Hands-on checks for Austin"
subtitle: "What to run on WSL, Nova, SCINet (Ceres, Atlas), in VS Code, and in Open OnDemand"
date: 2026-11-24
---

These are the checks the Chapter 13 plan (`chapter_13.md`, *Checks to
capture*) needs from machines and programs I can't drive from here:
WSL, the clusters, VS Code's Python and Jupyter extensions, and Open
OnDemand. Everything that runs in a terminal on this Mac I ran myself
(below), so the Mac part is VS Code only.

**What is already done**, so you don't repeat it:

- **All four terminal blocks ran on the Intel Mac** (2026-11-24, here,
  in a scratch copy of the check folder; pixi 0.84.2, warm cache).
  Results:
  - **Environment:** adding pandas, matplotlib, seaborn, biopython,
    pysam, ipykernel to the book environment grows `.pixi` from 1.1 GB
    (12,001 files) to 1.5 GB (33,045 files). Install from a warm cache
    3.8 s; `pixi add` 5.3 s. Versions: Python 3.12.16, pandas 3.1.1,
    numpy 2.5.5, matplotlib 3.11.2, seaborn 0.13.2, Biopython 1.88,
    **pysam 0.24.0** (osx-64; the plan says 0.24.1, so Linux may
    differ), ipykernel 7.4.0. OpenBLAS 0.3.34 (OpenMP build) comes in
    with numpy.
  - **Other Pythons on this Mac:** python.org's 3.13.2
    (`/Library/Frameworks/…`, also as `/usr/local/bin/python3`) and
    Xcode's 3.9.6 (`/usr/bin/python3`). None has Biopython, so
    `from Bio import SeqIO` gives `ModuleNotFoundError: No module named
    'Bio'` (the §3 example, captured). **None is marked
    externally-managed** (no Homebrew Python here), so the PEP 668
    message has to come from WSL (Part 1). The pixi Python is not
    marked either: `pip install` inside `pixi run` would write into
    `.pixi/`.
  - **Chapter values (Block B):** every *checked* number in the plan
    reproduced (counts, shapes, `(2, 8)` dtypes with `str`, the
    sample sheet's `(7, 4)`/`False`/`3`, the `padj` rows 0 and 3,
    `[10, <NA>, 30]`, 50,000 reads, 35.212136, min 15.86, max 36.80,
    GC 0.402517, first record). New captures: `"50000" + 1` →
    `TypeError: can only concatenate str (not "int") to str`;
    `int("50,000")` → `ValueError: invalid literal for int() with base
    10: '50,000'`; `mine.equals(shell)` → **`True`** (both `int64`,
    both named `count`, index `feature`); `genomic_span_bp` over 124
    transcripts: min 73, median 795, mean 1,216.9, max 4,614; the
    chained assignment raises a `ChainedAssignmentError` **warning**
    (not an error) and leaves `gtf` unchanged; `bash hello.py` →
    `hello.py: line 1: n_reads: command not found` (twice), status 127;
    `pixi run python hello.py` prints nothing.
  - **The script (Block C):** a draft `src/05_read_quality.py` (in
    Block C) prints the Outcome line exactly; `wc -l` 50001; header
    `read_id mean_quality gc_fraction`; PNG 900 × 600; 8.9 s; peak
    memory 215 MB; reruns give the same TSV (MD5 `9400ad7b…`). `_2`:
    34.88 and 40.26%. `MAX_READS = 1000`: `1000 reads (first 1000
    reads only)`. GC matches seqkit for all 50,000 reads to seqkit's
    two decimals (largest gap 0.005 points, rounding).

**Things the Mac runs showed that change the plan** (folded into
`chapter_13.md` on 2026-11-24):

1. **Tracebacks show the script's full path**, e.g. `File
   "/Users/you/bioinf-computing/src/05_read_quality.py", line 32`, not
   `File "src/05_read_quality.py"` as the plan says (Python 3.9+
   makes the main script's path absolute). `fig-traceback-anatomy`
   should show it that way.
2. **The `KeyError` traceback is two tracebacks**: pandas' own
   `KeyError` (four frames inside pandas), then "The above exception
   was the direct cause of the following exception:", then a second
   traceback whose first frame is the reader's line 55. A good example
   for "find the frame naming your file", but longer than the plan
   implies.
3. **`numpy.show_config()` does not name OpenBLAS** for conda-forge's
   numpy: it says `blas 3.9.0` (the generic interface). `threadpoolctl`
   names the real library (`openblas`, OpenMP build) and its thread
   count. §11's "`numpy.show_config()` shows which library is used"
   needs rewording; Block D checks Linux.
4. **The toy table needs all-numeric IDs** for "`00123` becomes `123`":
   one text ID in the column keeps the whole column as text.
5. **The FileNotFoundError run leaves the old outputs untouched** (same
   sizes and times), as the plan wants for the "failed rerun" point.

**What I do from here, not you:** Appendix A's SCINet and ISU guidance
on `pip install --user` and Python modules (their web pages), and the
Python render engine (check 11), which waits on Chapter 12's Decision 5.

**How to work.**

- Each machine has its own part. Do them in any order and skip what
  you can't do yet. Give me the results one part (or one block) at a
  time; I update the plan and this file after each.
- Everything runs in a throwaway folder, `ch13-checks`, its own small
  pixi workspace with its own copy of the test data. **Your real
  `~/bioinf-computing` project is never changed**: its `pixi.toml` and
  `pixi.lock` are copied, not edited.
  - Laptop and WSL: `~/bioinf-computing-checks/ch13-checks`.
  - Clusters: in project storage, never home (Chapter 10):
    `/work/<group>/<netid>/bioinf-computing-checks/ch13-checks` on Nova,
    `/project/<project>/<user>/bioinf-computing-checks/ch13-checks` on
    Ceres and Atlas. Blocks A–C run **inside an interactive job**;
    Blocks D–E on the login node (they only submit and read jobs).
  - Delete it at the end with `rm -r <that folder>`. If you also did
    the Chapter 12 checks, `bioinf-computing-checks` holds both; delete
    only `ch13-checks`.
- **Recording:** every block writes its output to
  `block<X>-<machine>.txt` next to the check folder. Paste those into
  the chat (or `scp` them back, Chapter 9). For the hand checks (VS
  Code, OnDemand), copy what you see, or take a screenshot. Replace
  user, group, and project names with `you`, `<group>`, `<project>` if
  you prefer.
- I'll give you ready-to-paste versions of the cluster commands with
  your real paths in the chat when you get to them; this file uses
  placeholders because it is committed.

**Priority** if time is short:

1. Mac Part 1: VS Code with the pixi Python, Run Python File, and the
   `# %%` cells (the plan's biggest unknowns).
2. WSL Part 2: Blocks A–C (Linux versions, the PEP 668 message) and VS
   Code through WSL.
3. Nova Part 3: Blocks A–C in a job, then the batch job and the thread
   check (Blocks D–E).
4. Ceres Part 4 (same), OnDemand on either cluster.
5. Atlas, only if Ceres showed something odd.

---

## The five shared blocks

Most parts run the same blocks. They are written out once here. Run
them in order: A makes the workspace the others use.

**First, once per terminal**, say where the check folder is and where
your book project is (each part below gives the lines for its
machine):

```bash
export CH13=~/bioinf-computing-checks/ch13-checks
export PROJECT=~/bioinf-computing
```

Every block starts with `cd "$CH13"`, so it does not matter where your
shell is when you paste it.

### Block A: build the check environment and measure it

One paste. It copies your project's environment files, adds the six
Python packages, and records time, size, file count, versions, and
every Python on the machine: which one has Biopython, which have pip,
and which are marked **externally managed** (PEP 668). For a marked
one it runs `pip install --user --dry-run`, which is refused before
anything is downloaded or installed; nothing is installed outside the
check folder.

```bash
mkdir -p "$CH13" && cd "$CH13" && {
h() { printf '\n=== %s\n' "$*"; }
h machine
hostname -s; uname -sm; grep PRETTY_NAME /etc/os-release 2>/dev/null || sw_vers 2>/dev/null
h pixi
pixi --version; echo "PIXI_CACHE_DIR=[$PIXI_CACHE_DIR]"
[ -f pixi.toml ] || cp "$PROJECT"/pixi.toml "$PROJECT"/pixi.lock . ||
  echo "no pixi.toml copied: set PROJECT to your bioinf-computing folder"
h "size before (the book environment as it is)"
time pixi install --locked 2>&1 | tail -n 2
du -sh .pixi; find .pixi -type f | wc -l
h "add the Chapter 13 packages"
time pixi add pandas matplotlib seaborn biopython pysam ipykernel 2>&1 | tail -n 6
# with the book's tools environment, pixi add updates pixi.toml and
# pixi.lock but installs later; install now so "size after" is real
time pixi install 2>&1 | tail -n 2
h "size after"
du -sh .pixi; find .pixi -type f | wc -l
h "versions"
pixi run python - <<'EOF'
import sys, platform
print("python", platform.python_version())
for name, mod in [("pandas", "pandas"), ("numpy", "numpy"), ("matplotlib", "matplotlib"),
                  ("seaborn", "seaborn"), ("biopython", "Bio"), ("pysam", "pysam"),
                  ("ipykernel", "ipykernel")]:
    m = __import__(mod)
    print(f"{name:11s} {m.__version__}")
EOF
h "which Python: inside pixi"
pixi run python -c 'import sys; print(sys.executable)'
pixi run bash -c 'type -a python python3'
pixi run python -c 'import os, sysconfig; print("EXTERNALLY-MANAGED in pixi env:", os.path.exists(os.path.join(sysconfig.get_path("stdlib"), "EXTERNALLY-MANAGED")))'
h "which Python: outside pixi"
type -a python python3 2>&1
for p in $(type -ap python3 | awk '!seen[$0]++'); do
  printf '\n-- %s\n' "$p"
  "$p" -I -c 'import sys; print(sys.version.split()[0], sys.executable)'
  "$p" -I -c 'from Bio import SeqIO' 2>&1 | tail -n 4
  "$p" -I -m pip --version 2>&1 | tail -n 1
  marker=$("$p" -I -c 'import os, sysconfig; print(os.path.join(sysconfig.get_path("stdlib"), "EXTERNALLY-MANAGED"))')
  if [ -f "$marker" ]; then
    echo "EXTERNALLY-MANAGED: yes ($marker)"
    "$p" -I -m pip install --user --dry-run --no-cache-dir biopython 2>&1 | head -n 12
  else
    echo "EXTERNALLY-MANAGED: no"
  fi
done
h "pixi list (the new packages)"
pixi list 2>/dev/null | grep -E '^(pandas|matplotlib |seaborn|biopython|pysam|ipykernel|numpy |scipy|statsmodels|libopenblas|mkl )'
} 2>&1 | tee "$CH13/../ch13-blockA-$(hostname -s).txt"
```

**Record:** `ch13-blockA-<machine>.txt`. It answers check 1 (time, size,
file count on this machine) and check 3 (`type -a python3`, the
`ModuleNotFoundError` from a Python without Biopython, the PEP 668
message).

### Block B: test data and the chapter's values

Downloads the four input files from the book's pinned commit (about
4.5 MB), rebuilds `results/read_counts.tsv` and
`results/gtf_feature_counts.tsv` the way Chapters 3 and 8 do, and runs
every value the chapter shows in §2 and §4–§8. On the Mac all of it
matched the plan (*What is already done*); on another machine it
confirms that the locked versions give the same output.

```bash
cd "$CH13" && {
h() { printf '\n=== %s\n' "$*"; }
T=https://raw.githubusercontent.com/nf-core/test-datasets/9dd6d014f560e182047992834a8d267214fbccd1
h "test data from the pinned commit (skipped if already here)"
mkdir -p data/raw data/ref data/meta results src jobs logs
for r in SRR6357070_1 SRR6357070_2; do
  [ -s data/raw/$r.fastq.gz ] || curl -fsSL -o data/raw/$r.fastq.gz "$T/testdata/GSE110004/$r.fastq.gz"
done
[ -s data/ref/genes.gtf.gz ] || curl -fsSL -o data/ref/genes.gtf.gz "$T/reference/genes.gtf.gz"
[ -s data/meta/samplesheet_upstream.csv ] ||
  curl -fsSL -o data/meta/samplesheet_upstream.csv "$T/samplesheet/v3.10/samplesheet_test.csv"
md5sum data/raw/*.fastq.gz data/ref/genes.gtf.gz data/meta/samplesheet_upstream.csv
h "Chapter 3/8 results, rebuilt here the chapters' way"
pixi run seqkit stats -T data/raw/SRR6357070_1.fastq.gz data/raw/SRR6357070_2.fastq.gz 2>/dev/null > results/read_counts.tsv
{ printf 'feature\tcount\n'
  gunzip -c data/ref/genes.gtf.gz | cut -f3 | sort | uniq -c | sort -k1,1nr |
    awk -v OFS='\t' '{print $2, $1}'; } > results/gtf_feature_counts.tsv
cat results/read_counts.tsv results/gtf_feature_counts.tsv
printf 'id,count\n00123,10\n00456,\n00789,30\n' > toy_counts.csv
h "bash and a bare expression (section 2)"
printf 'n_reads = 200000 // 4\nn_reads\n' > hello.py
echo "-- pixi run python hello.py (expect no output):"
pixi run python hello.py; echo "status $?"
echo "-- bash hello.py:"
bash hello.py; echo "status $?"
h "chapter values (sections 4-8)"
cat > values.py <<'EOF'
import gzip, math, re, statistics, traceback, warnings
import numpy as np
import pandas as pd
from Bio import SeqIO
from Bio.SeqUtils import gc_fraction
import pysam

def show(label, f):
    try:
        print(f"{label:28s} -> {f()!r}")
    except Exception:
        print(f"{label:28s} -> raised:")
        print("".join(traceback.format_exc().splitlines(True)[-3:]), end="")

print("-- section 4/5")
run = "SRR6357070"
show("len(run)", lambda: len(run))
show("removesuffix", lambda: "SRR6357070_1.fastq.gz".removesuffix(".fastq.gz"))
show("round(35.21487, 2)", lambda: round(35.21487, 2))
show("re.search", lambda: re.search(r"^SRR[0-9]+", run))
show('"50000" + 1', lambda: "50000" + 1)
show('int("50,000")', lambda: int("50,000"))
show("0.1 + 0.2", lambda: 0.1 + 0.2)
show("math.isclose", lambda: math.isclose(0.1 + 0.2, 0.3))
show("nan == nan", lambda: float("nan") == float("nan"))
show("np.isclose(1e-10, 2e-10)", lambda: bool(np.isclose(1e-10, 2e-10)))
print("-- section 6")
show("[10, 20] * 2", lambda: [10, 20] * 2)
sample_of = {"SRR6357070": "WT_REP1"}
show('sample_of["SRR0000000"]', lambda: sample_of["SRR0000000"])
print("-- section 7")
rc = pd.read_csv("results/read_counts.tsv", sep="\t")
print(rc.shape); print(rc.dtypes.to_string())
print(rc.loc[rc["num_seqs"] == 50000, ["file", "num_seqs"]])
sheet = pd.read_csv("data/meta/samplesheet_upstream.csv")
print("sheet", sheet.shape, "unique:", sheet["sample"].is_unique,
      "missing fastq_2:", sheet["fastq_2"].isna().sum())
print(sheet["sample"].value_counts().to_string())
res = pd.DataFrame({"gene": ["g1", "g2", "g3", "g4"],
                    "padj": [0.01, float("nan"), 0.20, 0.03]})
print(res.loc[res["padj"].notna() & (res["padj"] < 0.05)])
cols = ["seqname", "source", "feature", "start", "end", "score", "strand", "frame", "attribute"]
gtf = pd.read_csv("data/ref/genes.gtf.gz", sep="\t", comment="#", header=None, names=cols)
mine = gtf["feature"].value_counts().sort_index()
shell = pd.read_csv("results/gtf_feature_counts.tsv", sep="\t", index_col="feature")["count"].sort_index()
print("gtf", gtf.shape, "mine.equals(shell):", mine.equals(shell),
      "values equal:", (mine == shell).all())
print("mine:", mine.name, mine.index.name, mine.dtype, "| shell:", shell.name, shell.index.name, shell.dtype)
tx = gtf["feature"] == "transcript"
gtf.loc[tx, "genomic_span_bp"] = gtf.loc[tx, "end"] - gtf.loc[tx, "start"] + 1
print("genomic_span_bp:"); print(gtf.loc[tx, "genomic_span_bp"].describe().round(1).to_string())
with warnings.catch_warnings(record=True) as w:
    warnings.simplefilter("always")
    gtf[gtf["feature"] == "transcript"]["score"] = 0
    print("chained assignment warnings:", [f"{x.category.__name__}: {str(x.message)[:90]}" for x in w])
print("toy default:", pd.read_csv("toy_counts.csv")["count"].tolist(),
      "| Int64:", pd.read_csv("toy_counts.csv", dtype={"count": "Int64"})["count"].tolist(),
      "| id:", pd.read_csv("toy_counts.csv")["id"].tolist())
print("-- section 8")
path = "data/raw/SRR6357070_1.fastq.gz"
with gzip.open(path, "rt") as handle:
    first = next(SeqIO.parse(handle, "fastq"))
print(first.id, len(first.seq), first.letter_annotations["phred_quality"][:10])
n, q, gc = 0, [], []
with gzip.open(path, "rt") as handle:
    for rec in SeqIO.parse(handle, "fastq"):
        n += 1
        qq = rec.letter_annotations["phred_quality"]
        q.append(sum(qq) / len(qq)); gc.append(gc_fraction(rec.seq))
print(n, round(statistics.mean(q), 6), round(min(q), 2), round(max(q), 2), round(statistics.mean(gc), 6))
with pysam.FastxFile(path) as fh:
    r = next(iter(fh))
print("pysam:", r.name, len(r.sequence), r.quality[:10])
EOF
pixi run python values.py
} 2>&1 | tee "$CH13/../ch13-blockB-$(hostname -s).txt"
```

**Record:** `ch13-blockB-<machine>.txt`. Expected MD5s:
`d19f3c7a…` (`_1`), `d126cc66…` (`_2`), `504334f6…` (GTF),
`fb28ab0a…` (sheet). The traceback lines inside `values.py` will show
`show(...)` lines; that is my test harness, not what the chapter shows.

### Block C: the chapter's script, its breakages, and seqkit

Writes the draft `src/05_read_quality.py` (the version the chapter
will embed, about 55 lines), then runs the Outcome check, a rerun,
the `_2` adaptation, the `MAX_READS = 1000` test run, the three
breakages, and the seqkit cross-check. The breakages are made with
`sed` from a saved copy, so the script is restored at the end.

```bash
cd "$CH13" && {
h() { printf '\n=== %s\n' "$*"; }
mkdir -p src results
cat > src/05_read_quality.py <<'PYEOF'
#!/usr/bin/env python3
"""05_read_quality.py: per-read mean quality and GC for one FASTQ file.

Run from the project folder:  pixi run python src/05_read_quality.py
Input:   INPUT below (a gzipped FASTQ file)
Output:  results/read_quality_<run>.tsv  (read_id, mean_quality, gc_fraction)
         results/read_quality_<run>.png  (histogram of mean_quality)
"""
import gzip
from pathlib import Path

import matplotlib.pyplot as plt
import pandas as pd
import seaborn as sns
from Bio import SeqIO
from Bio.SeqUtils import gc_fraction

# ---- settings: edit these ----
INPUT = Path("data/raw/SRR6357070_1.fastq.gz")
OUTDIR = Path("results")
MAX_READS = None          # e.g. 1000 for a quick test run; None = all reads


def read_stats(record):
    """Return (read ID, mean base quality, GC fraction) for one read."""
    quals = record.letter_annotations["phred_quality"]
    return record.id, sum(quals) / len(quals), gc_fraction(record.seq)


run = INPUT.name.removesuffix(".fastq.gz")
rows = []
with gzip.open(INPUT, "rt") as handle:
    for record in SeqIO.parse(handle, "fastq"):
        if MAX_READS is not None and len(rows) >= MAX_READS:
            break
        rows.append(read_stats(record))

table = pd.DataFrame(rows, columns=["read_id", "mean_quality", "gc_fraction"])

OUTDIR.mkdir(exist_ok=True)
tsv = OUTDIR / f"read_quality_{run}.tsv"
png = OUTDIR / f"read_quality_{run}.png"
table.to_csv(tsv, sep="\t", index=False)

fig, ax = plt.subplots(figsize=(6, 4))
sns.histplot(x=table["mean_quality"], binwidth=1, color="#0072B2", ax=ax)
ax.set_xlabel("Mean base quality per read (Phred)")
ax.set_ylabel("Reads")
ax.set_title(INPUT.name)
fig.savefig(png, dpi=150)
plt.close(fig)

note = f" (first {MAX_READS} reads only)" if MAX_READS is not None else ""
print(f"{INPUT.name}: {len(table)} reads{note}; "
      f"mean of per-read mean base quality {table['mean_quality'].mean():.2f} (Phred); "
      f"mean per-read GC {100 * table['gc_fraction'].mean():.2f}%")
print(f"wrote {tsv} and {png}")
PYEOF
cp src/05_read_quality.py src/05_read_quality.py.orig
use() { sed "$1" src/05_read_quality.py.orig > src/05_read_quality.py; }
h "the Outcome check (fresh process, from the project folder)"
time pixi run python src/05_read_quality.py
wc -l results/read_quality_SRR6357070_1.tsv
head -3 results/read_quality_SRR6357070_1.tsv
file results/read_quality_SRR6357070_1.png
md5sum results/read_quality_SRR6357070_1.tsv
h "peak memory of one run"
pixi run python -c 'import runpy, resource, sys; runpy.run_path("src/05_read_quality.py"); r = resource.getrusage(resource.RUSAGE_SELF).ru_maxrss; print("max RSS MB:", round(r / (1024 * 1024 if sys.platform == "darwin" else 1024)))'
h "rerun gives the same TSV"
pixi run python src/05_read_quality.py >/dev/null && md5sum results/read_quality_SRR6357070_1.tsv
h "adapt: INPUT = SRR6357070_2"
use 's/SRR6357070_1.fastq.gz/SRR6357070_2.fastq.gz/'
pixi run python src/05_read_quality.py
wc -l results/read_quality_SRR6357070_2.tsv
h "quick test: MAX_READS = 1000"
use 's/^MAX_READS = None /MAX_READS = 1000 /'
pixi run python src/05_read_quality.py
wc -l results/read_quality_SRR6357070_1.tsv
h "break (a): misspelled path"
ls -l results/read_quality_SRR6357070_1.*
use 's/SRR6357070_1.fastq.gz/SRR6357070_3.fastq.gz/'
pixi run python src/05_read_quality.py; echo "status $?"
ls -l results/read_quality_SRR6357070_1.*
h "break (b): wrong column name in the summary step"
use "s/table\['mean_quality'\].mean()/table['Mean_quality'].mean()/"
pixi run python src/05_read_quality.py; echo "status $?"
h "break (c): misspelled import"
use 's/^from Bio import SeqIO$/from Bio import SeqIo/'
pixi run python src/05_read_quality.py; echo "status $?"
h "restore and rerun"
cp src/05_read_quality.py.orig src/05_read_quality.py
pixi run python src/05_read_quality.py
h "seqkit cross-check: read count and per-read GC"
pixi run seqkit stats -T data/raw/SRR6357070_1.fastq.gz 2>/dev/null
pixi run seqkit fx2tab -n -i -g data/raw/SRR6357070_1.fastq.gz > seqkit_gc.tsv
pixi run python - <<'EOF'
import pandas as pd
mine = pd.read_csv("results/read_quality_SRR6357070_1.tsv", sep="\t")
sk = pd.read_csv("seqkit_gc.tsv", sep="\t", header=None, names=["read_id", "gc_pct"])
both = mine.merge(sk, on="read_id", how="outer", indicator=True)
print("rows:", len(mine), len(sk), "| matched:", (both["_merge"] == "both").sum())
diff = (100 * both["gc_fraction"] - both["gc_pct"]).abs()
print("max |difference| (percentage points):", round(diff.max(), 4))
print("reads differing by more than seqkit's rounding (0.005):", (diff > 0.005 + 1e-9).sum())
EOF
} 2>&1 | tee "$CH13/../ch13-blockC-$(hostname -s).txt"
```

**Record:** `ch13-blockC-<machine>.txt`. Expected on every machine: the
summary line `… 50000 reads; mean of per-read mean base quality 35.21
(Phred); mean per-read GC 40.25%`, `50001`, the TSV MD5 `9400ad7b…`
(if it differs, the floats print differently there: tell me), three
tracebacks ending in `FileNotFoundError`, `KeyError: 'Mean_quality'`,
`ImportError: cannot import name 'SeqIo' from 'Bio'`, and `0`
differences beyond seqkit's rounding.

### Block D (clusters only): submit the batch job and the thread check

On the **login node**, after Blocks A–C. It adds `polars` and
`threadpoolctl` to the check folder only (the book environment does
not get them), writes two job scripts, deletes the `_1` results so the
job's output is fresh, and submits both jobs:

- `jobs/05_read_quality.sbatch`: the chapter's §11 job, as planned
  (1 CPU, `MPLBACKEND=Agg`, `pixi run python src/05_read_quality.py`).
- `jobs/threads.sbatch`: a 2-CPU job that prints what Python sees
  (`os.cpu_count()`, the CPUs the process may use), Polars' thread
  pool, and NumPy's maths library and its thread count, first with no
  limits and then with `POLARS_MAX_THREADS`, `OPENBLAS_NUM_THREADS`,
  `MKL_NUM_THREADS`, `OMP_NUM_THREADS` set from
  `$SLURM_CPUS_PER_TASK`.

On SCINet, first `export ACCOUNT=<project>` so both jobs get
`--account`; on Nova leave `ACCOUNT` unset.

```bash
cd "$CH13" && {
h() { printf '\n=== %s\n' "$*"; }
h "extra packages for the thread check (this check folder only)"
pixi add polars threadpoolctl 2>&1 | tail -n 2
mkdir -p jobs logs
cat > jobs/05_read_quality.sbatch <<'EOF'
#!/usr/bin/env bash
#SBATCH --job-name=05_read_quality
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=2G
#SBATCH --time=00:15:00
#SBATCH --output=logs/%x_%j.out
set -euo pipefail
export MPLBACKEND=Agg              # no screen in a batch job
echo "job ${SLURM_JOB_ID:-local} on $(hostname), started $(date)"
pixi run python src/05_read_quality.py
echo "job ${SLURM_JOB_ID:-local} finished $(date)"
EOF
cat > jobs/threads.sbatch <<'EOF'
#!/usr/bin/env bash
#SBATCH --job-name=threads
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=2
#SBATCH --mem=2G
#SBATCH --time=00:10:00
#SBATCH --output=logs/%x_%j.out
set -euo pipefail
probe() {
  pixi run python - <<'PY'
import os
import numpy, polars as pl
from threadpoolctl import threadpool_info
aff = len(os.sched_getaffinity(0)) if hasattr(os, "sched_getaffinity") else "n/a"
print("  os.cpu_count():", os.cpu_count(), "| CPUs this process may use:", aff)
print("  polars threads:", pl.thread_pool_size())
for d in threadpool_info():
    print(f"  {d['user_api']:7s} {d['internal_api']:9s} threads={d['num_threads']}  {d.get('threading_layer', '')}")
PY
}
echo "host $(hostname); SLURM_CPUS_PER_TASK=$SLURM_CPUS_PER_TASK; nproc=$(nproc)"
echo "-- no limits set:"
probe
echo "-- limits set from the job's CPUs:"
export POLARS_MAX_THREADS=$SLURM_CPUS_PER_TASK OPENBLAS_NUM_THREADS=$SLURM_CPUS_PER_TASK \
       MKL_NUM_THREADS=$SLURM_CPUS_PER_TASK OMP_NUM_THREADS=$SLURM_CPUS_PER_TASK
probe
echo "-- numpy's maths library (numpy.show_config):"
pixi run python -c 'import numpy; b = numpy.show_config(mode="dicts")["Build Dependencies"]["blas"]; print("  blas:", b.get("name"), b.get("version"))'
EOF
rm -f results/read_quality_SRR6357070_1.*
h "submit"
sbatch ${ACCOUNT:+--account="$ACCOUNT"} jobs/05_read_quality.sbatch
sbatch ${ACCOUNT:+--account="$ACCOUNT"} jobs/threads.sbatch
} 2>&1 | tee "$CH13/../ch13-blockD-$(hostname -s).txt"
```

### Block E (clusters only): read the jobs back

When `squeue -u $USER` no longer lists them (a minute or two):

```bash
cd "$CH13" && {
h() { printf '\n=== %s\n' "$*"; }
h "jobs"
sacct -u "$USER" -S today -n -X --name=05_read_quality,threads \
  --format=JobID%12,JobName%16,State%12,ExitCode,Elapsed,AllocCPUS,ReqMem,MaxRSS
h "05_read_quality: log and result"
cat "$(ls -t logs/05_read_quality_*.out | head -n 1)"
wc -l results/read_quality_SRR6357070_1.tsv
head -3 results/read_quality_SRR6357070_1.tsv
md5sum results/read_quality_SRR6357070_1.tsv
h "threads: log"
cat "$(ls -t logs/threads_*.out | head -n 1)"
} 2>&1 | tee "$CH13/../ch13-blockE-$(hostname -s).txt"
```

**Record:** `ch13-blockD-<machine>.txt` and `ch13-blockE-<machine>.txt`. They
answer check 9: `COMPLETED` **and** a 50,001-line TSV with the Mac's
MD5; `MaxRSS` for a 2G request; and whether, in a 2-CPU job,
`os.cpu_count()` shows the whole node while the "may use" number shows
2, and whether Polars and OpenBLAS start one thread per node core
until the limits are set.

---

## Part 1: the Mac (Intel, iTerm2): VS Code only

Needs: VS Code with the **Python** extension (Chapter 2's table). About
30 minutes. The terminal blocks are done (above), but VS Code needs a
real folder to open, so first make one (2 minutes; the cache is warm):

```bash
export CH13=~/bioinf-computing-checks/ch13-checks
export PROJECT=~/bioinf-computing
```

then paste **Blocks A, B, C** (send me the files only if something
differs from *What is already done*).

### 1.1 Interpreter and Run Python File

1. VS Code → **File → Open Folder** → `~/bioinf-computing-checks/ch13-checks`.
2. Before choosing anything, open `src/05_read_quality.py` and look at
   the Python version shown in the bottom-right status bar (or the
   **Python** item there). **Record:** what it says. Did the extension
   pick `.pixi/envs/default` by itself, another Python, or none?
3. Command Palette (**Cmd-Shift-P**) → **Python: Select Interpreter**.
   **Record:** is `.pixi/envs/default/bin/python` in the list (and how
   it is labelled: "pixi", "conda", "Workspace", path only)? Choose it.
   If it isn't listed, use **Enter interpreter path…** and type
   `.pixi/envs/default/bin/python`; record that you had to.
4. Make `check.py` in the folder:

   ```python
   import sys
   from pathlib import Path
   print(sys.executable)
   print(Path.cwd())
   ```

   Run it with Command Palette → **Python: Run Python File in
   Terminal** (also the ▷ button at the top right of the editor).
   **Record:** the exact command VS Code types into the terminal, the
   two printed lines, and whether the terminal prompt shows the pixi
   environment activated. Then open **Keyboard Shortcuts**
   (Cmd-K Cmd-S), search "Run Python File", and record its shortcut
   (or that it has none).
5. Run `src/05_read_quality.py` the same way. **Record:** does it
   work (it reads `data/raw/…`, so it only works if the terminal
   starts in the project folder)?

### 1.2 Cells in the Interactive Window (`# %%`)

1. Make `src/cells.py` (inside `src/` on purpose, to see which folder
   the cells run in):

   ```python
   # %%
   import sys
   from pathlib import Path
   print(sys.executable)
   print(Path.cwd())

   # %%
   import pandas as pd
   read_counts = pd.read_csv("results/read_counts.tsv", sep="\t")
   read_counts.shape

   # %%
   import matplotlib.pyplot as plt
   fig, ax = plt.subplots()
   ax.plot([1, 2, 3], [3, 1, 2])
   ```

2. Click **Run Cell** above the first `# %%`. **Record** everything VS
   Code asks: to install the **Jupyter** extension? To choose a
   kernel? What the kernel picker lists (is the pixi Python there,
   under "Python Environments")? Choose the pixi one.
3. **Record:** the two printed lines (is `Path.cwd()` the project
   folder or `src/`?).
4. Run the second cell. **Record:** `(2, 8)`, or a
   `FileNotFoundError` (expected if the cells run in `src/`).
5. If it failed: **Settings** (Cmd-,) → search
   `jupyter.notebookFileRoot` → record its default, set it to
   `${workspaceFolder}`, then **Restart** the kernel (toolbar of the
   Interactive Window) and run the cells again. **Record:** does the
   second cell work now?
6. Run the third cell. **Record:** does the plot appear inside the
   Interactive Window?
7. In a terminal: `cd ~/bioinf-computing-checks/ch13-checks && pixi run
   python src/cells.py`. **Record:** it runs as a plain script (the
   `# %%` lines are comments), or the error.

### 1.3 A notebook (optional, 5 minutes)

**File → New File → Jupyter Notebook**, save as `try.ipynb`, choose
the same kernel, run `import sys; print(sys.executable)`. **Record:**
is the pixi kernel offered without extra steps?

---

::: {.callout-note}
## Result 1.1–1.3: VS Code on the Intel Mac (2026-12-04, by hand)
Check folder rebuilt with Blocks A–C (2026-12-03, by Claude): `.pixi`
1.1 GB → 1.6 GB; Python 3.12.16, pandas 3.1.2; GC vs seqkit 0 reads
beyond rounding. VS Code 1.143.1, Python 2026.10.0, Python
Environments 1.46.0, Pylance; Jupyter installed during 1.2.

- **Restricted Mode first:** the trust prompt was missed, so the
  folder opened in Restricted Mode: Python, Python Debugger and
  Python Environments greyed out, "Python: …" commands missing ("no
  matching commands"). Trusting the folder (banner → Manage → Trust)
  fixed it. Chapter 2 should say to answer the trust prompt "Yes".
- **Interpreter:** not found by itself (status bar `Python 3.13.2`,
  `/usr/local/bin/python3`, "Recommended"). The Python Environments
  extension does see `.pixi` (it offers "Install the Pixi extension"),
  but neither picker lists it. "Enter interpreter path…" with the
  relative path did nothing; the **absolute** path worked. Choosing
  it wrote `"python-envs.defaultEnvManager": "ms-python.python:system"`
  to `.vscode/settings.json`. Open question: recommend the Pixi
  extension instead (not tested).
- **Run Python File (▷):** plain `…/.pixi/envs/default/bin/python
  …/check.py`, cwd the project folder; no shortcut assigned.
- **Cells:** no Run Cell links at all until Jupyter was installed;
  then the Interactive Window used 3.12.16 with no prompts; `src/` as
  cwd; `notebookFileRoot` needed a **window reload**, as on Ceres
  (Nova: a new Interactive window). Plot inline.
- **Notebook:** asks for a kernel (Python Environments… → pixi
  3.12.16 first, "Recommended" because chosen before); prints the
  `.pixi` Python.
- **Writing note (Austin):** "Cmd-," was read as "Cmd-" plus a
  sentence comma. Write shortcuts so the key is unmistakable, e.g.
  **Cmd + ,** (comma).
:::

## Part 2: WSL (Ubuntu 26.04)

Needs: the Windows PC with `~/bioinf-computing` from Chapter 2. About
30 minutes.

### 2.1 Blocks A, B, C

In an Ubuntu terminal:

```bash
export CH13=~/bioinf-computing-checks/ch13-checks
export PROJECT=~/bioinf-computing
```

then **Blocks A, B, C**.

What WSL settles: install time and size on Linux (check 1), the Linux
build versions (pysam 0.24.0 or 0.24.1?), `/usr/bin/python3` as "the
other Python", **the PEP 668 message** (Ubuntu marks its Python
externally managed; if Ubuntu's Python has no pip at all, Block A
shows `No module named pip`, which is worth knowing too), the TSV MD5
on Linux, and the tracebacks with Linux paths.

### 2.2 VS Code through WSL

Open VS Code connected to WSL (Chapter 2: `code .` from the check
folder in Ubuntu, or **WSL: Connect to WSL** in VS Code). Install the
Python extension **in WSL** if VS Code offers it. Then Part 1.1 steps
2–5 and Part 1.2 steps 1–6 (shortcuts use **Ctrl** instead of Cmd).
**Record** the same items; the interesting ones are whether the
extension finds `.pixi/envs/default` by itself here, and which folder
the cells run in.

::: {.callout-note}
## Result 2.2.1: VS Code through WSL (2026-12-05, by hand)
`cd ~/bioinf-computing-checks/ch13-checks && code .` from Ubuntu;
`check.py` and `src/cells.py` written beforehand over SSH. Python
2026.10.0, Python Environments 1.46.0, Pylance 2026.4.1, Jupyter
2025.9.1, all installed into WSL with the plain **Install** button.

- Same pattern as the Intel Mac: the extension picks the system
  Python (here Ubuntu's **3.14.4**) and does not list `.pixi`; the
  absolute path through "Enter interpreter path…" works. The Pixi
  extension popup appeared again (declined, still untested).
- ▷ runs the plain `.pixi` python path, cwd the project folder;
  the chapter script works.
- Cells: Jupyter extension needed first; cells run in `src/`;
  `notebookFileRoot` = `${workspaceFolder}` + Reload Window fixes it.
  Settings shows a third tab, **Remote [WSL: Ubuntu]**, between User
  and Workspace; Workspace was used.
- Notebook: the kernel picker has two levels (Select Kernel →
  Python Environments… → list); Austin first saw only the top level
  and thought nothing was offered. Worth one sentence in the chapter.
- The R extension (installed for Chapter 12) showed "R Language
  Server client: couldn't create connection to server" in this
  folder (no R settings here); see Chapter 12's Result 2.2.1. Fixed
  for this check folder with `r.rterm.linux`/`r.rpath.linux` and
  `"r.lsp.enabled": false` in `.vscode/settings.json`.
:::

::: {.callout-note}
## WSL result (2026-12-01): 2.1 done by Claude over SSH (2.2: Result 2.2.1, 2026-12-05)

Ubuntu 26.04.1 (WSL2), pixi 0.84.2, with the current
`setup/pixi.toml` and `pixi.lock` copied in (Austin's
`~/bioinf-computing` was not used). Values in the WSL column.
Versions as on Nova: Python 3.12.16, pandas 3.1.2, numpy 2.5.5,
matplotlib 3.11.2, seaborn 0.13.2, biopython 1.88, pysam 0.24.0,
ipykernel 7.4.0.

- **`pixi add` did not install** (Block A's "size after" was still
  1.3 GB / 13,003 files): with the book's `tools` environment in
  `pixi.toml`, pixi 0.84.2 only updates the files (Chapter 12 checks,
  2.3). **Changed in this file:** Block A now runs `pixi install`
  after `pixi add`, as Chapter 12's does. Size measured in a fresh
  copy that way.
- **Ubuntu's Python is marked externally managed**, the only one so
  far, but it has **no pip**, so there is no PEP 668 message to
  capture without `sudo apt install python3-pip` (not done). Typing
  `pip` gives Ubuntu's `Command 'pip' not found, but can be installed
  with: sudo apt install python3-pip`. No `ensurepip`, no `venv`
  either. There is no bare `python`.
- Every Block B and C value matches the Mac and Nova, including the
  TSV MD5 `9400ad7b…`; uutils `sort`/`uniq` gave the same GTF counts.
- Thread probe (Block D's, run by hand, no SLURM): 16 cores, polars
  and OpenBLAS 16 threads, 2 each with the limits set. On Linux the
  OpenBLAS build is `pthreads` (the Mac's is OpenMP).
:::

---

## Part 3: Nova (ISU)

Needs: a Nova login (ISU VPN off campus). About 40 minutes.

### 3.1 Blocks A, B, C inside an interactive job

On the login node:

```bash
srun --cpus-per-task=2 --mem=8G --time=01:00:00 --pty bash -l
```

Then, on the compute node:

```bash
export CH13=/work/<group>/<netid>/bioinf-computing-checks/ch13-checks
export PROJECT=/work/<group>/<netid>/bioinf-computing
```

and paste **Blocks A, B, C**. `exit` when done.

What Nova settles: install time and size on `/work` (check 1); the
system `python3` (and any others on `PATH`) as "the other Python";
whether it is marked externally managed (RHEL-family systems usually
are not); the same TSV MD5 on Linux.

::: {.callout-note}
## Nova result (2026-11-30): 3.1–3.3 done by Claude over SSH (3.4 by hand still open)

Blocks A–C in a compute job (`nova18-wide-27`), D and E from the login
node, pixi 0.84.2. Values in the Nova column. Versions: Python
3.12.16, pandas 3.1.2, numpy 2.5.5, matplotlib 3.11.2, seaborn 0.13.2,
biopython 1.88, pysam 0.24.0, ipykernel 7.4.0. Block C max RSS 185 MB;
the TSV MD5 is the same on rerun and in the batch job. Inside a 2-CPU
job polars and OpenBLAS already use 2 threads without any limit set
(the laptop used 16), so on Nova the limits change nothing. The
system `python3` is 3.9.21 with no pip module. All Nova modules are
older than pandas 3, so a module Python will not match the chapter's
pandas outputs. The `ch13-checks` folder is left on Nova for 3.4.
:::

### 3.2 Python modules (login node, one minute)

```bash
module spider python 2>&1 | head -n 30
module spider py-pandas 2>&1 | head -n 10
```

**Record:** the module names and versions. §3's table and §11 say "a
cluster may also have a Python module"; this names Nova's, and shows
whether its pandas is older than 3 (the plan's pandas 3 note).

### 3.3 Blocks D and E (login node)

```bash
export CH13=/work/<group>/<netid>/bioinf-computing-checks/ch13-checks
unset ACCOUNT
```

**Block D**, wait until `squeue -u $USER` is empty, then **Block E**.

### 3.4 Open OnDemand: VS Code and JupyterLab (by hand)

1. **VS Code session** (Nova OnDemand → VS Code Server, small
   request): open the check folder. **Record:** can you install the
   Python and Jupyter extensions (they come from Open VSX in this
   version of VS Code; are they there)? Then Part 1.1 steps 2–4 and
   Part 1.2 steps 1–4. The `sys.executable` lines are what matter.
2. **JupyterLab session**, if Nova's OnDemand offers one. **Record:**
   the form's fields (Python version or module choices, any "conda
   environment" field), and in a notebook `import sys;
   print(sys.executable)` and `import pandas; pandas.__version__`.
   *Optional:* can the book environment be a kernel there? In a
   terminal (login node or the session's own):

   ```bash
   cd /work/<group>/<netid>/bioinf-computing-checks/ch13-checks
   pixi run python -m ipykernel install --user --name ch13-checks --display-name "ch13-checks (pixi)"
   ```

   then reload JupyterLab: is "ch13-checks (pixi)" in the launcher, and
   does `sys.executable` in it point into `.pixi/`? This writes one
   small folder under `~/.local/share/jupyter/kernels/`; remove it
   afterwards with `pixi run jupyter kernelspec remove -y ch13-checks`
   (or `rm -r ~/.local/share/jupyter/kernels/ch13-checks`).

End both sessions with **Delete** in OnDemand.

::: {.callout-note}
## Result 3.4.1: VS Code Server on Nova OnDemand (2026-12-01, by hand)
Same session as Chapter 12's 3.4.1 (code-server 4.97, 2 cores). Folder
`/work/<group>/<netid>/bioinf-computing-checks/ch13-checks`; `check.py`
and `src/cells.py` written in beforehand over SSH.

- Python (ms-python) and Jupyter (ms-toolsai) are on Open VSX and
  installed in seconds.
- **The pixi Python is found with no settings:** status bar
  `3.12.16 ('default': Pixi)` as soon as a `.py` file opens; Select
  Interpreter lists `./.pixi/envs/default/bin/python` first, marked
  Recommended, above Nova's system Python 3.9.21 (`/bin/python`,
  `/usr/bin/python`, "Global"). (Unlike R in Chapter 12, which finds
  no R at all without `.vscode/settings.json`.)
- ▷ / Run Python File: the extension first types `pixi shell
  --manifest-path <folder>/pixi.toml` into the terminal, then cancels
  it by itself (`^C`, red mark), then runs
  `<folder>/.pixi/envs/default/bin/python <folder>/check.py`. Output:
  the `.pixi` Python and the project folder. `src/05_read_quality.py`
  runs the same way (50,000 reads; 35.21; GC 40.25 %).
- Cells: Run Cell opened the Interactive window with kernel
  `default (Python 3.12.16)` and asked nothing. `Path.cwd()` was
  `…/ch13-checks/src`, so cell 2 failed with `FileNotFoundError: [Errno
  2] No such file or directory: 'results/read_counts.tsv'`. The plot
  cell showed the figure inline.
- `jupyter.notebookFileRoot`: default `${fileDirname}`; set to
  `${workspaceFolder}` (User settings). **Restart (and Clear All) kept
  `src/`**; only after closing the Interactive tab and running a cell
  again (new Interactive window) did `Path.cwd()` become the project
  folder and cell 2 give `(2, 8)`. The setting was put back
  afterwards.
- `pixi run python src/cells.py` in the terminal runs it as a plain
  script (the `.pixi` Python, the project folder).
- Browser keys: F1 or `>` in the top bar opens the Command Palette;
  browser reload (Cmd-R) does what Reload Window does.
:::

::: {.callout-note}
## Result 3.4.2: Jupyter on Nova OnDemand (2026-12-01, by hand)
Apps **Jupyter** and **Jupyter - Lightweight**. Form (Jupyter):
Account, Partition/Queue (`interactive`), hours, memory, tasks per
node, GRES (GPU), job name, email checkbox, **Notebook vs Lab** (Lab
recommended), **Working Directory** (default `$HOME`; set to the check
folder), optional Slurm arguments. **No Python version, module, or
conda environment field.** The Launcher also has an "HPC Tools →
Slurm Queue Manager" tile.

- Kernels offered: **Python 3 (ipykernel)**, whose `sys.executable`
  is the JupyterHub's own `/shared/hpc/jupyterhub/2.0.2/bin/python3.1…`
  (Python 3.10): `import pandas` → `ModuleNotFoundError: No module
  named 'pandas'`. **default-env** (site kernel,
  `/shared/hpc/jupyter-env/default-env`, Python 3.8 from 2022, no
  pandas either): clicking it gave `Error: Invalid response: 401
  Unauthorized`.
- **The optional kernel step works.** `pixi run python -m ipykernel
  install --user --name ch13-checks --display-name "ch13-checks
  (pixi)"` (run by Claude on the login node over SSH) wrote
  `~/.local/share/jupyter/kernels/ch13-checks`; after a page reload the
  tile appeared, and in it `sys.executable` =
  `<check folder>/.pixi/envs/default/bin/python`, pandas `3.1.2`.
  Kernel removed afterwards with `pixi run jupyter kernelspec remove -y
  ch13-checks`.
- So on Nova the book's Python reaches JupyterLab only through a
  registered kernel; neither built-in kernel can import pandas.
:::

---

## Part 4: SCINet (Ceres; Atlas short)

Needs: a SCINet login. Same as Nova, with SCINet's paths and `-A`.

### 4.1 Ceres: Blocks A, B, C in an interactive job

```bash
srun -A <project> --cpus-per-task=2 --mem=8G --time=01:00:00 --pty bash -l
export CH13=/project/<project>/<user>/bioinf-computing-checks/ch13-checks
export PROJECT=/project/<project>/<user>/bioinf-computing
```

Then **Blocks A, B, C**. `exit` when done.

::: {.callout-note}
## Ceres result (2026-11-30): Blocks A–C in a compute job, by Claude
RHEL 9.8, pixi 0.84.2; values in the Ceres column. Same versions as
Nova. The 8-minute install is not typical: two other check installs
shared the cache at the same moment.
:::

### 4.2 Ceres: modules, jobs, OnDemand

- `module spider python` and `module spider py-pandas` (as 3.2).
- Blocks D and E from the login node, after
  `export CH13=/project/<project>/<user>/bioinf-computing-checks/ch13-checks`
  and `export ACCOUNT=<project>`.
- Part 3.4 on Ceres's OnDemand (SCINet's apps include JupyterLab and
  VS Code; their forms' Python choices are what I need).

::: {.callout-note}
## Ceres result (2026-11-30): modules and Blocks D–E done (OnDemand: 4.2.1–4.2.2 below)
`module spider python` → **`python_3/3.9.18, 3.11.1, 3.13.7`** (the
module is named `python_3`); `py-pandas` → `Unable to find`. Jobs
COMPLETED; AllocCPUS 2 for a 1-CPU request; inside a 2-CPU job
`os.cpu_count()` 96, may use 2, and polars and OpenBLAS already use
2 threads with no limits set: the predicted one-thread-per-core
problem does not appear on Ceres (nor on Nova or Atlas).
:::

::: {.callout-note}
## Result 4.2.1: VS Code on Ceres OnDemand (2026-12-01, by hand)
Same session as Chapter 12's 4.2.1 (code-server **4.17**, which
reports VS Code 1.82.2; 2 cores). Folder
`/project/<project>/<user>/bioinf-computing-checks/ch13-checks`.

- Searching and installing **Python** (ms-python) and **Jupyter**
  (ms-toolsai) worked with no errors: code-server picked the newest
  versions that fit, **Python 2024.2.1** (Python Debugger came with
  it) and **Jupyter 2023.7.100** (Aug 2023). Unlike R, no `.vsix`
  file was needed.
- **The pixi Python is not found by itself.** Status bar `3.9.25
  64-bit`; Select Interpreter lists only the system Python
  (`/bin/python` "Recommended", `/usr/bin/python` "Global").
  **Enter interpreter path…** → `./.pixi/envs/default/bin/python` gave
  `3.12.16 64-bit`. (Choosing it did not create a `.vscode` folder.)
- ▷ Run Python File: the old extension treats `.pixi` as a conda
  environment. It typed `source activate` (`bash: activate: No such
  file or directory`) and `conda activate <folder>/.pixi/envs/default`
  (`bash: conda: command not found`), each marked red, then ran
  `<folder>/.pixi/envs/default/bin/python <folder>/check.py`, which
  printed the `.pixi` Python and the project folder. Harmless, but a
  reader would see two errors.
- Cells: Interactive window with kernel `default (Python 3.12.16)`, no
  prompts; `Path.cwd()` = `…/ch13-checks/src`, so cell 2 failed with
  `FileNotFoundError: … 'results/read_counts.tsv'`; the plot showed
  inline.
- `jupyter.notebookFileRoot` = `${workspaceFolder}`, written by Claude
  into a new `ch13-checks/.vscode/settings.json` over SSH: closing the
  Interactive tab and Restart/Clear All still gave the error; after a
  **browser reload** (Cmd-R), cell 2 gave `(2, 8)`. A file made from
  outside the editor is probably read only on reload; setting it in
  the Settings UI, as on Nova, may not need that.
- Settings in code-server: ☰ → File → Preferences → Settings, or the
  gear at the bottom left (Cmd-, goes to the browser).
:::

::: {.callout-note}
## Result 4.2.2: Jupyter on Ceres OnDemand (2026-12-03, by hand)
Apps **Jupyter** and **Jupyter - Beta**. Form (Jupyter): Account,
Queue, QOS, hours, cores, memory, optional Slurm arguments, **Notebook
vs Lab** (Lab recommended), **Working Directory** (default `$HOME`,
with a Select Path button), email checkbox. **No Python, module, or
conda field.**

- Kernels offered: **Python 3 (ipykernel)**, whose `sys.executable` is
  `/software/el9/apps/jupyterlab/4.0.4/bin/python3` (3.9.25): `import
  pandas` → `ModuleNotFoundError: No module named 'pandas'`; and
  **qiime2-2023.2** (site-wide; nothing in
  `~/.local/share/jupyter/kernels`).
- **The optional kernel step works**, run by Austin in JupyterLab's
  own Terminal: `pixi run python -m ipykernel install --user --name
  ch13-checks --display-name "ch13-checks (pixi)"` → `Installed
  kernelspec ch13-checks in /home/<user>/.local/share/jupyter/kernels/ch13-checks`.
  In that kernel: `<check folder>/.pixi/envs/default/bin/python
  3.12.16`, pandas `3.1.2`, `Path.cwd()` = the Working Directory.
- Kernel and the three `Untitled*.ipynb` test notebooks removed
  afterwards by Claude.
- Same as Nova: the book's Python reaches JupyterLab only through a
  registered kernel.
:::

### 4.3 Atlas (optional, short)

Only if Ceres showed something odd: Block A inside an `srun -A
<project> …` job, and Blocks D–E.

---


::: {.callout-note}
## Atlas result (2026-11-30): Blocks A–E done, by Claude
Rocky 9.6: same values and MD5s as Ceres. System Python 3.9.21 **with**
pip 21.3.1, no bare `python`. Jobs COMPLETED with AllocCPUS **1** for
a 1-CPU job (Ceres and Nova gave 2); MaxRSS 283 MB and 205 MB.
`os.cpu_count()` 48, may use 2; polars and OpenBLAS 2 without limits.
pixi had to be put on `PATH` by hand over non-interactive SSH (Atlas's
`~/.bashrc` returns early).
:::

## Results table

Fill in, or paste outputs into the chat and I'll fill it in.

| Check | Mac (2026-11-24) | WSL | Nova | Ceres | Plan item |
|:------|:-----------------|:---:|:----:|:-----:|:----------|
| `.pixi` before → after (size, files) | 1.1 GB, 12,001 → 1.5 GB, 33,045 | 1.3 GB, 13,003 → 2.6 GB, 48,127 (fresh copy; see note) | 815 MB, 13,003 → 1.7 GB, 48,127 | → 2.5 GB, 48,125 files | check 1 |
| `pixi install --locked` / `pixi add` time | 3.8 s / 5.3 s (warm cache) | 0.6 s / 1.2 s, then `pixi install` 1.4 s (warm; Block A's own run 17.9 s / 2.2 s, beside another install) | 14.2 s / 18.9 s (warm `/work` cache) | 8 m 7 s (cache shared with two other installs) / 1 m 38 s | check 1 |
| pysam version | 0.24.0 | 0.24.0 | 0.24.0 | 0.24.0 | §8, *Examples and data* |
| Other `python3` on `PATH` | python.org 3.13.2; Xcode 3.9.6 | `/usr/bin/python3` **3.14.4** (no Bio, **no pip module**); no `python` | `/usr/bin/python3` 3.9.21 (no Bio, no pip) | `/usr/bin/python3` 3.9.25 (no Bio, **no pip module**) | §2c, check 3 |
| Externally managed (PEP 668) | none; pixi Python not marked | **yes** (`/usr/lib/python3.14/EXTERNALLY-MANAGED`); pixi Python not marked | none; pixi Python not marked | none | §3, check 3 |
| PEP 668 message | — (no marked Python) | not captured: no pip to refuse (`pip` → `Command 'pip' not found, but can be installed with: sudo apt install python3-pip`); needs `sudo` | — (no marked Python) | — | §3 |
| Block B values match the plan | yes | yes (`hello.py` under bash: 127) | yes (`hello.py` under bash: 127) | yes (incl. `ChainedAssignmentError`) | §4–§8 |
| `mine.equals(shell)` | `True` | `True` | `True` | `True` | §7, check 8 |
| Outcome line, `50001`, TSV MD5 `9400ad7b…` | yes | yes (35.21, 40.25 %; `9400ad7b…`, same on rerun; 191 MB peak; 3.2 s) | yes (50000 reads, Q 35.21, GC 40.25 %; `9400ad7b…`) | yes (35.21, 40.25 %; `9400ad7b…`, same on rerun; 189 MB peak) | Outcome, check 5 |
| Three breakages (types, first frame from the script) | yes; full paths; `KeyError` chained | yes (`FileNotFoundError`, chained `KeyError 'Mean_quality'`, `ImportError … 'SeqIo'`); full `/home/<user>/…` paths | yes: `TypeError`, `ValueError '50,000'`, `KeyError`; plus `FileNotFoundError`, `KeyError 'Mean_quality'` | yes (`FileNotFoundError`, `KeyError 'Mean_quality'`, `ImportError … 'SeqIo'`) | §10, check 6 |
| GC vs seqkit beyond rounding | 0 | 0 (max diff 0.005, all 50,000) | 0 (max diff 0.005, all 50,000) | 0 | §8, check 7 |
| Batch job: `COMPLETED`, TSV, MD5, MaxRSS | — | — | COMPLETED 0:0, 9 s, AllocCPUS 2; MD5 matches the interactive run | COMPLETED, 50,001 lines, `9400ad7b…`, MaxRSS 310 MB; AllocCPUS 2 (asked 1) | §11, check 9 |
| 2-CPU job: `os.cpu_count()` / may use | — | — | 96 / 2 | 96 / 2 | §11, check 9 |
| Polars / OpenBLAS threads, no limits → limits | 16 / 16 → 2 / 2 (laptop, no job) | 16 / 16 → 2 / 2 (no job; OpenBLAS `pthreads` build) | 2 / 2 → 2 / 2 (the job already limits them) | 2 / 2 already, no limits needed | §11, check 9 |
| `numpy.show_config()` BLAS | `blas 3.9.0` (does not say OpenBLAS) | `blas 3.9.0`; threadpool shows `openblas`, `pthreads` | `blas 3.9.0`; threadpool shows `openblas threads=2` | `blas 3.9.0` | §11 |
| Python modules (`module spider`) | — | — | `python/3.7.17` … `3.13.8` (11); `py-pandas` 1.5.3 … 2.3.3 (all before pandas 3) | `python_3/3.9.18`, 3.11.1, 3.13.7; no `py-pandas` | §3, §11 |
| VS Code finds `.pixi` by itself? | **no** (2026-12-04; VS Code 1.143.1, Python 2026.10.0 with Python Environments 1.46.0): status bar `Python 3.13.2` (`/usr/local/bin`, "Recommended"); picker lists 3.13.2, uv 3.12.10, 3.10.0, two Apple 3.9.6, four conda bases, **not** `.pixi`; **Enter interpreter path needs the full path** (`.pixi/envs/default/bin/python` did nothing); then 3.12.16 | **no** (2026-12-05; Python 2026.10.0, Python Environments 1.46.0, installed with a plain **Install** into WSL): status bar `Python 3.14.4` (`/usr/bin/python3`); picker lists only that; offers "Install the Pixi extension" (declined); **absolute path** via Enter interpreter path → `Python 3.12.16` | **yes**: status bar `3.12.16 ('default': Pixi)` before any choice; picker lists it first, "Recommended" (also system 3.9.21 `/bin/python`, `/usr/bin/python`, "Global") | **no**: status bar `3.9.25 64-bit` (`/bin/python`, "Recommended"; also `/usr/bin/python`, "Global"); `.pixi` not listed. **Enter interpreter path…** `./.pixi/envs/default/bin/python` → `3.12.16 64-bit` (Python extension 2024.2.1, the newest for code-server 4.17) | §2d, check 4 |
| Run Python File: command, shortcut | ▷ types only `<check folder>/.pixi/envs/default/bin/python <full path to file>` (no activate lines, no errors); cwd = project; `src/05_read_quality.py` works (35.21, 40.25 %); **no shortcut** for any of the three Run Python File commands | as Mac: ▷ types only `<check folder>/.pixi/envs/default/bin/python <full path>`; no activate line; cwd = project; `src/05_read_quality.py` works (50000 reads, 35.21, 40.25 %) | ▷ types `pixi shell --manifest-path …/pixi.toml`, which is cancelled by itself (`^C`, red mark), then `<check folder>/.pixi/envs/default/bin/python <full path to file>`; cwd = project, so `src/05_read_quality.py` works (50,000 reads, 35.21, 40.25 %); shortcut not checked | ▷ first types `source activate` (`No such file or directory`) and `conda activate <folder>/.pixi/envs/default` (`conda: command not found`), both red marks, then `<check folder>/.pixi/envs/default/bin/python <full path>`: `.pixi` Python, cwd = project | §2d, check 4 |
| Cells: Jupyter prompt, kernel picker, `Path.cwd()` | **no Run Cell** until the Jupyter extension is installed (VS Code then offers it for `cells.py`); then no kernel prompt (uses the chosen 3.12.16); `Path.cwd()` = **`…/src`** → `FileNotFoundError`; plot inline; notebook asks for a kernel: pixi 3.12.16 listed first, starred "Recommended" (after choosing it once) | as Mac: **no Run Cell** until Jupyter (2025.9.1) is installed ("install the recommended 'Jupyter' extension … for cells.py"); no kernel prompt (3.12.16); `Path.cwd()` = **`…/src`** → `FileNotFoundError`; plot inline. Notebook: Select Kernel → **Python Environments…** → pixi 3.12.16 listed first (no star), then `/usr/bin/python3` 3.14.4; prints the `.pixi` Python | no prompts; kernel `default (Python 3.12.16)` chosen by itself; `Path.cwd()` = **`…/src`** → `FileNotFoundError` on `results/read_counts.tsv`; plot shows inline | no prompts; kernel `default (Python 3.12.16)`; `Path.cwd()` = **`…/src`** → `FileNotFoundError`; plot shows inline (Jupyter 2023.7.100) | §2e, check 4 |
| `jupyter.notebookFileRoot` fix works? | default `${fileDirname}`; `${workspaceFolder}` (Workspace tab) works **only after Reload Window** (kernel Restart kept `src/`); then `(2, 8)`; `pixi run python src/cells.py` runs as a plain script | yes: default `${fileDirname}`; Settings has **User / Remote [WSL: Ubuntu] / Workspace** tabs; `${workspaceFolder}` in Workspace + **Reload Window** → `(2, 8)` | default `${fileDirname}`; `${workspaceFolder}` works **only in a new Interactive window** (Restart alone kept `src/`); then `(2, 8)` | yes: `${workspaceFolder}` in `.vscode/settings.json` (written over SSH); needed a **browser reload** plus a new Interactive window; then `(2, 8)` | §2e, check 4 |
| OnDemand VS Code: extensions available? | — | — | yes: Python (ms-python) and Jupyter (ms-toolsai) from Open VSX, first hits, installed quickly (code-server 4.97) | yes, but old: code-server **4.17** (VS Code 1.82.2) picked Python **2024.2.1** (+ Python Debugger) and Jupyter **2023.7.100** by itself; no errors | §2d |
| OnDemand JupyterLab: Python, pixi kernel? | — | — | no Python/module/conda field; kernels "Python 3 (ipykernel)" (site Python 3.10, **no pandas**) and "default-env" (site Python 3.8, no pandas; start fails `401 Unauthorized`); **`ipykernel install --user` kernel works**: `.pixi` Python, pandas 3.1.2 | only Notebook vs Lab and Working Directory; kernels "Python 3 (ipykernel)" (JupyterLab 4.0.4's own Python 3.9.25, **no pandas**) and site-wide "qiime2-2023.2"; **`ipykernel install --user` kernel works**: `.pixi` Python 3.12.16, pandas 3.1.2, cwd = Working Directory | §2e |
