---
title: "Chapter 13 — Python essentials"
subtitle: "Chapter plan · core · draft"
date: 2026-11-24
---

**Part:** III — Languages · **Label:** core · **Status:** chapter
drafted 2026-12-09 (*Drafting (2026-12-09)* at the end); plan draft,
2026-11-24; revised the same day after `chapter_13_codex_review.md`
(what changed and why: *Review response* at the end). All open
questions answered the same day. Not yet agreed as a whole.
Numbers marked *checked* were run on the Intel Mac on 2026-11-24 in a
scratch copy of the book environment with the Python packages added
(Python 3.12.16, pandas 3.1.1, numpy 2.5.5, matplotlib 3.11.2, seaborn
0.13.2, Biopython 1.88, pysam 0.24.1 (a later solve the same day gave
0.24.0 on osx-64; the tagged lock decides), polars 2.1.0; seqkit 2.14.0 from
the book environment), reading the reader's project files in
`~/bioinf-computing` and the pinned upstream sample sheet (MD5
`fb28ab0a…`, as in `data/README.md`). Anything not checked is marked
*to check* and listed under *Checks to capture*.

## From `PLAN_CHAPTERS.md`

- Running Python scripts vs interactive work
- Objects and assignment; calling a function with keyword arguments
- Types: strings, numbers, booleans, missing values (`None`, `NaN`)
  - `int` vs `float`: counts are whole numbers; a single missing value
    (`NaN`) turns a pandas count column into floats
  - Booleans come from conditions (`padj < 0.05`) and select rows
  - Floating-point surprise: `0.1 + 0.2 == 0.3` is `False`; compare
    decimals with `math.isclose()` (`numpy.isclose()` for arrays), never
    `==` (why: Chapter 36)
- Lists, dicts, data frames (pandas / polars)
- Selecting and filtering; checking shape and sample names
- Packages: PyPI and Bioconda
- Biopython and pysam (brief)
- Running a supplied script; reading a traceback for the line that failed
- Reading files and making a quick plot

**Proposed additions** (Austin's request, 2026-11-24: "cover basics
like loading packages, package managers, etc., then gear most towards
bioinformatics"; plus the review's gaps; all inside existing topics):

- **Packages and package managers** (§3), placed **before** the first
  package is used: `import` and its forms; the standard library vs
  installed packages; install once per environment, import in every
  fresh run; distribution name vs import name; where packages come
  from (PyPI, conda-forge, Bioconda); a reference block comparing pip,
  venv, uv, conda/mamba, pixi, and `module load python`, with the
  common install mistakes; one optional `pixi add` in a throwaway
  workspace. Depth stays in Chapter 23.
- **Which Python is running** (§2): `sys.executable`; a bare `python3`
  may be a different installation.
- **Interactive work in VS Code** (§2): Run Python File in Terminal
  first; then `# %%` cells (Jupyter extension + `ipykernel`, kernel
  picker) and notebooks, with the out-of-order pitfall.
- **Reading control flow** (§6): `for`, `if`, `in`, `is None`,
  `return`, `.append()`, indentation; enough to read the supplied
  script, not to write functions (Chapter 34).
- **Filtering with missing values and saving a table** (§7): a four-row
  `padj` toy (shared with Chapter 12), `&` / `|` / `~`, `.notna()`, and
  `to_csv(..., sep="\t", index=False)`.
- **Same answer two ways** (§7): Chapter 8's GTF feature counts
  recomputed in pandas.
- **Python on the cluster** (§11, short).
- **Number type change** (outline wording): "never `==` for decimals"
  becomes "compare **computed** decimals with a tolerance"; a missing
  value makes the **default** NumPy-backed column float, and the
  nullable `Int64` dtype is shown once.

`PLAN_CHAPTERS.md` to be updated to match once this plan is agreed.

## What this chapter builds on

Promises made by drafted chapters (each becomes a forward link kept
here):

- **Chapter 1:** `tbl-language-threads` row for Python (GIL; processes,
  NumPy BLAS, Polars). Kept in §11 (short; depth Chapter 35). Chapter 1
  showed the quality characters `B` and `F`; §8 shows them as numbers
  (33, 37) without the encoding (Chapter 15).
- **Chapter 2:** `tbl-vscode-extensions`: Microsoft **Python** extension,
  "needed from @sec-python-essentials"; "setting up Python and R inside
  VS Code waits for @sec-r-essentials and @sec-python-essentials".
  `tbl-editors`: Jupyter → "@sec-python-essentials (interactive work)".
  Misconception `ide-required`. Chapter 2 decision (2026-11-13): the
  book environment holds "Python + pandas". Kept in §2–§3. The
  **Jupyter** extension's row ("Jupyter · Microsoft · `# %%` cells and
  notebooks · remote side · @sec-python-essentials") was added to
  Chapter 2's table on 2026-12-09.
- **Chapter 3:** project layout; `data/meta/samplesheet_upstream.csv`
  (the nf-core sheet saved unchanged: 7 rows, columns `sample`,
  `fastq_1`, `fastq_2`, `strandedness`; *checked*); `reads.tsv` and
  `samples.tsv` (one row each after Chapter 3); runs are the unique key
  because sample labels repeat. §7 shows the repeat in the upstream
  sheet, which every reader has.
- **Chapter 4:** `help(open)`; "Python's `ModuleNotFoundError` …
  come[s] with @sec-python-essentials"; `last-line-is-the-error`. Kept
  in §3, §4, and §10.
- **Chapter 5:** "Python cannot `import` a file named with a hyphen,
  such as `count-reads.py`". Kept in §3 (*checked*: `import
  count-reads` → `SyntaxError: invalid syntax`).
- **Chapter 6:** `re.search(r"^SRR[0-9]+", s)`, raw strings; "use a
  parser for structured formats". Kept in §4 and §8.
- **Chapter 7:** `#!/usr/bin/env python3`; `script-needs-bash`. Kept
  in §2.
- **Chapter 8:** "bash arithmetic is integers only … decimals belong in
  R or Python"; `src/01_count_reads.sh` (→ `results/read_counts.tsv`),
  `src/02_gtf_summary.sh` (→ `results/gtf_feature_counts.tsv`),
  optional `src/03_transcript_biotypes.sh`; the git routine. Kept in
  §5, §7, §10.
- **Chapter 10:** extra runs and `results/stats_<run>.tsv` from the
  array (optional here, see the input table); `cpus-sets-threads`;
  the job-script pattern with the script embedded in the chapter for
  readers to copy. Kept in §7 (extension) and §11.
- **Chapter 11 (drafted 2026-12-08):** "`/` gives a decimal number
  (a *float*) … @sec-python-essentials explains why" (kept in §5);
  the Plots row of its R-and-Python table (kept in §9; its Reports row
  points only to Chapter 12 since 2026-12-09, as this chapter has no
  report); "learn enough Python to follow the notebook" (§2's cells and
  notebooks); either language first (this chapter does not require
  Chapter 12).
- **Chapter 12 (planned 2026-11-24, `chapter_12.md`):** R on a gene
  count matrix (124 genes × 5 labels), a DESeq2 results table, and
  metadata for the count columns (`data/meta/count_samples.tsv`;
  `samples.tsv` stays the run table); script `src/04_count_summary.R`; 4-row `padj`
  toy; misconceptions `float-equals`, `installed-means-loaded`,
  `filter-drops-na`, `my-session-is-the-script`. This chapter does
  **not** require Chapter 12 (Part III: one language is a fine first
  pass) and does **not** repeat its datasets: the two chapters match in
  **concepts** (section order, the `padj` toy, import/library habits,
  clean reruns) and are **complementary** in data (R: gene counts per
  sample; Python: reads per file and read records). Where the word
  "counts" appears, the text says which: **reads per file**
  (`read_counts.tsv`) or **gene counts per sample** (Chapter 12).
  Chapter 12's plan (revised 2026-11-24) now says the same: it "does
  not promise a mirror" (*Open questions* 9, settled).

**Input state.** What the chapter needs, so a laptop-only, Python-first
reader is never stuck:

| Input | Required baseline (from) | Extra state, optional here |
|:------|:-------------------------|:---------------------------|
| FASTQ | `SRR6357070_1/_2.fastq.gz` (Chapter 3) | six more files after Chapter 10's local data step |
| `data/meta/reads.tsv` | 1 row (Chapter 3) | 4 rows after Chapter 10 |
| `data/meta/samplesheet_upstream.csv` | 7 rows, labels repeat (Chapter 3) | — |
| `results/read_counts.tsv` | 2 rows (Chapters 3/8) | 8 rows if rerun after Chapter 10's downloads |
| `results/gtf_feature_counts.tsv` | 5 rows (Chapter 8) | — |
| `data/ref/genes.gtf.gz` | linked reference (Chapter 3) | — |
| `results/stats_<run>.tsv` | not needed | 4 files from Chapter 10's array |

Every required step uses only the baseline column. Wherever a number
depends on the state, the text shows both and names each, e.g.
`(2, 8)` after Chapter 3, `(8, 8)` after Chapter 10 or the catch-up
script (decided 2026-12-09). The catch-up script builds the extra
state: from Chapter 11 on it downloads Chapter 10's six FASTQs and
writes the four-run tables.

**Boundaries.**

- Chapter 11 owns "who uses R vs Python and why"; here one paragraph.
- Chapter 14 owns tabular data in depth: tidy data, spreadsheet damage,
  joins, column types and dtype backends. Here: read, check shape,
  types, and IDs, select, filter, save; the two type surprises; **no
  joins**.
- Chapter 15 owns FASTA/FASTQ structure, Phred encoding, and why
  quality summaries differ between tools.
- Chapters 16–17 own BAM/VCF (pysam used there) and GTF columns and
  coordinates.
- Chapter 23 owns environments in depth.
- Chapter 34 owns writing functions, `argparse`, debuggers, tests.
  Here: read control flow and one supplied function; edit a settings
  block.
- Chapter 35 owns parallelism, vectorization, streaming large files;
  Chapter 36 owns how floats and integers are stored.
- Chapter 18 or 35 gets the detailed pandas/Polars comparison.
- Plots: matplotlib with seaborn on top (series rule); Okabe-Ito, axis
  units (STYLE-GUIDE §7).

## Outcome and check

- **Outcome:** readers can run Python from a script, the REPL, and VS
  Code, and confirm it is the book environment's Python; import
  packages and tell an unavailable package from a wrong interpreter;
  read short Python with loops and conditions; load a TSV into pandas,
  check its shape, types, and IDs, filter rows (including missing
  values), and save the result; read FASTQ records with Biopython; save
  a plot; and adapt a supplied script, finding the failing line in a
  traceback.
- **Check (laptop, no cluster):** from the project folder, in a fresh
  terminal,

  ```bash
  pixi run python src/05_read_quality.py
  wc -l results/read_quality_SRR6357070_1.tsv
  head -3 results/read_quality_SRR6357070_1.tsv
  ```

  Expected: the script prints `SRR6357070_1.fastq.gz: 50000 reads;
  mean of per-read mean base quality 35.21 (Phred); mean per-read GC
  40.25%`; `wc -l` gives `50001` (header plus 50,000 reads; *checked*
  on the Mac, *Checks to capture* 5); the header is `read_id`, `mean_quality`, `gc_fraction`
  (GC as a **fraction**, 0–1; the summary line prints a percentage);
  `results/read_quality_SRR6357070_1.png` opens and shows a histogram
  with most reads between 35 and 37 and a tail to about 16. Metric
  definitions, fixed in the text and the script: **mean quality** is
  the arithmetic mean of the base Phred scores in one read; **GC** is
  `(G + C) / (A + C + G + T)` per read (Biopython's `gc_fraction`
  default, which leaves out `N`); both summary numbers are averages
  over reads (*checked*: 35.212…, 0.402517…; the file has 280 `N`s,
  and dividing by read length instead gives 0.402493…, which also
  rounds to 40.25%). With all reads 101 bases long, the average over
  reads equals the average over bases; the text says that this is not
  true in general.
  **Second check, same answer two ways:** the §7 pandas feature counts,
  sorted by feature name, equal `results/gtf_feature_counts.tsv`
  (CDS 118, exon 129, start_codon 115, stop_codon 114, transcript 124;
  total 600; *checked*).

## Learning goals (draft of the opening callout)

By the end of this chapter you should be able to:

1. Run Python as a script, in the REPL, and from VS Code, and confirm
   that the book environment's Python is the one running.
2. Import packages, explain where packages come from and how they are
   installed, and diagnose a `ModuleNotFoundError` by checking which
   Python ran.
3. Read basic Python (types, lists, dicts, loops, `if`), and predict
   when a value is an `int`, a `float`, or text, and why computed
   decimals need a tolerance to compare.
4. Load a table into pandas, check its shape, types, and IDs, filter
   rows (including missing values), and save the result.
5. Read FASTQ records with Biopython, save a plot, and adapt a supplied
   script, finding the failing line in a traceback.

## Sections

Same pattern as Chapters 1–12: each section opens with something readers
run, then names the idea. **One working-directory rule for the whole
chapter:** every command runs from the project folder
(`cd ~/bioinf-computing`), because `pixi run` finds the environment from
the current folder (*checked*: from a folder without `pixi.toml`, `pixi
run python --version` stops with `could not find pixi.toml or
pyproject.toml with tool.pixi`). Throwaway files live in the
practice folder `~/bioinf-computing/ch13/` (made with `mkdir -p` in
§2; inside the book folder, left out of git and rsync) and are run by
path from the project folder: `pixi run python
~/bioinf-computing/ch13/hello.py`. Their data paths (`data/…`,
`results/…`) therefore also start at the project folder. (From
inside `ch13/`, `pixi run` would also find the book environment by
looking upward, but `data/…` would then not resolve; the rule stays.)
The script is `src/05_read_quality.py` (*Open questions* 1, decided).

**Before you start (callout) and the catch-up script**
(`plans/_chapter_template.md`; checklist in `setup/README.md`,
*Adding a chapter*). Updated 2026-12-08 to the form Chapter 11 uses:

- **Know:** how `pixi run` finds the environment
  (`@sec-book-setup-pixi`), the project layout and the sample sheet
  (`@sec-organizing-projects-layout`,
  `@sec-organizing-projects-metadata`), reading an error message
  (`@sec-getting-help-errors`), regular expressions
  (`@sec-text-tools-regex`), the shebang line
  (`@sec-linux-system-scripts`), Chapter 8's numbered scripts
  (`@sec-shell-scripts-pipeline`) and saving them with git
  (`@sec-shell-scripts-git`), and where Python fits
  (`@sec-language-landscape-r-python`). Chapter 12 is **not** in Know:
  this chapter does not require it (see *What this chapter builds
  on*).
- **Have:** on the laptop, either column of the *Input state* table
  (one run after Chapter 3; four runs after Chapter 10, which is
  what the catch-up script builds): the book environment (Chapter 2; its tagged release already
  holds pandas, matplotlib, seaborn, Biopython, pysam, and ipykernel),
  `data/raw/SRR6357070_1/_2.fastq.gz` (and Chapter 10's six more),
  `samplesheet_upstream.csv`,
  `reads.tsv`, and `samples.tsv` (Chapter 3), the `data/ref` link, and
  `results/read_counts.tsv` and `results/gtf_feature_counts.tsv` from
  Chapter 8's scripts. The script already makes both results at
  `STATE` ≥ 9 by running `src/run_all.sh`. Chapter 12's files are
  there too, unused. The callout ends "Skipped ahead? On the laptop:
  `bash ~/bioinf-computing-setup.sh 13` (@sec-book-setup-skipping)".
- **Adds to the project:** `src/05_read_quality.py`, two lines in
  `.vscode/settings.json`, and `jobs/05_read_quality.sbatch`, so
  drafting includes:
  - **Snapshot** `setup/snapshots/ch13/`: `src/05_read_quality.py`,
    `.vscode/settings.json`, and `jobs/05_read_quality.sbatch` (with
    `#SBATCH --account=<project>`, which the script already handles),
    each a `block` row in `snapshots/index.tsv`. Only one block in the
    chapter may carry `filename="src/05_read_quality.py"`
    (`tests/check-setup.R`): the annotated copy and the breakages use
    other labels. `.vscode/settings.json` (decided 2026-12-09:
    snapshot and commit): Chapter 12 §2 already writes this file with
    the R extension's `r.rterm.*` / `r.rpath.*` settings; this chapter
    adds `python.defaultInterpreterPath` and
    `jupyter.notebookFileRoot` (both `${workspaceFolder}/…`, no
    personal paths) and shows the **whole** file, so the block check
    works. If Chapter 12's R recipe needs absolute paths, those cannot
    go in a snapshot: decide with Chapter 12's draft. `.vscode`
    joins `first_commit()`'s file list for `STATE` ≥ 14. Its outputs
    (`results/read_quality_SRR6357070_1.*`) are not made unless
    Chapter 14's plan reads them; if it does, add a run step beside
    the existing `run_all.sh` step. Practice files (`hello.py`,
    `explore.py`, `try-env/`) stay in `ch13/`.
  - **Script:** `LAST_KNOWN` raised to 14. No new folder or download,
    so no `STATE` step and no manifest row.
  - **Environment:** the Python packages go into `setup/pixi.toml` and
    `pixi.lock` (*Examples and data*). Add the new pair's row to
    `setup/env-versions.tsv`. The script replaces a reader's pair that
    matches an older book version, with `.bak` copies, and keeps an
    edited one (`chapter_12.md`, *Decisions (Austin, 2026-12-09)* 3).
  - **Test:** `tests/catchup/ch14.sh` checks that state: `import` of
    each package, `pixi run python src/05_read_quality.py` writing its
    TSV for `SRR6357070_1`, and Chapter 14's first commands once that
    plan exists. Add 14 to CI's chapter list.
  - **Chapter 2:** a row in `tbl-setup-by-chapter`: "| 14 |
    @sec-python-essentials's script `src/05_read_quality.py` |".
  - **Done when** `make check` and `HOME=$(mktemp -d) bash
    tests/catchup/run.sh 14` pass.

**Two sittings.** Sitting A (§1–§7) ends with a checked, saved table;
sitting B (§8–§10) ends with the supplied script's TSV and PNG and a
clean rerun. Required: all of §1–§10 except blocks marked
*extension* or *reference*. §5–§6 are required for readers who did
Chapter 12 too: Python's indexing, list, and missing-value rules differ
from R's. Extensions: §2 notebooks, §3 reference block and the `pixi add`
practice, §7 many-file concatenation and Polars, exercise 4 (needs
Chapter 10's local data), §11.

1. **What this chapter does.** Learning-goals callout. One paragraph:
   Python is the other everyday language (Chapter 11): single-cell,
   machine learning, much of proteomics, and many tools you run
   (MultiQC, Snakemake) are written in it. This chapter teaches enough
   to run, read, and adapt Python, not to write packages. *Start
   hands-on (laptop, project folder):* `pixi run python --version` (→
   `Python 3.12.16`, *checked*), then `pixi run python -c
   'print(200000 // 4)'` → `50000`: Chapter 8's line count turned into
   reads. Key idea: "Python is a program like seqkit; which copy of
   Python runs decides which packages you have." [key idea]

2. **Running Python: the REPL, scripts, and VS Code.**
   *(a) REPL:* `pixi run python`, the `>>>` prompt, `200000 // 4`
   (the value is shown), `help(len)` (Chapter 4's promise; its example
   `help(open)` works the same way; `q` leaves the pager), `exit()` or Ctrl-D. One captured REPL session with
   `>>>` so readers recognize it; elsewhere code blocks are
   prompt-free.
   *(b) Script:* `mkdir -p ~/bioinf-computing/ch13`; readers save the
   supplied two-line `hello.py`:

   ```python
   n_reads = 200000 // 4
   n_reads
   ```

   `pixi run python ~/bioinf-computing/ch13/hello.py` prints
   **nothing**: a bare expression shows its value only in the REPL; a
   script needs `print(n_reads)`. Before editing, `bash hello.py` on
   the same two-line file (`script-needs-bash` revisited; *checked*:
   `hello.py: line 1: n_reads: command not found` and the same for
   line 2, status 127): bash read Python as shell commands. Readers
   then add `print(...)` and an f-string (`print(f"{n_reads}
   reads")`) and rerun. Then add `#!/usr/bin/env python3`, `chmod
   u+x`, and run `pixi run ~/bioinf-computing/ch13/hello.py`
   (Chapter 7's promise).
   *(c) Which Python?* `pixi run python -c 'import sys;
   print(sys.executable)'` → `…/bioinf-computing/.pixi/envs/default/bin/
   python`; then, outside pixi, `type -a python3` lists whatever other
   Pythons the computer has (macOS system or Homebrew; Ubuntu's
   `/usr/bin/python3`; a cluster module). *Then name it:* an
   **interpreter** runs Python code; a computer often has several
   installations, each with its own packages; `pixi run` puts the
   environment's first on `PATH` (Chapter 7), `pixi shell` does it for a
   session. A bare `python3` **may** be a different installation, with
   or without the packages you expect; `sys.executable` tells you which
   ran. Misconception `one-python`.
   *(d) VS Code:* install the Python extension (Chapter 2's table);
   open the project folder; add `python.defaultInterpreterPath`
   (`${workspaceFolder}/.pixi/envs/default/bin/python`) to the
   project's `.vscode/settings.json` (decided 2026-12-09; the
   extension did not find `.pixi` by itself on the Mac, WSL, or Ceres,
   *Open questions*); fallback: **Python: Select Interpreter** →
   **Enter interpreter path…** → the absolute path. Run with the ▷
   button (Run Python File in Terminal; no default shortcut, Chapter
   2's *Keys and buttons* tip); the terminal it opens shows the
   command and folder used.
   Readers paste the `sys.executable` line into `hello.py` and confirm
   the same path. One successful script before anything else.
   *(e) Cells and notebooks (after the first script works):* `# %%`
   lines split a `.py` file into cells that run in VS Code's
   **Interactive Window**; this needs the **Jupyter** extension and
   `ipykernel` in the environment (included in the book environment,
   *Open questions* 3–4, decided), and the **kernel** chosen in the window's
   kernel picker, which is a separate control from Select Interpreter
   and has two levels: **Select Kernel** → **Python Environments…** →
   the one under `.pixi`. Check with `import sys;
   print(sys.executable)` and `from pathlib import Path;
   print(Path.cwd())` in a cell: cells start in the file's folder
   until `jupyter.notebookFileRoot` (`${workspaceFolder}`, in the same
   `settings.json`) is set, then **Developer: Reload Window**;
   restarting the kernel is not enough. One *On Windows (WSL)* margin
   note: Install puts extensions in WSL, which is right; in Settings
   use the **Workspace** tab, not **Remote [WSL: Ubuntu]**; Ctrl where
   the text says Cmd. The file
   stays a plain script that `pixi run python` still runs. Notebooks
   (`.ipynb`, *extension*): code, output, and text together; JupyterLab
   is an Open OnDemand app on SCINet and Nova (Chapter 2). Pitfall:
   cells can run in any order, so a notebook can show results its code
   no longer produces; **Restart and Run All** before trusting or
   sharing one (`notebook-is-the-record`). `ide-required` closes for
   Python. Recommendation, said plainly: scripts in `src/` are the
   project's record; the REPL, cells, and notebooks are for trying
   things. [`fig-ways-to-run-python`, `tbl-run-python`;
   misconceptions `one-python`, `notebook-is-the-record`; self-check]

3. **Packages and package managers.** Placed here because every later
   section imports something.
   *(a) Importing (required).* In the REPL: `import math`,
   `math.sqrt(2)`; `from pathlib import Path`,
   `sorted(Path("data/raw").glob("*.fastq.gz"))` (two files after
   Chapter 3, eight after Chapter 10 or the catch-up script); `import pandas as pd`, `pd.__version__` → `3.1.1`; `from Bio
   import SeqIO`. *Then name it:* the **standard library** comes with
   Python (`math`, `re`, `gzip`, `pathlib`, `statistics`, `csv`); other
   packages are **installed** into an environment once and **imported**
   in every fresh run of Python (the Python form of Chapter 12's
   `installed-means-loaded`); short names (`pd`, `np`, `plt`, `sns`,
   `pl`) are conventions every tutorial uses. Chapter 5's promise:
   `import count-reads` is a `SyntaxError`, so Python files use `_`.
   Shadowing: do not name a practice file `pandas.py`, `Bio.py`, or
   `statistics.py`; Python finds your file first (it searches the
   script's folder before installed packages). Diagnostic, supplied:
   `print(pd.__file__)` shows where a module was loaded from (inside
   `.pixi/envs/default/…` is right).
   *(b) Where packages come from (required, short).*
   `fig-package-sources`: **PyPI** (Python Package Index; installed
   with `pip` or `uv`; Python distributions, which may include compiled
   code and command-line programs) and **conda-forge** / **Bioconda**
   (installed with conda, mamba, or pixi; Python packages **and**
   non-Python tools such as seqkit, samtools, R). The name you install
   (the **distribution** name) can differ from the name you import:
   `tbl-import-names` (biopython → `Bio`, scikit-learn → `sklearn`,
   pyyaml → `yaml`). The book environment already holds pandas,
   matplotlib, seaborn, Biopython, pysam, and ipykernel, from the
   tagged `pixi.toml` + `pixi.lock` (Chapter 2's locked install;
   *Open questions* 3, decided), so every reader has the same tested versions:
   `pixi list pandas` shows it.
   *(c) `ModuleNotFoundError` (required).* A captured traceback (*to
   capture* with a second Python that lacks Biopython; readers
   reproduce it only if `type -a python3` showed another installation,
   and never uninstall anything to force it). The message means "this
   interpreter could not find a module by that name". Causes, in the
   order to check: the wrong interpreter (`sys.executable`); a
   misspelled or wrong import name (`import biopython`); the package
   really is not in this environment; a broken dependency inside it.
   Misconceptions `pip-fixes-modulenotfound`,
   `package-name-is-import-name`.
   *(d) The managers you will meet (reference block).*
   `tbl-package-managers` with a **role** column: pip (installs from
   PyPI), `python -m venv` (creates an environment; installs nothing),
   uv (creates environments and installs from PyPI, with a lockfile),
   conda / mamba (environments and installs from conda channels), pixi
   (project environments from conda channels and PyPI, with a
   lockfile), `module load python` (selects the site's Python; installs
   nothing). Columns: role · installs from · non-Python tools? ·
   lockfile? · where you meet it · in this book. Builds on Chapter 2's
   `tbl-software-tools` (all languages) and adds the Python detail; one
   line: a `pip install git+https://…` names a tag or commit (`@<commit>`),
   depth in Chapter 23 (added 2026-12-03). Three mistakes, each
   with what readers see:
   - `pip install` into a system or Homebrew Python: on Ubuntu 26.04
     (WSL) readers first see `Command 'pip' not found, but can be
     installed with: sudo apt install python3-pip` (captured; Ubuntu's
     Python ships without pip); one sentence then says that even with
     pip, Ubuntu's and Homebrew's Pythons refuse with
     `externally-managed-environment`, citing PEP 668 itself
     (peps.python.org; decided 2026-12-09, no `sudo` on the test
     machine). The fix is an environment, not
     `--break-system-packages`.
   - `sudo pip install`: changes the computer's own Python; impossible
     on a cluster (`need-sudo-to-install` revisited).
   - `pip install --user` on a cluster after `module load python`:
     installs into a user site folder in home (the small tier, Chapter
     10); compatible Python installations that load the user site can
     all see it, which can cause clashes; virtual environments
     normally ignore it (Python's `site` and `venv` docs). SCINet and
     ISU guidance *to check* (Appendix A).
   One rule for the book environment: never a bare `pip install`
   inside it; use `pixi add` (or `pixi add --pypi` for a PyPI-only
   package), then `pixi install`, so `pixi.toml` and `pixi.lock` record
   the change and the package is installed.
   *(e) Practice (extension):* in a throwaway workspace, never the
   project: `pixi init ~/bioinf-computing/ch13/try-env`, `cd` there,
   `pixi add python=3.12 polars`, `pixi install`, look at `pixi.toml`
   and the size of
   `pixi.lock`, `pixi run python -c 'import polars; print(polars.__version__)'`,
   then delete the folder. Size, said honestly: adding the chapter's
   six packages to the book environment took it from 1.1 GB and about
   12,000 regular files to 1.5 GB and about 33,000 (*checked*, Mac,
   2026-11-24, `du -sh .pixi`, `find .pixi -type f | wc -l`; a regular-
   file count, not a site's inode measure; the biggest additions are
   `jedi`, via `ipykernel`, and statsmodels/scipy, via seaborn).
   *Then documentation:* each package's user guide (pandas User Guide,
   Biopython Tutorial and Cookbook, matplotlib gallery) is the Python
   form of R's vignettes; check that its version matches yours
   (`docs-match-my-version`). [`fig-package-sources`,
   `tbl-import-names`, `tbl-package-managers`; misconceptions
   `pip-fixes-modulenotfound`, `package-name-is-import-name`; tip "add
   packages with pixi, not pip"; self-check]

4. **Objects, assignment, and calling functions.** *Start hands-on
   (REPL):* `run = "SRR6357070"`, `n_lines = 200000`, `n_reads =
   n_lines // 4`; `len(run)` → `10`; `run.startswith("SRR")` → `True`;
   `"SRR6357070_1.fastq.gz".removesuffix(".fastq.gz")` →
   `'SRR6357070_1'`; `.split("_")` → `['SRR6357070', '1']`;
   `round(35.21487, 2)` → `35.21`, then `round(number=35.21487,
   ndigits=2)`; `print("reads", n_reads, sep="\t")`. *Then name it:*
   `=` gives a name to a value (an object); a **function** takes
   inputs and returns a value; **arguments** go by position or by
   **keyword** (`sep="\t"`), and `help(print)` lists both with defaults;
   a **method** is a function that belongs to an object, called with a
   dot. Python is case-sensitive. Chapter 6's promise: `import re`,
   `re.search(r"^SRR[0-9]+", run)` (a match, which counts as true),
   one sentence on raw strings. Margin note for Chapter 12 readers
   (`<-` vs `=`, `nchar()` vs `len()`, `paste0()` vs f-strings).
   [`tbl-r-python-basics` (*Open questions* 2, decided); self-check]

5. **Types and numbers.** *Start hands-on (REPL):* `type(50000)` →
   `<class 'int'>`; `type(50000 / 4)` → `<class 'float'>` (`/`
   always gives a float: since Python 3 it is true division, so the
   result does not depend on whether the inputs happen to be whole
   numbers, PEP 238; `//` is floor division; this keeps Chapter 11's
   "explains why"); `7 /
   2` → `3.5`, `7 // 2` → `3` (Chapter 8's bash `$(( 7 / 2 ))` gives
   `3`); `type("50000")` → `str`; `"50000" + 1` → `TypeError: can only
   concatenate str (not "int") to str` (*checked*); `int("50000") + 1` → `50001`. Booleans: `padj
   = 0.03`, `padj < 0.05` → `True`; `==` compares, `=` assigns. Then
   `import math` (beside its first use): `0.1 + 0.2` →
   `0.30000000000000004`; `0.1 + 0.2 == 0.3` → `False`;
   `math.isclose(0.1 + 0.2, 0.3)` → `True` (*checked*; `0.1 * 3 ==
   0.3` also `False`). Rule, as the review asked: **compare computed
   decimals with a tolerance you can justify**; whole numbers, counts,
   and IDs compare exactly; a decision threshold such as `padj < 0.05`
   stays an exact comparison. `math.isclose` uses a relative tolerance
   and no absolute one by default; `numpy.isclose` has different
   defaults, including an absolute tolerance of `1e-08`, which can
   swallow very small numbers such as p-values (one sentence; Chapter
   36). Missing values: `None` (type `NoneType`, "no value", used for
   settings: test with `x is None`) and `float("nan")` (a float value,
   "not a number", what pandas uses for a missing number by default):
   `float("nan") == float("nan")` → `False` (*checked* with
   `np.nan`), so tables use `.isna()` (§7); `<NA>` is pandas' other
   missing marker, recognized when seen (§7). *Then name it:*
   `tbl-python-types` (type · example · usually comes from · watch out
   for: `int`, `float`, `str`, `bool`, `NoneType`; NaN as a row under
   `float`). Bioinformatics framing: counts are whole numbers, but
   "whole number" is about the values, not the storage type: `10.0` is
   still whole; averages and p-values are `float`; anything read from a
   text file starts as text until a reader (pandas) or you convert it.
   Python's own `int` has no fixed size limit (memory only); pandas
   and NumPy columns use `int64`, which does (Chapter 36; the text
   says this next to §7's first `dtypes`). Misconceptions
   `float-equals` (shared with Chapter 12) and
   `nan-equals-nan`. [`tbl-python-types`; misconception callout;
   self-check]

6. **Collections and control flow: lists, dicts, loops, `if`.**
   *Start hands-on (REPL, or `# %%` cells):* `runs = ["SRR6357070",
   "SRR6357071", "SRR6357072", "SRR6357076"]` (typed in; no files
   needed); `len(runs)` → `4`; `runs[0]`, `runs[-1]`; `runs[1:3]` →
   two items: **indexes start at 0, and a slice stops before its end
   position** (pointer to Chapter 17's 0-based vs 1-based
   coordinates). Lists are not R vectors: `[10, 20] * 2` → `[10, 20,
   10, 20]` (*checked*); arithmetic on many numbers at once is pandas'
   or NumPy's job (§7). `runs.append("SRR6357073")` changes the list in
   place; `other = runs` makes a second **name** for the same list, not
   a copy (one line; append to `other`, `runs` changes too). Then a
   dict: `sample_of = {"SRR6357070": "WT_REP1", "SRR6357071":
   "WT_REP1", "SRR6357072": "WT_REP2", "SRR6357076":
   "RAP1_IAA_30M_REP1"}`; `sample_of["SRR6357072"]`;
   `sample_of["SRR0000000"]` → `KeyError` (seen again in §10);
   `.get(key)` returns `None` instead; `"SRR6357070" in sample_of` →
   `True`. Then the control flow the supplied script uses:

   ```python
   kept = []
   for run in runs:
       if run in sample_of:
           kept.append(run)
       else:
           print(f"{run}: no sample label")
   print(kept)
   ```

   Names: the colon starts a block; the **indented** lines (four
   spaces) are the block; a missing indent is an `IndentationError`;
   `if` / `else`; `in`; `.append()`. `set(sample_of.values())` → three
   labels for four runs (Chapter 3's "runs are the unique key"). One
   line each so readers recognize them in supplied code: tuples
   (`(start, end)`), list comprehensions (`[r for r in runs if
   r.endswith("0")]`), and `def … return` (the supplied script has one
   function; §10 annotates it). *Then name it:* `tbl-collections`
   (list · dict · set · tuple: written as, ordered?, look up by, typical
   use). Writing functions and classes: Chapter 34. [`tbl-collections`;
   self-check]

7. **Tables with pandas.** *Start hands-on*, in
   `~/bioinf-computing/ch13/explore.py`, run from the project folder
   with `pixi run python ~/bioinf-computing/ch13/explore.py` (each
   value wrapped in `print()`; the same file also runs cell by cell):

   ```python
   import pandas as pd
   read_counts = pd.read_csv("results/read_counts.tsv", sep="\t")
   print(read_counts.shape)     # (2, 8); (8, 8) after Chapter 10
   print(read_counts.dtypes)    # file str, ..., num_seqs int64, avg_len float64
   print(read_counts.head())
   ```

   (*checked* on the baseline 2-row file: `num_seqs`, `sum_len`,
   `min_len`, `max_len` `int64`; `avg_len` `float64`; text columns
   `str`.) The variable is `read_counts`: **reads per file**, not gene
   counts. Then selection: `read_counts["num_seqs"]` (a column, a
   **Series**); `read_counts[["file", "num_seqs"]]`;
   `read_counts["num_seqs"] == 50000` (a column of booleans);
   `read_counts.loc[read_counts["num_seqs"] == 50000, ["file",
   "num_seqs"]]` (rows by condition, columns by name);
   `read_counts.iloc[0]` (the first row **by position**). One sentence:
   `.loc` uses labels and conditions, `.iloc` positions; the row labels
   0, 1, … happen to look like positions, but after filtering they
   need not.
   *Then the upstream sample sheet* (every reader has it from Chapter
   3): `sheet = pd.read_csv("data/meta/samplesheet_upstream.csv")`
   (comma-separated: no `sep`); `sheet.shape` → `(7, 4)`;
   `sheet["sample"].is_unique` → `False`;
   `sheet["sample"].value_counts()` → `WT_REP1` 2, `RAP1_UNINDUCED_REP2`
   2, the other three 1 (*checked*); `sheet["fastq_2"].isna().sum()` →
   `3` (the three runs the test uses single-end; *checked*). Lesson:
   check shape, IDs, and missing values right after reading; sample
   labels here are not unique, which is why the project keys on runs.
   *Then filtering with missing values* (the 4-row toy shared with
   Chapter 12, typed in):

   ```python
   res = pd.DataFrame({"gene": ["g1", "g2", "g3", "g4"],
                       "padj": [0.01, float("nan"), 0.20, 0.03]})
   keep = res["padj"].notna() & (res["padj"] < 0.05)
   print(res.loc[keep])
   ```

   Rows `g1` and `g4` (labels 0 and 3; *checked*). Names: `&` (and),
   `|` (or), `~` (not) combine columns of booleans; each comparison in
   parentheses; Python's `and` / `or` do not work on columns. With a
   NaN, `res["padj"] < 0.05` is already `False`, so pandas drops the
   unknown row silently; the `.notna()` makes that choice visible. An
   unknown `padj` is **excluded**, not turned into a pass or a zero.
   (Chapter 12 readers: pandas behaves like dplyr's `filter()`, which
   also drops the row; only base R's `res[res$padj < 0.05, ]` adds an
   all-`NA` row.) *Then save it* in the practice
   folder: `res.loc[keep].to_csv(Path.home() / "bioinf-computing" /
   "ch13" / "significant.tsv", sep="\t", index=False)` (with `from pathlib
   import Path`), then `head ~/bioinf-computing/ch13/significant.tsv`
   in the terminal; one
   sentence on `index=False` (otherwise pandas writes its row labels as
   an extra unnamed first column). Read, check, filter, write: a whole
   small task.
   *Then the same answer two ways:* the reference annotation, with the
   nine GTF column names given in code:

   ```python
   gtf_columns = ["seqname", "source", "feature", "start", "end",
                  "score", "strand", "frame", "attribute"]
   gtf = pd.read_csv("data/ref/genes.gtf.gz", sep="\t", comment="#",
                     header=None, names=gtf_columns)
   print(gtf.shape)                                 # (600, 9)
   mine = gtf["feature"].value_counts().sort_index()
   shell = pd.read_csv("results/gtf_feature_counts.tsv", sep="\t",
                       index_col="feature")["count"].sort_index()
   print(mine.equals(shell))                        # True
   ```

   (pandas reads `.gz` directly; counts *checked*: CDS 118, exon 129,
   start_codon 115, stop_codon 114, transcript 124, total 600.) Both
   sorted by feature name so order does not decide the answer;
   `.equals` also compares dtypes (*checked*: `True`; both columns
   `int64`, both named `count`, index `feature`).
   Said plainly: counting feature rows is neither gene quantification
   nor a GTF parser; the attribute column is left alone (Chapter 17).
   One computed column, named for what it is, assigned with `.loc` on
   the transcript rows of the table itself: `is_tx = gtf["feature"] ==
   "transcript"`, then `gtf.loc[is_tx, "genomic_span_bp"] =
   gtf.loc[is_tx, "end"] - gtf.loc[is_tx, "start"] + 1` (a
   whole-column assignment would fill every row, as `int64`): a transcript's span
   on the chromosome, **including introns**, not its spliced length;
   `+ 1` because GTF positions are 1-based and inclusive (Chapter 17;
   *checked* over the 124 transcripts: min 73, median 795, mean 1,216.9,
   max 4,614 bp; the new column is `float64` with NaN on the other
   rows, because only transcript rows get a value). pandas 3 note (background callout): text
   columns show as `str` where older tutorials show `object`; and a
   chained assignment such as `gtf[gtf["feature"] == "transcript"]["x"]
   = …` changes a temporary copy, never `gtf` (copy-on-write; pandas
   prints a `ChainedAssignmentError` **warning**, not an error, and
   `gtf` is unchanged, *checked*), so assign with `.loc[rows, "col"] =
   …`; check the version when an online
   answer looks different.
   *Then two type surprises* (`PLAN_CHAPTERS.md`): a supplied
   `toy_counts.csv` (columns `id`, `count`; one blank count; IDs
   `00123`, `00456`, `00789`, **all digits**: a single non-numeric ID
   keeps the whole column as text and hides surprise 2, *checked*): (1) by default the count column becomes `float64` and
   prints `10.0, nan, 30.0` (*checked*): the values are still whole,
   only the storage changed, and neither `int()` nor rounding repairs a
   missing value; `dtype={"count": "Int64"}` (capital I, pandas'
   nullable integer) keeps whole numbers and shows the gap as `<NA>`
   (*checked*: `[10, <NA>, 30]`). (2) The IDs are read as the
   numbers `123`, `456`, `789` (*checked*); `dtype={"id": "str"}` keeps it. Chapter 14
   goes further on both.
   *Extension: many files into one table* (readers with Chapter 10's
   array results): `sorted(Path("results").glob("stats_*.tsv"))`, read
   each, `pd.concat(...)` → four rows. *Extension: Polars* in one
   paragraph and one line, `pl.read_csv("results/read_counts.tsv",
   separator="\t")`: a newer data-frame library, fast and
   multi-threaded, different syntax; readers will meet both; the book
   uses pandas because most bioinformatics code and answers do. Not in
   the book environment (`pixi add` practice in §3 installs it in a
   throwaway workspace). Joins: Chapter 14. [`fig-dataframe-anatomy`,
   `tbl-pandas-first-checks`; background callout "pandas 3";
   misconception `nan-equals-nan` (revisited); self-check]

8. **Reading biological records: Biopython (and pysam).** *Start
   hands-on* (one record first, then a loop):

   ```python
   import gzip
   from Bio import SeqIO

   path = "data/raw/SRR6357070_1.fastq.gz"
   with gzip.open(path, "rt") as handle:
       records = SeqIO.parse(handle, "fastq")
       first = next(records)
       print(first.id)                                   # SRR6357070.25017281
       print(len(first.seq))                             # 101
       print(first.letter_annotations["phred_quality"][:10])
       # [33, 33, 33, 33, 33, 37, 37, 37, 37, 37]
   ```

   (*checked*.) Names: `with … as` opens a file and closes it at the
   end of the block; `"rt"` reads text from a gzip file; `SeqIO.parse`
   gives one record at a time (an **iterator**); `next()` takes the
   next one, and it is then used up. Use the records inside the `with`
   block: after it, the file is closed. Point at Chapter 1: the
   characters `BBBBBFFFFF` are the numbers 33 and 37; Biopython did the
   conversion; Chapter 15 explains it. Then reopen and loop:

   ```python
   import statistics
   from Bio.SeqUtils import gc_fraction

   n = 0
   qualities = []
   with gzip.open(path, "rt") as handle:
       for record in SeqIO.parse(handle, "fastq"):
           n += 1
           qualities.append(statistics.mean(record.letter_annotations["phred_quality"]))
   print(n, round(statistics.mean(qualities), 2))   # 50000 35.21
   ```

   (*checked*: 50,000; 35.21; min 15.86, max 36.80.) The metric is
   named in the text as **the arithmetic mean of the base Phred scores
   in each read**, averaged over reads. Cross-check what **can** be
   cross-checked with seqkit: the read count (`pixi run seqkit stats`,
   Chapter 8's table) and GC with the same definition (`pixi run
   seqkit fx2tab -n -i -g …` gives per-read GC % without `N`s in the
   denominator; on one read with five `N`s, 32.29%, as
   `gc_fraction`; per-read IDs compared, allowing for seqkit printing 2
   decimals; *to check* the join of the two outputs on ID). Quality is
   **not** cross-checked against `seqkit fx2tab -q`: seqkit averages
   error probabilities and converts back, a different statistic
   (*checked*: its per-read values average 32.05, and the first read
   gives 36.39 against 36.60; seqkit's usage page documents this). One
   sentence: two tools can both be right and disagree because they
   compute different things; Chapter 15 explains this one.
   *Then pysam (brief, recognition):* `pysam.FastxFile` reads the same
   file and gives `name`, `sequence`, and `quality` as characters; its
   real job is BAM, CRAM, and VCF (Chapters 16–17), which is why it is
   in the environment. No timing comparison in the text (one laptop
   run is not a benchmark). *Then name it:* use a parser library for
   formats; a hand-written "every fourth line" loop is easy to get
   subtly wrong (`grep-at-counts-reads` revisited). `tbl-bio-python-
   packages`, short and recognition only (no imports): Biopython,
   pysam, pyfaidx, scanpy / anndata (Transcriptomics), MultiQC (a tool
   written in Python); column "where in the series". [`fig-seqrecord`,
   `tbl-bio-python-packages`; misconception `parse-it-myself`;
   self-check]

9. **A quick plot.** *Start hands-on:* one histogram of per-read mean
   quality, seaborn drawing on matplotlib axes:

   ```python
   import matplotlib.pyplot as plt
   import seaborn as sns
   fig, ax = plt.subplots(figsize=(6, 4))
   sns.histplot(x=qualities, binwidth=1, color="#0072B2", ax=ax)
   ax.set_xlabel("Mean base quality per read (Phred)")
   ax.set_ylabel("Reads")
   ax.set_title("SRR6357070_1.fastq.gz")
   fig.savefig("results/…png", dpi=150)
   plt.close(fig)
   ```

   (Okabe-Ito blue; bin width *to decide* after seeing it.) *Then
   name it:* a **figure** holds one or more **axes**; seaborn draws
   statistical plots onto matplotlib axes; `savefig` writes a file;
   `plt.close` frees it (matters in loops); `plt.show()` needs a
   screen, which a cluster job does not have (§11). Lesson from the
   plot: most reads sit near 35–37, with a tail of low-quality reads;
   what to do about them is Genomics (QC and trimming).
   [`fig-quality-hist` (the plot itself, rendered once, light);
   self-check]

10. **Running a supplied script and reading a traceback.** *Start
    hands-on:* readers save the supplied `src/05_read_quality.py`
    (about 55 lines, embedded in the chapter to copy, as Chapter 10's
    job scripts are), read it with the annotated version beside it,
    run it from the project folder in a fresh terminal (the Outcome
    check), and commit it (Chapter 8's git routine). It is another
    analysis script, numbered in the order it was added, not a step
    `run_all.sh` calls. Annotations name the parts readers met in §3–§9:
    imports; the **settings block** (`INPUT`, `OUTDIR`, `MAX_READS =
    None`); the function `read_stats(record)` and its `return`; the
    `for` loop with `.append()`; an `if MAX_READS is not None` check;
    building the DataFrame; writing the TSV and the plot; the summary
    line.
    *Then adapt it (required):* change `INPUT` to
    `SRR6357070_2.fastq.gz`, rerun, check the new files. *Then a quick
    test run:* set `MAX_READS = 1000`; the summary says `first 1000
    reads only` (so a partial run cannot pass for a full one).
    *Then break it on purpose*, three supplied one-line edits: (a) a
    misspelled path → `FileNotFoundError: [Errno 2] No such file or
    directory: 'data/raw/SRR6357070_3.fastq.gz'`; (b) a wrong column
    name in the summary step → `KeyError: 'Mean_quality'`; (c) a
    misspelled import (`from Bio import SeqIo`) → `ImportError: cannot
    import name 'SeqIo' from 'Bio' (…/site-packages/Bio/__init__.py)`
    (all three *checked* with the draft script in
    `chapter_13_checks.md`, Block C; replaces the old
    "run with bare `python3`" variant, which does not fail for readers
    whose `python3` has Biopython; the wrong-interpreter traceback stays
    as a captured example in §3). Each traceback shown in full with
    `fig-traceback-anatomy`: "Traceback (most recent call last)" means
    the first frame is where the script started and the last frame
    where it failed; the **last line** names the error type and
    message; the **frame naming your file** is where to look, often
    above frames inside pandas or Biopython, which you do not edit. It
    shows the script's **full path** (`File
    "/home/you/bioinf-computing/src/05_read_quality.py", line 55`):
    Python records the main script's absolute path, even when it was
    run as `src/05_read_quality.py` (*checked*). The `KeyError` case
    is **two chained tracebacks**: pandas' own `KeyError` from four
    frames inside pandas, then "The above exception was the direct
    cause of the following exception:", then a second traceback whose
    first frame is the reader's line (*checked*); read from the bottom
    up to the first frame that names your file. The `FileNotFoundError`
    run stops before writing anything, so the previous run's TSV and
    PNG stay as they were, and no summary line is printed (*checked*):
    a stale output file is not proof of a fresh run. This is
    the Python form of `last-line-is-the-error`: the last line **is** the
    error, but the cause is in the last frame from your own code, and
    warnings printed earlier can matter. `tbl-python-errors` (completes
    Chapter 4's `tbl-common-errors` for Python): `ModuleNotFoundError`,
    `ImportError`, `FileNotFoundError`, `KeyError`, `NameError`,
    `TypeError`, `ValueError` (`int("50,000")`), `IndentationError`,
    `SyntaxError`, `AttributeError`; columns: message · usual cause ·
    first check. Relative paths start from the **current folder**, so
    run from the project root (`relative-to-script` revisited). Clean
    reruns: after editing, run the script in a **fresh** process
    (`pixi run python …`, or restart the Interactive Window's kernel)
    so old variables cannot hide an error (Chapter 12's
    `my-session-is-the-script`, revisited for Python).
    [`fig-traceback-anatomy`, `tbl-python-errors`; misconception
    `last-line-is-the-error` (revisited); pitfall "run from the project
    root"; self-check]

11. **Python on the cluster (extension, short).** *Start hands-on (read
    the job script; no cluster needed):* `jobs/05_read_quality.sbatch`,
    Chapter 10's pattern, complete: submitted from the project folder,
    `mkdir -p logs` first, `--cpus-per-task=1`, `export MPLBACKEND=Agg`
    (predictable plotting without a screen), `pixi run python
    src/05_read_quality.py`; checked afterwards with `sacct` **and**
    `wc -l` / `head` of the TSV (Chapter 10: `COMPLETED` is not a
    result). Points: (1) the same environment through `pixi run`, not
    `module load python` plus a separate `pip install`; (2) one CPU is
    the right start for this script, because ordinary CPython 3.12 runs
    its Python-level work on one core at a time (Chapter 1's GIL row);
    compiled parts of libraries can use more, so importing a library
    proves nothing about parallel work; (3) libraries with their own
    thread pools may start more threads than the job holds unless told:
    set the limit in the job **before Python starts**, e.g.
    `POLARS_MAX_THREADS=$SLURM_CPUS_PER_TASK`, and for NumPy the
    variable that matches its math library (`OPENBLAS_NUM_THREADS` for
    OpenBLAS, `MKL_NUM_THREADS` for MKL; `OMP_NUM_THREADS` is common
    but not universal). Which library NumPy uses is **not** shown by
    `numpy.show_config()` for conda-forge's NumPy, which names only the
    generic interface (`blas 3.9.0`, *checked*); `threadpoolctl`'s
    `threadpool_info()` (not in the book environment: `pixi exec`
    or a mention only) names the real one (OpenBLAS, OpenMP build) and
    its thread count (*checked* on the laptop: 16 by default, 2 with the
    variables set; whether to show it in the chapter or only mention
    it, after the cluster check). `os.cpu_count()` shows what the node has (or what is visible
    to you), not your allocation (Chapter 10's `cpus-sets-threads`;
    *to check* what it prints in a 2-CPU job on Ceres and Nova). Depth:
    Chapter 35. [one callout; self-check]

12. **Summary and exercises.** Summary bullets (one per section; the
    R/Python comparison is §4's `tbl-r-python-basics`); exercises.

## Visuals and teaching aids

### Figures (SVG, §7)

Color roles (STYLE-GUIDE §2): `given` for data files (FASTQ, TSVs,
sample sheets); `ref` for the reference annotation (`genes.gtf.gz`);
`good` only for checks that pass (counts match, `is_unique` true where
it should be); `warn` only for pitfalls (a stray `pip`, a shadowing
file, the failing frame); interpreters, environments, and code in
neutral `ink`, `line`, `surface`; library frames `muted`. Outcomes
labeled in text, never color alone.

| Label | Section | Kind | What it shows |
|:------|:-------:|:-----|:--------------|
| `fig-ways-to-run-python` | 2 | static | Entry points (terminal `pixi run python file.py`, REPL `>>>`, VS Code "Run Python File in Terminal", Interactive Window / notebook) all pointing at **one** interpreter box, `.pixi/envs/default/bin/python`, with its packages inside. Labels on the arrows: "Select Interpreter" on the VS Code run arrow, "kernel picker" on the Interactive Window arrow. A second interpreter box, "another Python installation (its own packages, maybe not yours)", reached by a bare `python3`; `sys.executable` shown as the way to tell them apart. |
| `fig-package-sources` | 3 | static | Left: PyPI (Python distributions) and conda-forge / Bioconda (Python packages and tools: seqkit, samtools, R). Middle: installers (pip, uv; conda, mamba, pixi). Right: environments (the book's pixi environment, a venv) and a system Python with a no-entry mark for `sudo pip` (`warn`). Under it: "install once per environment → `import` in every run"; `pixi add` writes `pixi.toml` and `pixi.lock`. |
| `fig-dataframe-anatomy` | 7 | static | `results/read_counts.tsv` as text (tabs as →) above the same data as a DataFrame: column names, row labels (0, 1), dtypes row (`str`, `int64`, `float64`), `.shape` `(2, 8)` (the one-run baseline; the caption gives `(8, 8)` after Chapter 10); one column highlighted as a Series; a boolean column `num_seqs == 50000` selecting rows through `.loc`. |
| `fig-seqrecord` | 8 | static | One FASTQ record (Chapter 1's real first record, cut to 20 bases) mapped to a Biopython `SeqRecord`: `.id`, `.description`, `.seq`, `.letter_annotations["phred_quality"]`, with `B`→33, `F`→37 under the characters. No encoding rule (Chapter 15). |
| `fig-traceback-anatomy` | 10 | static | The captured `KeyError` traceback with brackets: "most recent call last" arrow; library frames `muted` ("not where to edit"); the "direct cause" line between the two chained tracebacks; the frame naming `…/src/05_read_quality.py", line 55` (full path, shortened with `…` only if the figure must) highlighted (`warn`, "your line"); the last line "error type: message". Real text. |

Stepped figure: none (considered "what `pixi run python` does"; the
static figure plus a sentence is enough).

### Interactive figure (Observable JS, optional)

- None. (A float explorer belongs in Chapter 36 if anywhere.)

### Tables (§5)

| Label | Section | Columns |
|:------|:-------:|:--------|
| `tbl-run-python` | 2 | Way · how to start · needs · good for · keeps a record? — script (`pixi run python file.py`), REPL, VS Code Run Python File in Terminal, `# %%` cells (Jupyter extension, `ipykernel`, kernel), notebook (`.ipynb`), JupyterLab on Open OnDemand |
| `tbl-import-names` | 3 | Install name · import as · what it is — pandas `pd`, numpy `np`, matplotlib `matplotlib.pyplot as plt`, seaborn `sns`, biopython `Bio`, pysam `pysam`, polars `pl`, scikit-learn `sklearn`, pyyaml `yaml` |
| `tbl-package-managers` | 3 | Tool · role · installs from · non-Python tools? · lockfile? · where you meet it · in this book — pip, `python -m venv`, uv, conda / mamba, pixi, `module load python` (reference block) |
| `tbl-r-python-basics` | 4 | Task · R · Python — assign, named argument, help, length, join text, first element (1 vs 0), missing value, load a package (*Open questions* 2, decided) |
| `tbl-python-types` | 5 | Type · example · usually comes from · watch out for — `int`, `float` (with NaN), `str`, `bool`, `NoneType` |
| `tbl-collections` | 6 | Type · written as · ordered? · look up by · use in a pipeline — list, dict, set, tuple |
| `tbl-pandas-first-checks` | 7 | Question · code · what to look for — `.shape`, `.dtypes`, `.head()`, `.is_unique`, `.isna().sum()`, `.value_counts()` |
| `tbl-bio-python-packages` | 8 | Package · what it reads or does · where in the series — Biopython, pysam, pyfaidx, scanpy / anndata, MultiQC |
| `tbl-python-errors` | 10 | Message · usual cause · first check (rows listed in §10) |

(`tbl-pandas-polars` moved out: Chapter 18 or 35.)

### Code (§6)

- **Where commands run:** `filename="Terminal (laptop)"` for `pixi`
  and shell commands (always from `~/bioinf-computing`); `filename="Python
  (REPL)"` for the one captured `>>>` session; `filename="explore.py"`,
  `filename="src/05_read_quality.py"`; `filename="jobs/05_read_quality.sbatch"`
  (§11, compute node). Prompt-free code everywhere readers copy; every
  block that is meant to run on its own carries its own imports.
- **Tier:** *precomputed* for now (*Open questions* 6, decided
  2026-11-24). Chapter 12's Decision 5 is now made (executed R chunks
  with `freeze`), so revisit at drafting: if executed Python chunks
  are adopted, small chunks (§4–§7 values, §8 on the
  2.2 MB FASTQ, §9's plot) run at render from **fixtures inside the
  book repo** with provenance and checksums, never from the author's
  home project or a download during render; otherwise *precomputed*
  with a script in `scripts/` (`ch13_*.py`), as Chapters 1–10.
  Tracebacks, `type -a`, VS Code behavior, and Ubuntu's `pip` message
  are **captured** (`.console`, dated). §11 is shown, not run.
- **Supplied files:** embedded in the chapter for readers to copy and
  save (Chapter 10's convention): `hello.py`, `explore.py`,
  `toy_counts.csv` (four lines), `src/05_read_quality.py`, the three
  one-line breakages, `jobs/05_read_quality.sbatch`. Only fixtures too
  big to paste would need a pinned book-data URL (none so far).
- **`src/05_read_quality.py` behavior** (to write and test before
  drafting): shebang; docstring "run from the project folder: `pixi run
  python src/05_read_quality.py`; written for the 50,000-read teaching
  file (it keeps one summary row per read in memory; Chapter 35 for
  large files)"; imports; settings block; `OUTDIR` created
  (`mkdir(parents=True, exist_ok=True)`); output stem from the full
  name minus `.fastq.gz` (keeps `_1` / `_2`); `read_stats(record)`
  returns id, mean quality, `gc_fraction`; loop over `SeqIO.parse` one
  record at a time, stopping at `MAX_READS` when set; a clear message
  and exit 1 if no reads were read; DataFrame; TSV written with
  `sep="\t", index=False` to a `.tmp` name, then renamed; PNG saved,
  figure closed; summary line printed **only after both files are
  saved**, saying "first N reads only" when `MAX_READS` stopped it. The
  `.tmp` rename protects the TSV from a half-written replacement; it
  does not make the TSV and PNG one unit, so a failed run can leave an
  older PNG: the text says to trust outputs only from a run that
  printed the summary line. No `argparse` (Chapter 34).
- **Annotations** on `explore.py`'s first block, the two Biopython
  blocks, and the script's settings block and function.
- Code style: PEP 8 names, double quotes, f-strings; one sentence that
  `ruff` exists (Chapter 34).

### Plots

- `fig-quality-hist` (§9): histogram of per-read mean Phred quality for
  `SRR6357070_1.fastq.gz`, seaborn on matplotlib, Okabe-Ito blue, axis
  labels with units, rendered once, light; identical to the script's
  PNG. Bin width *to decide*.

### Animation (manim)

- None.

### Callouts (§3, at most ~3 per screen)

| Section | Type | Content |
|:-------:|:-----|:--------|
| 1 | Learning goals | the five goals above |
| 1 | Key idea | Which copy of Python runs decides which packages you have: use `pixi run python`, and check with `sys.executable`. |
| 2 | Misconception | `one-python` |
| 2 | Misconception | `notebook-is-the-record` |
| 3 | Misconception | `pip-fixes-modulenotfound` |
| 3 | Tip | Add packages with `pixi add` (or `pixi add --pypi`), then `pixi install`; never a bare `pip install` or `sudo`. |
| 5 | Misconception | `float-equals` |
| 7 | Background | pandas 3: `str` columns, and chained assignment never changes the original; assign with `.loc`. |
| 8 | Misconception | `parse-it-myself` |
| 10 | Misconception | `last-line-is-the-error` (Python form) |
| 10 | Pitfall | Run scripts from the project root; relative paths start from the current folder. |
| 11 | Pitfall | Thread pools may exceed the job's CPUs; set the limit before Python starts. |

### Self-checks and exercises (§4)

- **Self-checks** (one per concept section, answer folded):
  - §2: You add `n_reads` as the last line of a script and run it.
    Nothing prints. Why? (A bare expression shows its value
    only in the REPL; use `print()`.)
  - §3: `import Bio` fails in VS Code's Interactive Window but works
    with `pixi run python`. What do you check first? (Which Python the
    window's kernel uses: `sys.executable`; pick the book environment
    in the kernel picker.)
  - §3: You need scikit-learn. What do you install, and what do you
    import? (`scikit-learn`, through the environment's manager;
    `import sklearn`.)
  - §4: In `print("a", "b", sep="")`, which argument is a keyword
    argument, and what does it change? (`sep`; no space between items.)
  - §5: A count read from a text file is `"50000"`. What does `"50000"
    * 2` give? (`'5000050000'`, the text repeated; convert first.)
  - §6: `runs[4]` on the four-run list? (`IndexError`: indexes run
    0–3.) And `runs[1:3]`? (Items 1 and 2.)
  - §7: After reading a count table, the count column is `float64`.
    One likely cause, and one way to keep whole numbers? (A missing
    value; `dtype={"count": "Int64"}`.)
  - §7: `res[res["padj"] < 0.05]` on a table with NaNs: are the NaN
    rows kept? (No: NaN < 0.05 is `False`; write `.notna() &` to make
    the choice visible.)
  - §8: You call `next(records)` after the `with` block ends. What goes
    wrong? (The file is closed; use records inside the block.)
  - §10: The last line is `KeyError: 'Mean_quality'`; the frame above
    it is inside pandas. Where do you look? (The last frame that names
    your script.)
  - §11: A job holds 2 CPUs on a large node and runs a Polars script.
    Can Polars start more threads than 2? How do you limit it? (Yes, it
    may; set `POLARS_MAX_THREADS` from `SLURM_CPUS_PER_TASK` before
    Python starts.)
- **Exercises** (core: run, inspect, adapt supplied code; laptop):
  1. **Which Python?** Record in `NOTEBOOK.md` the `sys.executable`
     printed by `pixi run python`, by VS Code's Run Python File in
     Terminal, and (if used) by the Interactive Window; they should
     match. Then `type -a python3` outside pixi; explain any difference
     in one sentence.
  2. **Explore the upstream sample sheet.** In `explore.py`: shape;
     the runs of one repeated label; how many rows lack `fastq_2`;
     save the rows that have both files to
     `~/bioinf-computing/ch13/paired_runs.tsv` with `index=False`, and
     `head` it.
  3. **Same answer two ways.** Count transcripts on each strand
     (filter `feature == "transcript"`, then `value_counts()` on
     `strand`; scaffolded) and compare with a Chapter 6 pipeline
     (`zcat | awk | sort | uniq -c`). The numbers must match.
  4. **(Optional; needs Chapter 10's local data step) All four runs.**
     Run `src/05_read_quality.py` on each run's read-1 file (edit
     `INPUT`, or a supplied loop over `data/meta/reads.tsv`); combine
     the summary lines into one table.
  5. **Fix three tracebacks.** For each supplied breakage, record the
     failing line number and error type in `NOTEBOOK.md`, then fix it
     and confirm a clean rerun prints the summary line.
  6. **(Optional) Notebook round trip.** Open `explore.py`'s cells in
     the Interactive Window or as a notebook, run cells out of order to
     produce a stale result, then restart and run all; note what
     changed.

## Examples and data

- **Toy examples:** REPL values (§4–§6); `hello.py`; the 4-row `padj`
  table (§7, shared with Chapter 12); `toy_counts.csv` (header plus
  three rows: one blank count, all-digit IDs `00123`, `00456`,
  `00789`); the three breakages.
- **Running dataset:** the baseline project files only (input table
  above): `data/raw/SRR6357070_1.fastq.gz` (50,000 reads, 101 bases,
  280 `N` bases in all; *checked*), `results/read_counts.tsv` (2 rows; 8 after Chapter 10),
  `data/meta/samplesheet_upstream.csv` (7 rows; *checked*),
  `data/ref/genes.gtf.gz` (600 rows, 5 feature types; *checked*),
  `results/gtf_feature_counts.tsv`. Chapter 10's extra files only in
  extensions.
- **New results:** `results/read_quality_SRR6357070_1.tsv` and `.png`
  (and `_2` after the adaptation).
- **`data/README.md`:** no new third-party files. Render fixtures, if
  executed chunks are adopted, listed there with checksums.
- **Book environment:** `setup/pixi.toml` gains pandas, matplotlib,
  seaborn (full, not `seaborn-base`), biopython, pysam, ipykernel, in
  the tagged release (*Open questions* 3–4, decided). Polars not included. Measure size and
  file count on Linux and on cluster project storage before tagging,
  with the same package set as the Mac measurement.
- **Where commands run:** laptop throughout; §11 compute node
  (captured).

## Misconceptions

New entries for `misconceptions.yml`:

- `one-python`: "`python` is `python`: if pandas is installed, any
  Python can import it." Each installation has its own packages; a bare
  `python3` may be a different one. Check with `sys.executable`; use
  `pixi run python`. Probe: §3 self-check (Interactive Window kernel).
  [§2 callout]
- `pip-fixes-modulenotfound`: "`ModuleNotFoundError` means: run `pip
  install` (with `sudo` if it complains)." The message means this
  interpreter could not find that module name; check which Python ran
  and the import name first; install, if needed, with the environment's
  manager, never `sudo`. Probe: "`import biopython` fails although the
  package is installed. Why?" (Correct: the import name is `Bio`.)
  [§3 callout]
- `package-name-is-import-name`: "I import a package by the name I
  installed." Often different (biopython → `Bio`, scikit-learn →
  `sklearn`). Probe: §3 self-check. [§3 table]
- `nan-equals-nan`: "`x == np.nan` finds missing values." NaN equals
  nothing, itself included; use `.isna()` / `.notna()`. Probe: "How many
  rows does `df[df["padj"] == np.nan]` return?" (Zero.) [§5 text, §7]
- `notebook-is-the-record`: "If the notebook shows the result, its code
  produces that result." Cells run in any order and outputs stay after
  code changes; restart and run all; keep project code in scripts.
  Probe: exercise 6. [§2 callout]
- `parse-it-myself`: "FASTQ is simple text, so a quick loop or regex is
  as good as a library." Parsers handle the format's rules and edge
  cases; use Biopython or pysam. Probe: "Why can't you count reads by
  counting lines that start with `@`?" (`@` can start a quality line.)
  [§8 callout]

Shared with Chapter 12 (one entry, both chapters listed):
`float-equals` (this plan's original id, which Chapter 12's revised
plan adopted; an interim switch to `decimals-compare-exactly` is
undone). Reality wording to cover both languages:
computed decimals are stored approximately, so compare them with a
justified tolerance (`isTRUE(all.equal())`; `math.isclose()`);
counts, IDs, and decision thresholds compare exactly. Probe for Python:
"Is `0.1 * 3 == 0.3`?" (`False`; *checked*.)

Revisited (add `13-python-essentials` to their `chapters:`):
`ide-required` (§2), `script-needs-bash` (§2), `need-sudo-to-install`
(§3), `installed-means-loaded` (§3, from Chapter 12),
`docs-match-my-version` (§3, §7), `last-line-is-the-error` (§10),
`relative-to-script` (§10), `my-session-is-the-script` (§10, from
Chapter 12), `grep-at-counts-reads` (§8), `cpus-sets-threads` (§11),
`no-error-means-correct` (§8: two tools, two different "mean
qualities"; check what was computed).

## Links to other chapters and books

- **Builds on:** Chapters 1, 2, 3, 4, 5, 6, 7, 8, 10 (as listed above);
  11 (why Python); 12 (same concepts in R, optional).
- **Leads to:** 14 (tables in depth, joins, types), 15 (FASTQ, Phred,
  why quality summaries differ), 16–17 (pysam; GTF columns and
  coordinates), 18 (Parquet, `.h5ad`; pandas vs Polars), 19 (DuckDB
  from Python), 20 (APIs; Biopython's Entrez), 23 (environments in
  depth), 26 (MultiQC is Python), 34 (functions, argparse, tests), 35
  (parallelism; large files), 36 (floats and integers).
- **Other books:** Transcriptomics (scanpy / anndata); Proteomics &
  Metabolomics (Python-heavy); Statistics for Omics.

## Official links to include

- Python: docs.python.org/3 (tutorial, incl. "The Module Search Path";
  library reference for `math`, `pathlib`, `gzip`, `re`, `statistics`,
  `site`, `venv`); PEP 8; PEP 668.
- Packaging: packaging.python.org (installing packages; virtual
  environments; "distribution package vs import package"); pypi.org;
  conda-forge.org; bioconda.github.io; pixi docs (`pixi run`, `pixi
  add`, PyPI dependencies); docs.astral.sh/uv.
- pandas: pandas.pydata.org (User Guide: indexing and boolean
  indexing, nullable integer data type, copy-on-write; "What's new in
  3.0"); numpy.org (`isclose`; thread/global-state configuration);
  polars: docs.pola.rs (thread pool size).
- Biopython: biopython.org (Tutorial and Cookbook; `SeqIO`;
  `Bio.SeqUtils.gc_fraction`); pysam.readthedocs.io; seqkit usage page
  (bioinf.shenwei.me/seqkit/usage, `fx2tab` quality note).
- Plotting: matplotlib.org (gallery; backends); seaborn.pydata.org.
- Editors: code.visualstudio.com/docs/python (environments; Jupyter
  support in `.py` files / Interactive Window); VS Code kernel
  management page; jupyter.org.
- SCINet and ISU Python/Jupyter pages (Appendix A links).

## Further reading (candidates)

Final list 3–6 annotated picks; official guides first. Verify papers
with scite and fetch BibTeX from the DOI (STYLE-GUIDE §9):

- The Python Tutorial (docs.python.org) — the official second pass.
- Python Packaging User Guide, "Installing packages" — what pip,
  venv, and PyPI do.
- pandas, "10 minutes to pandas" / User Guide — the table operations
  used here and more.
- Biopython Tutorial and Cookbook — `SeqIO` and beyond.
- Rule et al. 2019, "Ten simple rules for writing and sharing
  computational analyses in Jupyter Notebooks", *PLOS Comput Biol*
  (doi:10.1371/journal.pcbi.1007007) — if notebooks stay prominent.
- Software papers for citation beside first use, not necessarily
  further reading: Cock et al. 2009 (Biopython,
  doi:10.1093/bioinformatics/btp163), McKinney 2010 (pandas,
  doi:10.25080/Majora-92bf1922-00a), Hunter 2007 (matplotlib,
  doi:10.1109/MCSE.2007.55), Waskom 2021 (seaborn,
  doi:10.21105/joss.03021).

## Parallel with Chapter 12

- Same section order where topics match (run → packages → objects →
  types → collections → tables → plot → supplied script and errors).
  Chapter 12 keeps packages later (its §6): R loads ggplot2 late
  without trouble, so no change there (*Open questions* 9, decided).
- Shared: the 4-row `padj` toy (and the different NaN/NA filtering
  behavior, stated in both); `float-equals`; "install once,
  load/import every run"; clean reruns in a fresh process; the
  locked-environment route for packages.
- Complementary, not mirrored: Chapter 12 uses the gene count matrix
  and DESeq2 table; this chapter uses read files, read records, and the
  sample sheet. No DESeq2 here.
- Script numbering: `src/04_count_summary.R` (Chapter 12),
  `src/05_read_quality.py` (here); neither is a `run_all.sh` step.
- Tabs vs separate chapters: separate (*Open questions* 2, decided).

## Checks to capture

Before drafting (laptop unless said). Hands-on steps for the machines
I can't reach are in `chapter_13_checks.md`; the Mac terminal parts of
checks 3 and 5–8 were run there on 2026-11-24.

1. Tagged environment with the chosen package set: `pixi install
   --locked` time (cold cache), size, regular-file count; on Mac, WSL
   Ubuntu 26.04, Nova `/work`, Ceres project storage. *Mac (warm
   cache):* 1.1 GB, 12,001 files → 1.5 GB, 33,045 files.
2. *Done 2026-11-24 (Mac):* `seaborn-base` instead of `seaborn` →
   `sns.histplot` works, but scipy stays; only statsmodels drops
   (1.5 GB either way; 30,212 vs 33,045 files). Not clearly smaller,
   so full `seaborn`.
3. `type -a python3`; the `ModuleNotFoundError` from a second Python
   lacking Biopython (*Mac done*: python.org 3.13.2 and Xcode 3.9.6,
   `No module named 'Bio'`); Ubuntu's `pip` not found message from WSL
   (PEP 668 is cited, not captured; *Open questions* 11).
4. *Done* (`chapter_13_checks.md` Results 1.1–2.2.1): Select
   Interpreter did not find `.pixi` (Mac, WSL, Ceres); Run Python File
   has no shortcut; Jupyter extension and the two-level kernel picker;
   `notebookFileRoot` needs Reload Window. The follow-up is item 12.
5. *Mac done:* the draft `src/05_read_quality.py` prints the Outcome
   line; `wc -l` 50001; header; PNG 900 × 600; 8.9 s, peak 215 MB; same
   TSV on rerun (MD5 `9400ad7b…`); `_2` gives 34.88 and 40.26%;
   `MAX_READS = 1000` labeled; the failed rerun leaves old outputs.
   Linux machines: same MD5?
6. *Mac done:* the three breakages, `"50000" + 1`, `int("50,000")`,
   `bash hello.py`.
7. *Mac done:* seqkit read count; per-read GC from `fx2tab -n -i -g`
   joined on ID: all 50,000 within seqkit's two-decimal rounding.
8. *Mac done:* `mine.equals(shell)` `True`; `genomic_span_bp` summary.
9. Cluster: `jobs/05_read_quality.sbatch` on Nova and Ceres (`sacct`
   plus TSV check); `os.cpu_count()` vs the CPUs the process may use,
   Polars' pool, and OpenBLAS threads (`threadpoolctl`) in a 2-CPU job,
   with and without the limits; `module spider python`.
10. Appendix A: SCINet and ISU guidance on `pip install --user` and
    Python modules.
11. Python engine for executed chunks (knitr + reticulate selecting the
    book Python, or Jupyter with an explicit kernel), tested in a clean
    render and in the GitHub Action, which installs Quarto only today.
    Chapter 12's Decision 5 is made (executed R with `freeze`); test
    the Python engine with Chapter 12's draft.
12. VS Code interpreter setting (decided 2026-12-09): with
    `"python.defaultInterpreterPath":
    "${workspaceFolder}/.pixi/envs/default/bin/python"` in the
    project's `.vscode/settings.json`, does the Python extension pick
    the pixi Python without a prompt? On the Mac, WSL, Nova (OnDemand
    VS Code), and Ceres. Record the interpreter shown in the status bar
    and `sys.executable` from a `# %%` cell. Also capture the WSL
    `pip install pandas` message for §3.

## Austin's notes

-

## Open questions

All nine were answered on 2026-11-24 (Austin, each the recommended
option); kept here as a record. The later items (VS Code checks, 10,
11) were answered on 2026-12-09. No open questions remain.

**New, from the Intel Mac VS Code check (2026-12-04,
`chapter_13_checks.md` Result 1.1–1.3), answered 2026-12-09 (Austin,
interactive selection, each the recommended option):**

- **Pointing VS Code at the pixi Python.** Python 2026.10.0 with
  Python Environments 1.46.0 did not list `.pixi` and picked
  `/usr/local/bin/python3` 3.13.2 as "Recommended"; "Enter interpreter
  path…" worked only with the absolute path. (Nova's OnDemand VS Code
  found it by itself, labeled "Pixi"; Ceres did not.) Options: teach
  the absolute path; set `python.defaultInterpreterPath` to
  `${workspaceFolder}/.pixi/envs/default/bin/python` in
  `.vscode/settings.json` (not tested); or recommend the Pixi
  extension the Python Environments extension now suggests (not
  tested).
  *Decided:* readers add `python.defaultInterpreterPath` to the
  project's `.vscode/settings.json` (shown as
  `filename=".vscode/settings.json (your project)"`); "Enter
  interpreter path…" with the absolute path is the fallback. Test the
  setting on the Mac, WSL, Nova, and Ceres before drafting (*Checks to
  capture*); if it fails somewhere, the fallback becomes the main
  route there.
- **The Jupyter extension is required for `# %%` cells.** Without it
  there are no Run Cell links. Is it in Chapter 2's extension table?
  *Decided and done (2026-12-09):* Chapter 2's `tbl-vscode-extensions`
  has the row "Jupyter · Microsoft · `# %%` cells and notebooks ·
  remote side · @sec-python-essentials".
- **`jupyter.notebookFileRoot`** needs a Reload Window (Mac, Ceres) or
  a new Interactive window (Nova); a kernel Restart is not enough. Say
  so in §2's cell section.
  *Decided:* §2 says, after the setting: Command Palette → **Developer:
  Reload Window**; restarting the kernel is not enough.
- **For Chapter 2's VS Code section:** answer the folder trust prompt
  "Yes" (otherwise Restricted Mode silently disables the Python
  extension); write shortcuts so the key is unmistakable, e.g.
  **Cmd + ,** (comma), not "Cmd-," (Austin misread it); Cmd-K in a
  focused terminal clears it instead of starting a chord. Run Python
  File has no default shortcut: point to the ▷ button.
  *Decided and done (2026-12-09):* a *Keys and buttons* tip after
  `fig-vscode-window` in Chapter 2 covers the shortcut style
  ({{< kbd Cmd-, >}} (comma)), Cmd + K clearing a focused terminal on
  a Mac, and the ▷ button; the comma rule is also in the theme's
  STYLE-GUIDE (*Keyboard keys*). The trust-prompt "yes" was already in
  Chapter 2; the Restricted Mode warning was not added.
- **WSL (2026-12-05, `chapter_13_checks.md` Result 2.2.1)** repeats
  the Mac: the extension picks Ubuntu's `/usr/bin/python3` 3.14.4 and
  lists nothing else; the absolute path works; cells run in `src/`
  until `notebookFileRoot` + Reload Window. Extensions installed with
  the plain **Install** button go to WSL. Settings has a third tab,
  **Remote [WSL: Ubuntu]**: say which tab to use (Workspace). The
  notebook kernel picker has two levels (Select Kernel → **Python
  Environments…** → list); say so, Austin thought nothing was offered.
  On Windows write shortcuts as **Ctrl + Shift + P** etc.
  *Decided:* one *On Windows (WSL)* margin note in §2 (Install puts
  extensions in WSL, which is right; Settings: the **Workspace** tab,
  not **Remote [WSL: Ubuntu]**; Ctrl where the text says Cmd). The
  two-level kernel picker (Select Kernel → **Python Environments…** →
  the one under `.pixi`) goes in the main text, since it applies on
  every platform.

1. **Script number.** *Decided:* `src/05_read_quality.py`, after
   Chapter 12's `04`; an analysis script, not a `run_all.sh` step.
2. **R/Python tabs.** *Decided:* separate chapters, a small
   task-equivalence table (`tbl-r-python-basics`), and margin notes.
3. **Adding packages.** *Decided:* the required packages go in the
   tagged `pixi.toml` + `pixi.lock`, installed by Chapter 2's locked
   route; one optional `pixi add` in a throwaway workspace (§3e).
4. **seaborn vs seaborn-base; ipykernel.** *Decided:* full `seaborn`
   and `ipykernel`. Test (Mac, 2026-11-24): `seaborn-base` draws the
   histogram but still pulls in scipy; it drops only statsmodels
   (1.5 GB either way; 30,212 vs 33,045 files), so it is not clearly
   smaller (*Checks to capture* 2).
5. **REPL prompts.** *Decided:* one captured `>>>` session in §2;
   prompt-free code elsewhere.
6. **Executed Python in the book.** *Decided for now:* precomputed
   output (`.console` blocks; figures from `scripts/ch13_*.py`); the
   GitHub Action stays Quarto-only. Chapter 12's Decision 5 is now
   made (executed R chunks with `freeze`); revisit at drafting (engine: Jupyter or knitr + reticulate; fixtures in the
   repo with checksums; the Action then needs the environment).
7. **Polars.** *Decided:* recognition and one line here (extension);
   syntax comparison and speed in Chapter 18 or 35.
8. **pandas 3.** *Decided:* teach the tested version and `.loc` habits;
   history in one background callout; no warning about older pandas in
   cluster modules (the book does not use them).
9. **Chapter 12 alignment.** *Decided:* wording only, and already done:
   Chapter 12's revised plan says it "does not promise a mirror".
   Chapter 12 keeps packages in its §6. The shared misconception id is
   `float-equals` in both plans.
10. **`pixi add` does not install at once in the book environment
    (found 2026-12-01 on WSL).** With the `tools` environment in
    `pixi.toml`, `pixi add` only updates `pixi.toml` and `pixi.lock`;
    the next `pixi run` or `pixi install` installs. §3e's throwaway
    `pixi add` should be followed by `pixi install` (or say the first
    run installs). Same question in `chapter_12.md`.
    *Decided (2026-12-09):* "`pixi add`, then `pixi install`" wherever
    readers add a package (Chapters 2, 12 §6, 13 §3e). Done in Chapter
    2's `tbl-pixi-commands`.
11. **PEP 668 message on Ubuntu 26.04 (found 2026-12-01 on WSL).** The
    system `python3` (3.14.4) is externally managed but ships without
    pip, so a reader sees `Command 'pip' not found, but can be
    installed with: sudo apt install python3-pip`, not the PEP 668
    message. Show that route, or quote the PEP 668 message from a
    source (capturing it needs `sudo apt install python3-pip`).
    *Decided (2026-12-09):* show the real `Command 'pip' not found`
    message (captured on WSL), then one sentence that pip would still
    be refused with `externally-managed-environment`, citing PEP 668
    itself (peps.python.org). No `sudo` on the test machine.

## Review response (2026-11-24)

Response to `chapter_13_codex_review.md`. Each claim was checked before
changing the plan (Mac, 2026-11-24): `pixi run` from a folder without a
manifest fails (*reproduced*); seqkit 2.14.0's per-read `-q` values
average 32.05 and its first read gives 36.39 vs the arithmetic 36.60
(*reproduced*); the file has 280 `N`s, and GC is 0.402493 by read
length, 0.402517 by A+C+G+T, which is also Biopython's `gc_fraction`
(*reproduced*); `dtype={"count": "Int64"}` gives `[10, <NA>, 30]`; the
`padj` filter keeps labels 0 and 3; `[10, 20] * 2` repeats the list
(*reproduced*); the publish workflow installs Quarto only (*read*);
Chapter 12's plan exists (*read*). Chapter 3 gives every reader
`samplesheet_upstream.csv` with 7 rows and repeated labels
(*checked*), which the review did not mention; used instead of a new
four-run fixture.

Accepted and applied:

1. **Scratch files run from the project folder** by path; one
   working-directory rule; `mkdir -p`; `print()` vs bare expressions;
   imports beside first use; `float("nan")` before pandas.
2. **VS Code:** Run Python File in Terminal first; Interactive Window
   needs the Jupyter extension, `ipykernel`, and the kernel picker;
   `sys.executable` and `Path.cwd()` checked in each route; notebooks
   an extension.
3. **Locked environment** as the main route; `pixi add` in a throwaway
   workspace; no "first import fails" demonstration; `ModuleNotFoundError`
   causes listed without "usually"; the bare-`python3` breakage replaced
   by a misspelled import; user-site wording corrected.
4. **Quality and GC defined;** no quality cross-check against seqkit
   `-q` (different statistic, said why); GC cross-checked with matching
   definitions; fraction vs percent; averages over reads.
5. **Input state table;** required steps use baseline files only;
   duplicate labels from the upstream sheet; exercise 4 optional;
   Chapter 12 reconciled (concepts shared, data complementary;
   `read_counts` named as reads per file).
6. **Numeric rules qualified:** default NumPy-backed float vs nullable
   `Int64`; whole values vs storage; Python `int` vs `int64`;
   `NoneType` and NaN as values; "tolerance for computed decimals",
   with `numpy.isclose`'s absolute tolerance noted; thresholds stay
   exact.
7. **Iterator first** (`next()` inside `with`), loop after; script's
   memory limit stated; `MAX_READS` works and is reported; output
   behaviors specified (folder, stem, close figure, empty input,
   `index=False`, summary only after both files).
8. **`genomic_span_bp`,** not "transcript length"; GTF columns in code;
   comparison sorted by feature; "not quantification, not a parser".
9. **Cluster section** reworded for CPython 3.12 and per library;
   thread limits set before Python starts; BLAS-specific variables;
   `MPLBACKEND=Agg`; TSV checked as well as `sacct`.
10. **Missing essentials:** control flow (`if`, `in`, `is None`,
    `return`, `.append()`, aliasing, slice end), the `padj` filter with
    `&`/`~`, `.loc` vs `.iloc`, chained assignment, saving a table,
    module shadowing and `__file__`.
11. **Sequence:** packages moved before first use (§3); two sittings;
    plot in the required route; §5–§6 required for Chapter 12 readers
    too; `tbl-pandas-polars` moved out; bio-package table shortened.
12. **Production:** role column in the managers table; regular-file
    count wording; `ref` color for the GTF; interpreter box relabeled;
    no pysam timing; supplied files embedded (Chapter 10's convention;
    `jobs-url` dropped); render engine and fixtures as an open question;
    further reading led by official guides.

Not adopted, or adopted differently:

- **GTF comparison kept in the required route, not an extension.** The
  review lists it under extensions; its inputs are baseline (Chapter 8
  is core and runs on the laptop), it is short, and it is the
  chapter's second check. It stays required.
- **Duplicate-label lesson uses the existing upstream sheet**, not a new
  four-run metadata fixture: every reader already has it from Chapter
  3, and it also gives a real missing-value column (`fastq_2`), so no
  new file is needed.

## Drafting (2026-12-09)

`chapters/13-python-essentials.qmd` drafted after Chapter 12 was
committed. Decisions taken then (Austin, interactive selection, each the
recommended option):

- **Code tier: captured output** (closes *Open questions* 6). The
  chapter shows output captured by `scripts/ch13_values.py`, which
  builds a scratch project from the pinned test data, prints every
  value, runs the reader's script with its breakages, checks GC against
  seqkit, and writes `figures/quality-hist.png`. The build needs no
  Python. `scripts/ch13_read_quality.py` is the reader's
  `src/05_read_quality.py` byte for byte (also the ch13 snapshot).
- **`.vscode/settings.json` snapshotted** as planned: Chapter 12's R
  lines plus `python.defaultInterpreterPath` and
  `jupyter.notebookFileRoot`, all `${workspaceFolder}` paths; in the
  first commit from `STATE` 14.

What changed from the plan while drafting:

- **The script is 62 lines**, with the plan's later spec (exit with a
  message on an empty input, TSV written as `.tmp` then renamed), so the
  `KeyError` frame is **line 60**, not 55; the import breakage is line
  17, the path breakage line 34. Same TSV MD5 (`9400ad7b…`).
- **Bin width 1** for `fig-quality-hist`.
- **Environment:** a `python` feature in the default environment only
  (as Chapter 12's `r`), so the `tools` environment keeps its solve.
  The solve moved a few shared libraries and `r-base` 4.4.3 to newer
  builds of the same versions. pysam is 0.24.1 on osx-64 in this lock.
  Mac size with R and Python packages: 2.1 GB, 45,297 files (Chapter
  2's Linux figure, 1.9 GB / 24,600 files, predates the Python packages
  and needs remeasuring on Linux).
- §8 adds GC to the loop and prints both averages; the seqkit
  comparison by read ID is done in `ch13_values.py`, quoted in the text.
- §11's thread pitfall reflects the cluster results: in 2-CPU jobs on
  Nova, Ceres, and Atlas, Polars and OpenBLAS already used 2 threads;
  the limits matter on laptops, workstations, and clusters that do not
  restrict what a job sees.
- Figures: `ways-to-run-python`, `package-sources`, `dataframe-anatomy`,
  `seqrecord`, `traceback-anatomy` (all static).

## After the Codex review (2026-12-09)

`reviews/chapter_13_codex_review.md` (of `ca35ea1`); all five findings
taken, with these changes:

- **Script:** `islice(records, MAX_READS)` replaces the `break`, so a
  test run reads no record past the limit; a test run adds
  `_first<N>` to the output names and never replaces the full run's
  files; the summary says `(test run: MAX_READS = N)` beside the real
  read count. 65 lines: the breakages are now lines 38 (path), 63
  (`KeyError`), and 19 (import). TSV MD5 unchanged.
- **Text:** the quick run puts `INPUT` back to read 1 first; `.shape`
  describes the saved table (a reader's two-row table survives
  catch-up); the repeated labels are the fixture's grouping, not
  repeated sequencing; GC is an equal-weight mean of per-read fractions
  (pooled: 40.2516% vs 40.2517%, 280 `N`s in 63 reads), quality equal
  to the per-base mean because all reads have 101 scores; VS Code: add
  the two keys rather than replace the file, the test is
  `sys.executable` (and the working folder) from ▷, not the version
  shown, and `defaultInterpreterPath` is ignored once an interpreter is
  chosen; floor division vs bash for negatives; the `head` preview's
  141; `pixi install --locked` on the cluster; logical CPUs.
- **Test:** `ch14.sh` also checks the PNG.
- Found while checking: seaborn's `histplot(binwidth=1)` computes
  round(range / binwidth) bins, so it fails (`bins must be positive`)
  when all values lie within half a unit (`MAX_READS` of 1 or 2), and
  its bars start at the lowest value (15.86), not a whole number.
  Fixed (Austin, 2026-12-09): both plots pass whole-number edges,
  `bins=range(int(min), int(max) + 2)`; 22 bars from 15 to 37, all
  50,000 reads; `fig-quality-hist` regenerated and its alt text
  recounted (36-37: 33,921; 35-36: 5,002). The `KeyError` line is now 63.
