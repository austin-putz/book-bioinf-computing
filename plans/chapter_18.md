---
title: "Chapter 18 — Efficient data formats"
subtitle: "Chapter plan · overview · chapter drafted 2026-12-14"
date: 2026-12-14
---

**Part:** IV — Data, formats, and references · **Label:** overview ·
**Status:** draft, 2026-12-13, revised 2026-12-14 after the Codex review
and again after a final review (missing boxes written, long shell lines
split, sizes from the final files); open questions decided by Austin
2026-12-14 (*Decisions* near the end). Reviewed by Codex
2026-12-14 (`chapter_18_codex_review.md`); what was taken, changed,
or not taken is under *Codex review* near the end. Numbers marked
*checked* were run on the Intel Mac on 2026-12-13/14 in a **scratch
copy** of the book environment
(`setup/pixi.toml` + `setup/pixi.lock`, with the packages proposed
under *Environment* added: pyarrow 25.0.1, r-arrow 25.0.1, h5py 3.16.0,
hdf5 2.2.0, anndata 0.13.5, bioconductor-rhdf5 2.50.0, r-nanoparquet
0.5.2; seqkit 2.14.0, pandas 3.1.2, R 4.4), on the pinned test files
(`data/raw/SRR6357070_1/_2.fastq.gz`; Chapter 12's
`data/counts/gene_counts.tsv` and `data/meta/count_samples.tsv`), in a
scratch folder, not in the reader's folder. Anything not checked is
*to check* and listed under *Checks to capture*.

Written while the Chapter 17 plan is being built in another session:
nothing here depends on Chapter 17's files, and the places where the
two plans must agree (the `src/` number, `pixi.toml`, the catch-up
script, Chapter 17's binary formats) are settled in *Decisions* 2.

**Code boxes follow the rules of 2026-12-11/12** (STYLE-GUIDE §6:
*Commands and their output*, *Comments in code*, *Where functions come
from*), with Chapter 15 as the model, not Chapter 16. Every box in this
plan is written in its final form: a comment above each command that
needs one, a **transcript** where several commands print and belong
together, a **split** where the text has something to say between
them, and no code annotations. The one exception is §6's optional
dataset block, still described rather than written (*to check*). R comments name the package the first
time; `library()` is shown in the first R box of each section; Python
keeps the module in front (`pd.`, `pq.`, `ad.`).

## From `PLAN_CHAPTERS.md`

- Text vs binary
- R and Python native formats (`.rds`, pickle)
- Arrow and Parquet
- HDF5-based formats (e.g., `.h5ad`) briefly

**Proposed additions** (inside existing topics; each one is a promise
made by a drafted chapter, listed under *What this chapter builds on*,
or a fact found while checking):

- **Magic numbers: the first bytes say what a file is** (§1, §2):
  `file` and `head -c … | od -c` on files readers already have (FASTQ
  gzip, BAM, `.bai`) and on the files this chapter writes (`PAR1`,
  `\211HDF`, `ARROW1`, pickle's `80 05`, `.rds` as gzip). A signature
  is a clue at a known place in the file (usually the start; HDF5 may
  put its own after a user block), and `file`'s answer is a guess: it
  calls a pickle "XENIX 8086 relocatable" (*checked*), and "gzip"
  names only the wrapper, not what is inside.
- **A text table does not keep types or every digit** (§2): base R's
  `write.table()` writes 15 significant digits, so `0.1 + 0.2` read back
  is not equal (*checked*); readr and pandas write enough digits;
  `"007"` comes back as `7` from `read.delim()` and pandas (*checked*).
  Chapter 12's own `deseq2_results.tsv` shows 15-digit numbers.
- **Parquet keeps the type the writer had, guesses included** (§5): a
  table read by readr without column types has `mate` as double, and
  the Parquet file written from it says double, so pandas reads floats
  (*checked*). Set the types before writing. Defaults also differ
  between the languages (*checked* 2026-12-14): R's integers become
  `int32` and pandas' `int64` (but readr, without column types, reads
  whole numbers as doubles, the trap above); readr reads seqkit's `NaN` (87 all-N
  reads have no GC) as the number NaN, pandas as missing, and Parquet
  stores what each had. R prints both files' whole numbers the same
  way, so only the file's schema shows the difference.
- **An honest size comparison** (§5): on this table gzipped TSV
  (888,567 bytes) is smaller than Parquet with its default compression
  (about 1,202,000), and Parquet with zstd is smallest (about 735,000)
  (*checked*). Parquet's wins are types, reading only some columns,
  speed, and one file for R and Python.
- **Rows vs samples in an `.h5ad`** (§7): the same file is 5 × 124
  (samples × genes) in Python's anndata and 124 × 5 in R's rhdf5 by
  default, 5 × 124 with `h5read(…, native = TRUE)` (*checked*): AnnData
  puts observations in rows, Bioconductor genes in rows, and HDF5 and R
  lay out matrices in opposite orders.
- **pandas 3 and pyarrow** (§5): Chapter 14 names pyarrow and says it is in
  the book environment; §5 is where readers first use it.

`PLAN_CHAPTERS.md` and the chapter stub are updated to match when this
plan is agreed.

## What this chapter builds on

Promises made by drafted chapters (each is a `@sec-efficient-formats`
link in the chapter text, *checked* with `grep` 2026-12-13):

- **Chapter 3**: `data/meta/reads.tsv`, written by hand, starts
  `sample<TAB>run…` (`03-organizing-projects.qmd`, *checked*). §1 uses
  it as the known text file. This chapter's own table is named
  `ch18/read_stats.tsv` so the two are never confused (*Decisions* 8).

- **Chapter 5** (`05-shell-basics.qmd`, §*Looking inside files*): `file`
  "looks at the content, not the name"; the pitfall "`cat` on a
  compressed or binary file". §1 opens with `file` again and adds what
  it looks at (the first bytes).
- **Chapter 6** (`@sec-text-tools-compression`): gzip, `zcat`/`gzip
  -dc`, `gzip -t`. Here gzip is the baseline every other format is
  measured against.
- **Chapter 12** (`12-r-essentials.qmd`, `tbl-read-functions`): the
  row "`readRDS()` | base R | (binary) | any R object | … | R's own
  file format (@sec-efficient-formats)"; and "never save the workspace
  (`.RData`)". Kept in §4.
- **Chapter 13**: pandas, `import pandas as pd`, `pixi run python`;
  integers vs floats (`@sec-python-essentials-types`). No forward link
  to keep; §2 and §5 reuse the types.
- **Chapter 14** (`14-tabular-data.qmd`): two promises.
  - Background callout "Text in pandas 3" (line 836 on 2026-12-14): "can store any
    column in the Arrow format (`dtype_backend="pyarrow"`, which needs
    the pyarrow package, **not in the book environment**). Fast table
    formats are @sec-efficient-formats." With this chapter pyarrow
    joined the environment, so the sentence now says "included in the
    book environment" (changed 2026-12-14). §5 shows
    `dtype_backend="pyarrow"` in one line.
  - Line 2230: "Tables too big for memory, and faster formats than
    text (`data.table::fread()`, Polars, Parquet, Arrow) are
    @sec-efficient-formats." Kept in §5 and §6 (`fread()` and Polars
    named in `tbl-ch18-formats`, not installed).
  - Also `reader-keeps-text` (readers guess types) and
    `spreadsheet-is-harmless` (leading zeros): §2's round trip is the
    writing side of the same problem.
- **Chapter 15**: `.fai` as "a small lookup table beside the file";
  `.sra` files are NCBI's own binary format (`sra-file-is-fastq`). One
  line each in §8's table.
- **Chapter 16** (`16-sam-bam-cram.qmd`): BAM is "binary and
  compressed"; `results/align/SRR6357070.sorted.bam` and its `.bai`.
  §1 runs `file` on both (BGZF and "SAMtools BAI … 1 reference
  sequences", *checked* on a toy BAM and, by Codex, on the Chapter 16
  catch-up fixture). CRAM needs its reference
  (`cram-is-just-smaller-bam`): §8 uses it as the example of a format
  that is efficient because it leaves information out of the file.

**Either language (Chapters 14–16's tabsets).** The required path is
the shell, which every reader has: `file`, `od`, `seqkit`, `gzip`,
`h5ls`, and two supplied scripts run with `pixi run`. Every step with R
or Python code is an **R | Python tabset**
(`::: {.panel-tabset group="language"}`, R first), both tabs doing the
same thing with the same output, as Chapter 15. In this chapter the
tabsets carry more of the teaching than in Chapter 15, because R and
Python *are* where `.rds`, pickle, Parquet, and `.h5ad` are written; a
reader who did only one of Chapters 12–13 follows their own tab, and
the text between tabsets is about the formats, not the languages.

| Section | What both tabs do | R | Python |
|:-------:|:------------------|:--|:-------|
| §2 | write `230218` as a 4-byte integer (same 4 bytes as the shell's) | `writeBin(230218L, …)` | `np.array([230218], dtype=np.int32).tofile(…)` |
| §2 | round trip `0.1 + 0.2` and `"007"` through a text table | `write.table()` vs `write_tsv()` (readr), `read.delim()` vs `read_tsv()` | `to_csv()`, `pd.read_csv()` (with and without `dtype={"id": str}`) |
| §4 | read back the file the shell line saved in the language's own format, compare exactly | `readRDS()`, `identical()` | `pd.read_pickle()`, `.equals()` |
| §5 | read both Parquet files (written by the shell lines), show each file's schema, read two columns, summarize by mate | `read_parquet(as_data_frame = FALSE)$schema`, `read_parquet(col_select =)` (arrow) | `pq.read_schema()`, `pd.read_parquet(columns=)` |
| §5 | look inside: schema and size per column | `nanoparquet::read_parquet_metadata()` | `pq.read_metadata()` (pyarrow) |
| §7 | read `counts.h5ad`: dimensions, names, one gene's counts | `h5ls()`, `h5read()` (rhdf5) | `ad.read_h5ad()` (anndata) |
| Ex. 1, 3 | the same blocks on other inputs | as above | as above |

**Input state.**

| Input | Required baseline (from) | Extra state |
|:------|:-------------------------|:------------|
| `data/raw/SRR6357070_1/_2.fastq.gz`, `data/meta/reads.tsv` | Chapter 3 | six more FASTQs and three more rows after Chapter 10 (used only in exercise 4) |
| `data/counts/gene_counts.tsv`, `data/meta/count_samples.tsv`, `data/counts/deseq2_results.tsv` | Chapter 12 | — |
| `results/align/SRR6357070.sorted.bam` + `.bai` | Chapter 16 (or the catch-up script) | — |
| the book environment | Chapter 2, at this chapter's tagged release (*Environment*) | — |
| Chapter 15's shared `genome.fa` and `.fai`; Chapter 17's files | not needed | — |

Every required number comes from the one-run baseline, so every reader
sees the same values. The four-run state changes nothing here except
exercise 4.

**Boundaries.**

- **Chapter 5/6** own `file`, `cat`, gzip; here they are tools for
  looking at bytes.
- **Chapter 14** owns reading and writing text tables (separators,
  quoting, readers' defaults, types after reading). Here: what a text
  table cannot keep, and the formats that keep it.
- **Chapter 16** owns BAM/CRAM and BGZF; **Chapter 17** owns `bgzip`,
  `tabix`, and BCF (confirmed, *Decisions* 2). Here they are
  rows in `tbl-ch18-formats` ("a domain format: use its tools"), never
  re-taught.
- **Chapter 19** owns SQL and DuckDB, including querying Parquet with
  SQL. Here Parquet is read with arrow and pandas only, and §6 names
  DuckDB in one sentence with a forward link. Chapter 18 shows the
  footer and reading only some columns (projection: `read_stats.parquet`
  has one row group, so there is nothing to skip by rows); Chapter 19
  shows filters pushed into the scan, skipping row groups (which
  depends on the statistics the writer stored and on the reader using
  them), and joins.
- **Chapter 35** owns timing and performance. §5 shows one captured
  table of read times on one machine, with "your times will differ",
  and one sentence on warm-up (the first `pd.read_parquet()` in a Python
  session took 1.1 s, later ones 8 ms, *checked*); no benchmarking method. The
  capture script records, for each timed call, what it returns (a
  data frame in memory in every case) and whether it guesses types
  (`read_csv()`, `read_tsv()` as called) or is given them
  (`read_tsv(col_types =)`) or reads them from the file (`.rds`,
  pickle, Parquet, Feather); the table's note says so.
- **Chapter 36** owns how numbers are stored (integer sizes, floating
  point, endianness, text encodings). §2 shows only that `230218` is
  four bytes as a number and seven as text, with a link.
- **Transcriptomics book** owns AnnData, SingleCellExperiment, Seurat,
  and sparse matrices as analysis objects. §7 opens one small `.h5ad`
  to show what HDF5 is, and names the single-cell formats.
- **Chapter 23** owns environments; here one paragraph says the
  chapter's packages came with the tagged environment.

## Outcome and check

- **Outcome:** readers can tell a text file from a binary one by its
  bytes (not its name), say what a text table loses (types, digits,
  leading zeros) and what a binary format keeps, save and reload a
  table in R's and Python's own formats and say why not to share or
  archive those, write a Parquet file that both languages read with
  the same types, read only the columns they need, look inside an
  HDF5 file such as an `.h5ad`, and choose a format for a given job
  (who reads it next, how big, how long it must last).
- **Check (laptop, no cluster):** from the project folder, the same
  summary three ways, from the text table with `awk` and from the
  Parquet file in R and in Python:

  ```{.bash filename="Terminal (laptop)"}
  # -F'\t': tab-separated; NR > 1: skip the header line
  # For each mate ($2): sum of avg_qual ($6), reads, reads below 20
  awk -F'\t' '
    NR > 1 { s[$2] += $6; n[$2]++; if ($6 < 20) low[$2]++ }
    END { for (m in s) printf "%s\t%.2f\t%d\n", m, s[m] / n[m], low[m] }
  ' ch18/read_stats.tsv | sort
  ```

  ```{.console}
  1	32.05	3049
  2	31.94	4252
  ```

  and the §5 tabset prints the same two rows from `ch18/read_stats.parquet`,
  reading only the `mate` and `avg_qual` columns (all three
  *checked*, 2026-12-13). **Same answer three ways**: text, Parquet in
  R, Parquet in Python.

## Learning goals (draft of the opening callout)

By the end of this chapter you should be able to:

1. Tell a text file from a binary one by its first bytes, and name the
   tool that reads each binary format you meet.
2. Explain what a text table loses on the way to disk and back (types,
   digits, leading zeros), and what a binary format keeps.
3. Save and reload an object in R's `.rds` and Python's pickle, and
   say why neither is for sharing or archiving.
4. Write a Parquet file that R and Python both read with the same
   types, read only the columns you need, and explain why a columnar
   file is fast to read.
5. Look inside an HDF5 file such as an `.h5ad`, and choose a format
   for a job from who reads it next, its size, and how long it must
   last.

## Before you start (callout) and the catch-up script

Same form as Chapters 11–16 (`plans/book_folder_setup.md`; checklist
in `setup/README.md`, *Adding a chapter*):

- **Know:** `file` and binary noise (`@sec-shell-basics-viewing`,
  Chapter 5's *Looking inside files*, *checked*) · compressed files
  (`@sec-text-tools-compression`) · reading tables and their types
  (`@sec-tabular-data-types`, `@sec-tabular-data-read-write`) · R or
  Python basics (`@sec-r-essentials-read` or
  `@sec-python-essentials-pandas`) · BAM is binary
  (`@sec-sam-bam-cram-samtools`). "The R and Python blocks use
  @sec-r-essentials or @sec-python-essentials; follow the tab you
  know."
- **Have:** on the laptop, the book folder as Chapter 17 leaves it:
  the book environment at this chapter's tagged release (it adds
  pyarrow and arrow for Parquet, h5py, anndata, and rhdf5 for HDF5;
  a reader who installed the finished book in Chapter 2 already has
  them), `data/raw/SRR6357070_1/_2.fastq.gz` and
  `data/meta/reads.tsv` (Chapter 3), Chapter 12's `data/counts/` and
  `data/meta/count_samples.tsv`, and Chapter 16's
  `results/align/SRR6357070.sorted.bam` and its `.bai`. "This chapter
  adds nothing to the project: its files are practice files in
  `ch18/`." If you changed your `pixi.toml` yourself, the catch-up
  script keeps your copy, so check that the new packages are there:
  one line, `pixi run python -c "import pyarrow, h5py, anndata"` and
  `pixi run Rscript -e "library(arrow); library(rhdf5)"` (the Python
  line prints nothing; the R line prints arrow's "Attaching package"
  note, which is fine; what matters is no error, *checked* on WSL). The callout ends "Skipped ahead? On
  the laptop: `bash ~/bioinf-computing-setup.sh 18`
  (@sec-book-setup-skipping)".
- **Adds to the project:** nothing but the environment (*Decisions* 1). Practice files in `~/bioinf-computing/ch18/`:
  `read_stats.tsv`, `read_stats.tsv.gz`, `read_stats.rds`, `read_stats.pkl`,
  `read_stats.parquet`, `read_stats_r.parquet`, `read_stats_guess.parquet` (§5's
  trap), `read_stats.feather` (§6), `read_stats_zstd.parquet` (exercise 2),
  `make_h5ad.py`, `counts.h5ad`, and §2's toys (`n.txt`, `n.bin`,
  `digits_*.tsv`). Every file a shell command inspects is made by a
  shell command (a `pixi run Rscript -e` or `pixi run python -c` line
  where R or Python does the writing), so a reader who skips both
  tabs can follow. So drafting includes:
  - **No snapshot** (a chapter that adds nothing needs none,
    `setup/README.md` step 2).
  - **Environment:** the packages under *Environment* below join
    `setup/pixi.toml`; a new pair row at the end of
    `setup/env-versions.tsv`. If Chapter 17 also changes the
    environment, the two changes are made one after the other and the
    lock re-solved once (*Decisions* 2). **In place 2026-12-14:** one
    pair for Chapters 17–19, row `2026-12-14-ch17-19`; drafting adds
    no new row.
  - **Script:** `LAST_KNOWN` raised to 19 (Chapter 17's drafting
    raises it to 18 first). No `[ "$STATE" -ge 19 ]` step: the
    environment pair is replaced by the existing rule (a reader's pair
    that matches an older row is replaced, `.bak` kept).
  - **Test:** `tests/catchup/ch19.sh`: the new packages load
    (`library(arrow)`, `library(rhdf5)`, `nanoparquet` installed;
    `import pyarrow, h5py, anndata`; `pixi run h5ls --version`); then
    a **smoke run of this chapter's path** in a temporary `ch18/`
    under the test's book folder: §3's table from the two reads (line
    count and MD5), §4–§5's four shell write lines (both Parquet
    schemas `int32` for `mate` and `length`, 87 nulls in `gc`, the
    per-mate summary 32.05 / 3049, 31.94 / 4252), and §7's
    `make_h5ad.py` on Chapter 12's tables with `h5ls -r` showing
    `X  Dataset {5, 124}`; then Chapter 19's first command. Package
    imports alone leave most of the chapter's inputs unchecked. Add 19
    to CI's chapter list in `.github/workflows/catchup.yml`.
  - **`tests/catchup/ch18.sh`** (written with Chapter 17; its current
    plan already checks only the snapshot, not a generated BED) ends
    with "Chapter 18's first command": §1's `file` line.
  - **Chapter 2:** `tbl-setup-by-chapter` lists, at each starting
    chapter, what the chapters before it added, so this chapter's
    entry is the **19** row: "| 19 | nothing more: @sec-efficient-formats
    adds only packages to the book environment (Parquet and HDF5 for R
    and Python), which every starting chapter gets |". The script
    installs the current environment pair whatever the starting
    chapter, so the row says so rather than promising a step.
  - **Environment checks before publishing:** the combined Chapter
    17 + 18 lock solved once and installed fresh (linux-64,
    osx-arm64, osx-64); an **upgrade** from the last published pair
    (a reader folder at the previous `env-versions.tsv` row is
    replaced, `.bak` kept, and `pixi install --locked` succeeds); and
    `SETUP_URL` in `setup/bioinf-computing-setup.sh` and `setup-url`
    in `_variables.yml` both point at the tag that holds this pair
    (both still say `main`, *checked*).
  - **Done when** `make check` and `HOME=$(mktemp -d) bash
    tests/catchup/run.sh 19` pass.

### Environment

Added to `setup/pixi.toml` (*checked*: solves for linux-64, osx-arm64,
osx-64 with the current lock; **no existing package changes version**,
only additions; the default environment grows from 2.4 GB to 2.6 GB on
osx-64, installed in 18 s from a warm cache):

```toml
# [feature.r.dependencies]
r-arrow = "*"                 # Parquet and Arrow in R (Chapter 18)
r-nanoparquet = "*"           # look inside a Parquet file (Chapter 18)
bioconductor-rhdf5 = "*"      # HDF5 files in R (Chapter 18)

# [feature.python.dependencies]
pyarrow = "*"                 # Parquet and Arrow; pandas uses it (Chapter 18)
h5py = "*"                    # HDF5 files in Python (Chapter 18)
anndata = "*"                 # .h5ad files (Chapter 18)
hdf5 = "*"                    # h5ls, h5dump: look inside HDF5 (Chapter 18)
```

- **arrow in both languages:** r-arrow and pyarrow use the same C++
  library (libarrow 25.0.1, one copy in the environment), so the two
  tabs read and write with the same code underneath.
- **nanoparquet** (0.8 MB) only for §5's look inside: arrow's R
  package does not expose per-column sizes simply (*checked*:
  `ParquetFileReader$create(…)$metadata` gave `NULL` fields). Used
  once, as `nanoparquet::read_parquet_metadata()` (STYLE-GUIDE: `::`
  for a single call to a package the chapter does not load). Kept
  (*Decisions* 4).
- **hdf5** is already pulled in by h5py; listing it says why `h5ls` is
  there.
- **anndata** brings scipy, zarr, and a few small packages (*checked*).
- Not added: polars, data.table, qs2, zarr as a taught tool, DuckDB
  (Chapter 19 decides).

## Sections

Same pattern as Chapters 1–16: each section opens with something
readers run or work out, then names the idea. **Working directory:**
every command runs from the project folder (`cd ~/bioinf-computing`);
practice files live in `ch18/` (made with `mkdir -p ch18` in §1).
Everything runs on the **laptop** in seconds; a login node would do
too. §7's HDF5 commands also work
in project storage on all three clusters (`chapter_18_checks.md`).

**One sitting**, about an hour (overview). Required: §1–§3 and the
shell parts of §4–§7; the tabsets are optional for a reader who knows
neither language, required reading for the rest.

Visual items in brackets are specified under *Visuals and teaching
aids*.

1. **What this chapter does.** Learning-goals callout. One paragraph:
   every file is bytes; until now readers have mostly read text
   (FASTA, FASTQ, TSV, GTF, SAM) and met binary files only as noise
   (Chapter 5) or through their tool (BAM, Chapter 16). This chapter
   is about choosing how to save the tables and matrices readers make
   themselves. *Start hands-on:*

   ```{.bash filename="Terminal (laptop)"}
   mkdir -p ch18
   # file: says what a file holds, from its first bytes, not its name
   file data/meta/reads.tsv data/raw/SRR6357070_1.fastq.gz \
     results/align/SRR6357070.sorted.bam results/align/SRR6357070.sorted.bam.bai
   ```

   ```{.console}
   data/meta/reads.tsv:                           ASCII text
   data/raw/SRR6357070_1.fastq.gz:                gzip compressed data, last modified: Mon Apr 12 16:55:05 2021, from Unix, original size modulo 2^32 12776642
   results/align/SRR6357070.sorted.bam:           Blocked GNU Zip Format (BGZF; gzip compatible), block length …
   results/align/SRR6357070.sorted.bam.bai:       SAMtools BAI (BAM indexing format), with 1 reference sequences
   ```

   (*checked* with file 5.41 on the Mac: the first two lines on the
   reader's files, 2026-12-14; the BAM and `.bai` lines on a toy BAM
   and, by Codex, on the Chapter 16 catch-up fixture. The BAM's block
   length and the padding after the names are copied from the capture
   script's run at drafting; the FASTQ line is long, so the chapter
   may show it cut with "…" and say so. Linux's `file`
   5.39 prints the same on Nova, with block length 492 for Chapter 16's
   real BAM. **Ubuntu 26.04's `file` 5.46 does not recognize BGZF**:
   it calls the BAM "gzip compressed data, extra field, original size
   modulo 2^32 0" (*checked* on WSL 2026-12-14), so the text says some
   versions stop at "gzip", and the next box looks inside.)
   *Then the bytes `file` looked at:*

   ```{.bash .transcript filename="Terminal (laptop)"}
   $ # head -c 4: the first 4 bytes; od -c: show each byte as a character
   $ head -c 4 data/meta/reads.tsv | od -c
   0000000   s   a   m   p
   0000004
   $ # od -t x1: show each byte as a hexadecimal number
   $ head -c 2 data/raw/SRR6357070_1.fastq.gz | od -t x1
   0000000 1f 8b
   0000002
   $ # Inside the BAM's gzip layer: the format's own first bytes
   $ gzip -dc results/align/SRR6357070.sorted.bam | head -c 4 | od -c
   0000000   B   A   M 001
   0000004
   ```

   (`s a m p` is the start of Chapter 3's header `sample<TAB>run…`;
   *checked* by Codex on the catch-up fixture; the same from GNU `od`
   and from uutils 0.10.0 on Ubuntu 26.04, 2026-12-14.) The text file starts with letters; the gzip file starts
   with two bytes that are not characters at all, `1f 8b`, which every
   gzip file starts with. *Then name it:* a **magic number**
   (signature) is a fixed run of bytes at a known place in a format,
   usually the start; `file` compares a file's bytes with a list of
   them and reports its best guess, so it can be fooled (§4 shows it
   calling a pickle an old XENIX program) and it can stop at the
   outside layer: "gzip" says the file is compressed, not what was
   compressed (the BAM just shown; §4's `.rds` is gzip around R's own
   format). The next step after "gzip" is to look inside: `gzip -dc file | head -c 16 |
   od -c` (the §1 self-check asks for it). Key idea: "Every file is bytes. Text
   is bytes that are characters, readable by any tool; a binary format
   stores values in a layout that only its own tools read. Choose by
   who reads the file next, how big it is, and how long it must last."
   [key idea; `tbl-ch18-magic` started here, filled in through the
   chapter]

2. **Text and binary: the same number two ways.** *Start hands-on*
   with chromosome I's length from Chapter 15, 230,218:

   ```{.bash .transcript filename="Terminal (laptop)"}
   $ # The number as text: six digit characters and a newline
   $ printf '230218\n' > ch18/n.txt
   $ # wc -c: count bytes
   $ wc -c < ch18/n.txt
   7
   $ # The same number as a 4-byte integer; \x4a means the byte 4a
   $ printf '\x4a\x83\x03\x00' > ch18/n.bin
   $ # -t d4: read the bytes as 4-byte whole numbers (d: decimal)
   $ od -t d4 ch18/n.bin
   0000000      230218
   0000004
   ```

   (*checked*: 7 bytes; `od -t d4` prints `230218`.) Readers predict first: how many bytes does
   `50000000` take each way? (9 as text with the newline, still 4 as an
   integer.) *Optional R | Python tabset:* write the same integer from
   the language and compare (`writeBin(230218L, "ch18/n_r.bin")` /
   `np.array([230218], dtype=np.int32).tofile("ch18/n_py.bin")`; both 4
   bytes, `cmp` says identical to the shell's, *checked*). One sentence:
   why the bytes look backwards (`4a 83 03 00`, least significant byte
   first) is @sec-numbers-encodings. *Then what text loses* (R | Python
   tabset), a two-row table with an ID and a computed number:

   ::: {.panel-tabset group="language"}
   ## R

   ```{.r .transcript filename="R console (laptop): ch18/explore.R"}
   > library(readr)
   > # Two IDs with leading zeros and two computed numbers
   > x <- data.frame(id = c("007", "010"), p = c(0.1 + 0.2, 1 / 3))
   > # Base R's writer, then readr's write_tsv(), to two files
   > write.table(x, "ch18/digits_base.tsv", sep = "\t", quote = FALSE,
   +             row.names = FALSE)
   > write_tsv(x, "ch18/digits_readr.tsv")
   > # readLines(): the lines of a file as text, as cat would show them
   > readLines("ch18/digits_base.tsv")
   [1] "id\tp"                "007\t0.3"             "010\t0.333333333333333"
   > readLines("ch18/digits_readr.tsv")
   [1] "id\tp"                    "007\t0.30000000000000004" "010\t0.3333333333333333"
   ```

   *Predict first* (split here: will `==` be `TRUE` for each file?):

   ```{.r .transcript filename="R console (laptop): ch18/explore.R"}
   > # Read each file back with its own package's reader
   > back_base <- read.delim("ch18/digits_base.tsv")
   > back_readr <- read_tsv("ch18/digits_readr.tsv", show_col_types = FALSE)
   > # ==: compare with the numbers we started from
   > back_base$p == x$p
   [1] FALSE FALSE
   > back_readr$p == x$p
   [1] TRUE TRUE
   > back_base$id
   [1]  7 10
   > # colClasses: give the type instead of letting R guess it
   > read.delim("ch18/digits_base.tsv", colClasses = c(id = "character"))$id
   [1] "007" "010"
   ```

   ## Python

   ```{.python .transcript filename="Python (laptop): ch18/explore.py"}
   >>> import pandas as pd
   >>> # Two IDs with leading zeros and two computed numbers
   >>> x = pd.DataFrame({"id": ["007", "010"], "p": [0.1 + 0.2, 1 / 3]})
   >>> x.to_csv("ch18/digits_pd.tsv", sep="\t", index=False)
   >>> print(open("ch18/digits_pd.tsv").read())
   id	p
   007	0.30000000000000004
   010	0.3333333333333333

   ```

   *Predict first* (split here, as in the R tab: will `==` be `True`?):

   ```{.python .transcript filename="Python (laptop): ch18/explore.py"}
   >>> # Read the file back with pandas' reader
   >>> back = pd.read_csv("ch18/digits_pd.tsv", sep="\t")
   >>> # ==: compare with the numbers we started from
   >>> (back["p"] == x["p"]).tolist()
   [True, True]
   >>> back["id"].tolist()
   [7, 10]
   >>> # dtype=: give the column's type instead of letting pandas guess
   >>> pd.read_csv("ch18/digits_pd.tsv", sep="\t", dtype={"id": str})["id"].tolist()
   ['007', '010']
   ```
   :::

   (Values *checked* 2026-12-14, both tabs, including readr's read
   back (`TRUE TRUE`; `back_readr$id` is `"007" "010"`, said in the
   text, not printed) and the two explicit types; the exact
   `readLines()` print width *to check* at drafting.) What changed the
   result is the **writer and its settings**, then the **reader's
   guesses**, not text as such: base R's `write.table()` writes 15
   significant digits and loses the last ones; readr's `write_tsv()`
   and pandas' `to_csv()` write enough digits to read back the same
   double; `read.delim()` and pandas guess `007` is a number, readr
   guesses text, and an explicit type (`colClasses`, `dtype=`,
   `col_types`) keeps it whatever the guess. Chapter 12's
   `data/counts/deseq2_results.tsv` has exactly 15 significant digits
   (`0.137526730807469`, *checked*): `scripts/ch12_count_tables.R`
   writes it with base `write.table()` (*checked*), so the text can say
   so. *Then name it* (`tbl-text-binary`): a **text format** stores
   characters, so how many digits are kept depends on the writer and
   every reader re-guesses types; a **binary format** stores typed
   values (a 4-byte integer, an 8-byte double, a string with its
   length), so the formats in this chapter, at the settings used here,
   give back the same values and types that went in. That is a
   property of each format and setting, not of binary as such (a
   format can store 4-byte floats, or compress with loss). Text:
   readable by anyone and any tool, `grep` and `diff` work, survives
   decades; but bigger, slower to parse, no types, digits depend on
   the writer. Binary: compact, fast, typed, can jump to a part; but
   needs its library, and a format can die with its software. **Binary
   is not the same as compressed**: a
   gzipped TSV is compressed text; an uncompressed Parquet file is
   binary (§5). Misconceptions `text-keeps-numbers-exact`,
   `binary-means-compressed`. [`fig-text-vs-binary`,
   `tbl-text-binary`; misconception callout; self-check]

3. **A table worth saving.** *Start hands-on:* one row per read for
   SRR6357070's two files, with seqkit (Chapter 15):

   ```{.bash filename="Terminal (laptop)"}
   # The header line; \t is a tab, \n a newline
   printf 'run\tmate\tread_id\tlength\tgc\tavg_qual\n' > ch18/read_stats.tsv
   # For mate 1, then 2: fx2tab -n: no sequence; -i: ID only;
   # -l: length; -g: GC %; -q: average quality. awk puts the run
   # and mate in front; >> adds to the end of the file
   for m in 1 2; do
     pixi run seqkit fx2tab -n -i -l -g -q data/raw/SRR6357070_$m.fastq.gz |
       awk -v m="$m" 'BEGIN { OFS = "\t" } { print "SRR6357070", m, $0 }' \
         >> ch18/read_stats.tsv
   done
   ```

   (*checked*: the same MD5 as the prototype.) Then a transcript of what it made:

   ```{.bash .transcript filename="Terminal (laptop)"}
   $ head -n 3 ch18/read_stats.tsv
   run	mate	read_id	length	gc	avg_qual
   SRR6357070	1	SRR6357070.25017281	101	42.57	36.39
   SRR6357070	1	SRR6357070.6710070	101	37.62	36.63
   $ # -l: lines; -c: bytes
   $ wc -l -c ch18/read_stats.tsv
    100001 4876261 ch18/read_stats.tsv
   $ # -c: write to the screen; > sends it to the .gz, original kept
   $ gzip -c ch18/read_stats.tsv > ch18/read_stats.tsv.gz
   $ wc -c ch18/read_stats.tsv.gz
   888567 ch18/read_stats.tsv.gz
   ```

   (`gzip -c … >` rather than `gzip -k`: run again after rebuilding
   the TSV, it replaces the `.gz`, where `gzip -k` stops because the
   `.gz` exists.)

   (*checked*: 100,001 lines, 4,876,261 bytes, MD5
   `1e032539741a28ae8315f14aca7694e6`; gzip's default level 888,567
   bytes with Apple's `gzip`; GNU gzip 1.12 gives 888,092, so
   the text says sizes can differ a little, *checked*.) `avg_qual` is
   seqkit's per-read average, the score of the mean error probability
   (Chapter 15 §7; first read 36.39, as there). *Then why this table:*
   100,000 rows is small for a computer and already too big to read by
   eye; a full run has tens of millions of reads. One sentence on what
   dominates the file: the `run` column repeats `SRR6357070` 100,000
   times (1,100,000 of the 4,876,261 bytes, *checked*), and §5 shows a
   format that stores it once. `read_id` has 50,000 different values,
   each twice (once per mate, *checked*), so a row is named by
   `read_id` and `mate` together. One fact for later: 87 reads are
   all `N`, so seqkit writes `NaN` (not a number) for their GC
   (*checked*); §4 reads that as missing. [self-check]

4. **R's and Python's own formats: `.rds` and pickle.** *Start
   hands-on, shell, everyone* (*Decisions* 5, extended to §4 after the
   Codex review): two lines, each running a few lines of R or Python,
   read `ch18/read_stats.tsv` **with the types set** and save it in the
   language's own format. Both readers are told the same three
   things: `mate` and `length` are 32-bit whole numbers, the rest
   text or decimals, and seqkit's `NaN` means missing (pandas reads
   it as missing by itself; readr needs `na =`):

   ```{.bash filename="Terminal (laptop)"}
   # Rscript -e: run R code; col_types: one letter per column (c =
   # text, i = whole number, d = decimal); na: what counts as missing;
   # saveRDS(): save one R object to a file
   pixi run Rscript -e '
     reads <- readr::read_tsv("ch18/read_stats.tsv", col_types = "cicidd",
                              na = c("", "NA", "NaN"))
     saveRDS(reads, "ch18/read_stats.rds")'
   # python -c: run Python code; dtype: the types of two columns;
   # to_pickle(): save the DataFrame to a file
   pixi run python -c '
   import pandas as pd
   reads = pd.read_csv("ch18/read_stats.tsv", sep="\t",
                       dtype={"mate": "int32", "length": "int32"})
   reads.to_pickle("ch18/read_stats.pkl")'
   ```

   (*checked* 2026-12-14: `.rds` 811,589 bytes, `.pkl` 6,878,059;
   both silent. The R line uses `readr::` because it is one call in a
   one-off line, STYLE-GUIDE *Where functions come from*.) *Then read
   back and compare* (R | Python tabset; each tab shows, in its
   comment, that its code is what the shell line ran):

   ::: {.panel-tabset group="language"}
   ## R

   ```{.r .transcript filename="R console (laptop): ch18/explore.R"}
   > library(readr)
   > # The same read as the shell line, then the saved copy
   > reads <- read_tsv("ch18/read_stats.tsv", col_types = "cicidd",
   +                   na = c("", "NA", "NaN"))
   > back <- readRDS("ch18/read_stats.rds")
   > # identical(): TRUE only if every value and type is exactly equal
   > identical(as.data.frame(reads), as.data.frame(back))
   [1] TRUE
   ```

   ## Python

   ```{.python .transcript filename="Python (laptop): ch18/explore.py"}
   >>> import pandas as pd
   >>> # The same read as the shell line, then the saved copy
   >>> reads = pd.read_csv("ch18/read_stats.tsv", sep="\t",
   ...                     dtype={"mate": "int32", "length": "int32"})
   >>> back = pd.read_pickle("ch18/read_stats.pkl")
   >>> # .equals(): True if the values and types match exactly
   >>> reads.equals(back)
   True
   ```
   :::

   (*checked* 2026-12-14. `identical()` on the tibbles themselves is
   `FALSE` because readr attaches its read settings (`spec`,
   `problems`) to the table it read and not to the copy (*checked*);
   `as.data.frame()` drops those, and every column is identical. The
   text says this in one sentence. `all.equal()` is not used: it
   checks *near* equality, with a tolerance for decimals.) Then the
   shell's view, everyone:

   ```{.bash .transcript filename="Terminal (laptop)"}
   $ file ch18/read_stats.rds ch18/read_stats.pkl
   ch18/read_stats.rds: gzip compressed data, from Unix, original size modulo 2^32 6877733
   ch18/read_stats.pkl: XENIX 8086 relocatable or 80286 small model
   ```

   (*checked* with file 5.41; `file` 5.39 on Nova says the same, and
   5.46 on Ubuntu 26.04 writes "or i286 small model". The `.rds` size
   is 6877733 wherever the terminal uses UTF-8.) An `.rds` is
   R's serialized object, gzipped (`gzip -dc ch18/read_stats.rds | head -c
   2` gives `X` and a newline, R's "XDR" marker, *checked*); the
   pickle's first two bytes are `80 05` (pickle protocol 5), which
   `file` misreads. *Then name it:* **serialization** writes an object
   from memory to bytes exactly, any object, not only tables: a fitted
   model, a DESeq2 dataset, a list of results. That is what they are
   for: a cache between two steps of **your own** analysis in **one**
   language. Their limits, in `tbl-native-formats`: one language (R
   cannot read a pickle without Python; Python reads `.rds` only with
   extra packages); tied to package versions (a pickled pandas object
   may not load in another pandas; an `.rds` of an object holds its
   class, and needs the package that defines it); **a pickle can run
   code when it is loaded**: the Python documentation's own words,
   quoted and linked, are "Only unpickle data you trust", and the
   pitfall callout and §4's self-check use that wording, nothing
   stronger or looser. (`DataFrame.to_pickle()` saves a DataFrame;
   Python's `pickle` module saves most Python objects; the text keeps
   the two apart.) `save()` and
   `.RData` hold several objects under their names and restore them
   silently: Chapter 12 already said not to save the workspace.
   `qs2` (R) and `joblib` (Python) named as faster alternatives, one
   line, not installed. Misconception `native-format-for-sharing`.
   [`tbl-native-formats`; pitfall (pickle runs code); self-check]

5. **Parquet: a table stored by column.** *Start hands-on, shell,
   everyone* (*Decisions* 5): one line per language writes §4's typed
   table as Parquet, so each reader has both languages' files:

   ```{.bash filename="Terminal (laptop)"}
   # write_parquet() (arrow): R's typed table from §4 to Parquet
   pixi run Rscript -e '
     reads <- readRDS("ch18/read_stats.rds")
     arrow::write_parquet(reads, "ch18/read_stats_r.parquet")'
   # to_parquet(): the same from Python; pandas uses pyarrow for it
   pixi run python -c '
   import pandas as pd
   reads = pd.read_pickle("ch18/read_stats.pkl")
   reads.to_parquet("ch18/read_stats.parquet")'
   ```

   (*checked* 2026-12-14: both silent; `read_stats_r.parquet` 1,202,691
   bytes, `read_stats.parquet` 1,202,216; sizes re-captured at drafting.
   Written over several lines inside the quotes, as §4, so no line is
   wider than ~70 characters.) *Then read the other language's file*
   (R | Python tabset; the tabs read, they do not write): each tab
   prints **the schema of the file the other language wrote**, the
   types stored in that file:

   ::: {.panel-tabset group="language"}
   ## R

   ```{.r .transcript filename="R console (laptop): ch18/explore.R"}
   > library(arrow)
   > # read_parquet() (arrow); as_data_frame = FALSE keeps it as an
   > # Arrow table, whose $schema is the types stored in the file
   > read_parquet("ch18/read_stats.parquet", as_data_frame = FALSE)$schema
   Schema
   run: large_string
   mate: int32
   read_id: large_string
   length: int32
   gc: double
   avg_qual: double

   See $metadata for additional Schema metadata
   ```

   ## Python

   ```{.python .transcript filename="Python (laptop): ch18/explore.py"}
   >>> import pyarrow.parquet as pq
   >>> # read_schema(): the types stored in the file, without the
   >>> # extra notes pandas keeps there (remove_metadata)
   >>> print(pq.read_schema("ch18/read_stats_r.parquet").remove_metadata())
   run: string
   mate: int32
   read_id: string
   length: int32
   gc: double
   avg_qual: double
   ```
   :::

   (Both *checked* 2026-12-14. Each tab shows only the other
   language's file; the text gives the reader's own file's types in
   one sentence, since they are the same.) The two schemas agree:
   `int32` for `mate` and `length`, `double` for the decimals, and 87
   missing values in `gc` in both files (*checked*). The one
   difference, `string` vs `large_string`, is two names for Arrow text
   (`large_` allows more than 2 GB of text in one Arrow array in
   memory); both come back as text. **The types travel with the file**, and because
   §4 set them the same way in both languages, the files match. Then
   the same per-mate summary from each file (below), which is the
   chapter's check.

   *Then the trap, its own file* (shell lines for everyone, then one
   box per tab): written from a table read **without** column types,
   R's file says `mate` and `length` are doubles, and pandas reads
   `1.0` (*checked* 2026-12-14):

   ```{.bash filename="Terminal (laptop)"}
   # The same table read with readr's guesses, written to its own file
   pixi run Rscript -e '
     guessed <- readr::read_tsv("ch18/read_stats.tsv", show_col_types = FALSE)
     arrow::write_parquet(guessed, "ch18/read_stats_guess.parquet")'
   # read_schema() (pyarrow): the types stored in the file
   pixi run python -c '
   import pyarrow.parquet as pq
   print(pq.read_schema("ch18/read_stats_guess.parquet").remove_metadata())'
   ```

   ```{.console}
   run: string
   mate: double
   read_id: string
   length: double
   gc: double
   avg_qual: double
   ```

   ::: {.panel-tabset group="language"}
   ## R

   ```{.r .transcript filename="R console (laptop): ch18/explore.R"}
   > # The type stored for mate in the file written from guesses
   > guess <- read_parquet("ch18/read_stats_guess.parquet",
   +                       as_data_frame = FALSE)
   > guess$schema$mate
   Field
   mate: double
   ```

   ## Python

   ```{.python .transcript filename="Python (laptop): ch18/explore.py"}
   >>> # What pandas makes of mate from the file written from guesses
   >>> guess = pd.read_parquet("ch18/read_stats_guess.parquet",
   ...                         columns=["mate"])
   >>> guess["mate"].head(3).tolist()
   [1.0, 1.0, 1.0]
   ```
   :::

   (All *checked* 2026-12-14 on the scratch copy. The shell's second
   line is the one way a reader who skips both tabs sees the types.)
   Parquet keeps whatever the writer had, guesses included; so do the
   defaults: without §4's settings, R's integers become `int32` and
   pandas' `int64` (when readr guesses, they are doubles, as here), and
   readr keeps seqkit's `NaN` as the number NaN where pandas writes
   missing (*checked*). R prints `int32` and
   `int64` columns the same way, so only the schema shows the
   difference. Set types (and what counts as missing) when you read the
   text, before you write. *Then read less:*

   ::: {.panel-tabset group="language"}
   ## R

   ```{.r .transcript filename="R console (laptop): ch18/explore.R"}
   > library(arrow)
   > library(dplyr)
   > # col_select: read only these two columns from the file
   > two <- read_parquet("ch18/read_stats.parquet",
   +                     col_select = c(mate, avg_qual))
   > # group_by(), summarize() (dplyr): one row per mate
   > two |>
   +   group_by(mate) |>
   +   summarize(mean_qual = round(mean(avg_qual), 2),
   +             low = sum(avg_qual < 20)) |>
   +   as.data.frame()
     mate mean_qual  low
   1    1     32.05 3049
   2    2     31.94 4252
   ```

   ## Python

   ```{.python .transcript filename="Python (laptop): ch18/explore.py"}
   >>> # columns=: read only these two columns from the file
   >>> two = pd.read_parquet("ch18/read_stats.parquet",
   ...                       columns=["mate", "avg_qual"])
   >>> # Per mate: the mean, and how many reads are below 20
   >>> two.groupby("mate")["avg_qual"].agg(
   ...     mean_qual="mean", low=lambda q: (q < 20).sum()).round(2)
         mean_qual   low
   mate
   1         32.05  3049
   2         31.94  4252
   ```
   :::

   (*checked*, both; a tibble prints `32.0` and `31.9`, so the R tab
   ends with `as.data.frame()`, data-frame print *to check*.) These
   are the chapter's check values, the same as the `awk` line on the
   text file. *Then look inside*: the file's **footer** lists its
   schema, row count, row groups (one here), and, for each column, its
   size and (when the writer stored them) its smallest and largest
   value. The table below is in the main text; the code that reads the
   footer is an **optional** R | Python tabset (overview path, after
   the Codex review):

   ::: {.panel-tabset group="language"}
   ## R

   ```{.r .transcript filename="R console (laptop): ch18/explore.R"}
   > # read_parquet_metadata() (nanoparquet): what the footer holds;
   > # column_chunks: one row per column, with its size in bytes
   > meta <- nanoparquet::read_parquet_metadata("ch18/read_stats.parquet")
   > meta$column_chunks[, c("path_in_schema", "total_compressed_size")]
     path_in_schema total_compressed_size
   1            run                   350
   2           mate                   348
   3        read_id                953759
   4         length                   340
   5             gc                 97115
   6       avg_qual                146543
   ```

   ## Python

   ```{.python .transcript filename="Python (laptop): ch18/explore.py"}
   >>> # read_metadata(): the footer; row_group(0): its one row group
   >>> rg = pq.read_metadata("ch18/read_stats.parquet").row_group(0)
   >>> # Each column's name and its size in bytes in the file
   >>> for i in range(rg.num_columns):
   ...     col = rg.column(i)
   ...     print(col.path_in_schema, col.total_compressed_size)
   ...
   run 350
   mate 348
   read_id 953759
   length 340
   gc 97115
   avg_qual 146543
   ```
   :::

   (Both *checked* 2026-12-14 on the `int32` file, R at
   `options(width = 62)`. nanoparquet's `column` field is the column's
   number, so the box uses `path_in_schema`.)

   | Column | Bytes in the TSV | Bytes in Parquet (snappy) | zstd |
   |:-------|----------------:|-------------------------:|-----:|
   | `run` | 1,100,000 | 350 | 392 |
   | `mate` | 200,000 | 348 | 390 |
   | `read_id` | 1,976,642 | 953,759 | 538,650 |
   | `length` | 400,000 | 340 | 382 |
   | `gc` | 599,820 | 97,115 | 68,094 |
   | `avg_qual` | 599,763 | 146,543 | 123,337 |

   (*checked* 2026-12-14 on the `int32` files; TSV bytes include each
   value's tab or newline.) `run` and `length`,
   one value repeated, cost almost nothing; `read_id`, 50,000
   different values each used twice, is about 80% of the file. *Then
   name it* with `fig-row-vs-column`: a text table (and a data frame
   row by row) stores **rows**; Parquet stores each **column**
   together, in **row groups** (blocks of rows; this file has one), so:
   a reader reads only the columns it needs (**projection**, what
   `col_select` and `columns=` did); a column of one type compresses
   well, with **dictionary encoding** (within each column chunk, each
   distinct value stored once, then small codes for the repeats) and
   **run-length encoding** (a value and how many times it repeats in a
   row). One sentence forward: with many row groups, a reader can also
   skip groups whose stored minimum and maximum rule out a filter, if
   the writer stored those statistics and the reader uses them
   (@sec-databases). **Honest sizes** (`tbl-ch18-sizes`, in bytes; sizes
   *checked* 2026-12-14 on the final `int32` files written by §3–§6's
   shell lines; times from 2026-12-13, re-measured at drafting):

   | File | Bytes | Read in R | Read in Python | Keeps types | Read by |
   |:-----|------:|----------:|---------------:|:-----------:|:--------|
   | `read_stats.tsv` | 4,876,261 | 118 ms | 40 ms | no | everything |
   | `read_stats.tsv.gz` | 888,567 | — | 58 ms | no | everything, via gzip |
   | `read_stats.rds` | 811,589 | 163 ms | — | yes | R |
   | `read_stats.pkl` | 6,878,059 | — | 3 ms | yes | Python (same pandas) |
   | `read_stats.parquet` (snappy, the default) | 1,202,216 | 23 ms | 8 ms | yes | R, Python, DuckDB, Spark, … |
   | `read_stats_zstd.parquet` | 735,003 | *to check* | 9 ms | yes | same |
   | `read_stats.feather` (Arrow IPC file, lz4, the default) | 2,263,698 | *to check* | 5 ms | yes | R, Python (arrow) |

   Times: mean of 5 reads after a first warm-up read, Intel Mac,
   2026-12-13. The table's note says what each call does: every call
   returns a whole data frame in memory; the text readers parse and
   guess types unless told (the capture script times `read_csv()` and
   `read_tsv()` exactly as §4 calls them, with the types given, and the
   note says so; the 2026-12-13 times did not record this, so they are
   re-measured), the binary readers take the types
   from the file (*Boundaries*, Chapter 35). Then "your times will
   differ, and at 100,000 rows none of them matters; the gaps grow
   with the table." (The 100-million-row sentence is dropped: nothing
   here measures it.) The `read_stats_zstd.parquet` and `read_stats.feather`
   rows come from the capture script; readers make the zstd file in
   exercise 2 and the Feather file in §6. Gzipped text (888,567 bytes,
   0.89 MB) is **smaller** than default Parquet (1.20 MB) here; zstd
   Parquet (0.74 MB) is smallest (`compression="zstd"` /
   `compression = "zstd"`, one line each). Parquet's case is types, columns, speed, and one file
   for every language, not size alone. Misconception
   `parquet-always-smaller`. Background callout: pandas 3 and pyarrow
   (closes Chapter 14's promise: pyarrow is now in the environment, and
   `pd.read_csv(…, dtype_backend="pyarrow")` keeps columns in Arrow's
   layout; one line, *to check*). [`fig-row-vs-column`,
   `tbl-ch18-sizes`; misconception callout; Background callout;
   self-check]

6. **Arrow: one table layout in memory** *(short, mostly reading).*
   *Start from §5's schemas:* `large_string`, `int32`, `double` (*checked*):
   those are **Arrow** types. *Then name it:* Apache Arrow is a layout for
   tables **in memory**, by column, the same in every language; Parquet
   is a layout **on disk**, encoded and compressed. Tools that use
   Arrow (pandas with pyarrow, Polars, R's arrow, DuckDB) can pass
   tables to each other in that layout, and compatible consumers can
   sometimes share the same memory without copying or converting
   (whether a given hand-off copies depends on the types and the
   tools; Arrow's pandas page says when, linked). **Feather** (version
   2, `.feather` or `.arrow`) is the **Arrow IPC file format**: Arrow's
   layout written to disk, by default compressed with lz4 in both
   languages (*checked* on the 2026-12-13 table: pyarrow 2,267,090 bytes with lz4, 7,692,986
   uncompressed; R's `write_feather()` default is lz4 too). Fast to
   read, larger than Parquet (`tbl-ch18-sizes`; magic `ARROW1`,
   *checked*); good for a cache between R and Python, Parquet for
   anything kept. One shell line makes it, for the magic-bytes check
   and the size table:

   ```{.bash filename="Terminal (laptop)"}
   # to_feather(): the same table as a Feather (Arrow IPC) file
   pixi run python -c '
   import pandas as pd
   reads = pd.read_pickle("ch18/read_stats.pkl")
   reads.to_feather("ch18/read_stats.feather")'
   ```

   (*checked* 2026-12-14: 2,263,698 bytes from the `int32` table.)
   *Reference, one optional block per tab:* a **dataset** is a folder of Parquet
   files read as one table (`open_dataset()` in R's arrow,
   `pyarrow.dataset` / `pd.read_parquet(folder)` in Python), often
   split into folders by a column (`run=SRR6357070/`), so a query on one
   run opens one folder; dplyr verbs on an `open_dataset()` run inside
   Arrow and only `collect()` brings rows into R (*to check*: a
   two-folder example by mate, values as §5). This is how tables larger
   than memory are handled; SQL over the same files is
   @sec-databases. Named in one line each, not installed: Polars,
   `data.table::fread()` (Chapter 14's promise). [`tbl-ch18-formats`
   rows; no figure beyond `fig-row-vs-column`]

7. **HDF5 and `.h5ad`: a matrix with its tables, in one file.** *Start
   hands-on:* a supplied script puts Chapter 12's count matrix and its
   sample table into one `.h5ad` file. Readers save it from the
   chapter (embedded, `filename="ch18/make_h5ad.py"`) and run it; no
   Python knowledge needed:

   ```{.python filename="ch18/make_h5ad.py"}
   # Put Chapter 12's counts and sample table into one .h5ad file.
   # Run from the project folder: pixi run python ch18/make_h5ad.py
   import anndata as ad
   import pandas as pd

   # Genes in rows, samples in columns, as in Chapter 12
   counts = pd.read_csv("data/counts/gene_counts.tsv", sep="\t", index_col="gene_id")
   samples = pd.read_csv("data/meta/count_samples.tsv", sep="\t", index_col="sample")

   # AnnData wants samples (observations) in rows, so .T turns the
   # matrix round; obs: one row per sample; var: one row per gene
   adata = ad.AnnData(
       X=counts.T.to_numpy(),
       obs=samples.loc[counts.columns],
       var=pd.DataFrame(index=counts.index),
   )
   adata.write_h5ad("ch18/counts.h5ad")
   print(adata)
   ```

   ```{.bash filename="Terminal (laptop)"}
   pixi run python ch18/make_h5ad.py
   ```

   ```{.console}
   AnnData object with n_obs × n_vars = 5 × 124
       obs: 'runs', 'geo_samples', 'layout', 'source'
       layers: None (.X)
   ```

   (*checked* 2026-12-14 with anndata 0.13.5; re-captured with the
   tagged environment. The text says in one clause that `layers: None
   (.X)` means the matrix has no extra layers.) *Then look inside,
   shell, everyone:*

   ```{.bash filename="Terminal (laptop)"}
   # h5ls (from HDF5): list what is inside; -r: everything, nested
   pixi run h5ls -r ch18/counts.h5ad
   ```

   Output: 28 lines (*checked*), `/X  Dataset {5, 124}`, groups
   `/obs`, `/var`, `/layers`, `/obsm`, `/uns`, …, and inside `/obs`
   the sample table one column at a time (`/obs/layout/categories`,
   `/obs/layout/codes`). Shown in full (under ~30 lines) or cut with
   `| head -n 12` (*to decide at drafting*; no `| head` in a capture
   under `pipefail`, as Chapter 15). *Then read it in R and Python*
   (R | Python tabset):

   ::: {.panel-tabset group="language"}
   ## R

   ```{.r .transcript filename="R console (laptop): ch18/explore.R"}
   > library(rhdf5)
   > # h5ls() (rhdf5): the top level of the file; dim is rhdf5's view
   > h5ls("ch18/counts.h5ad", recursive = FALSE)
     group   name       otype  dclass     dim
   0     /      X H5I_DATASET INTEGER 124 x 5
   1     / layers   H5I_GROUP                
   2     /    obs   H5I_GROUP                
   3     /   obsm   H5I_GROUP                
   4     /   obsp   H5I_GROUP                
   5     /    uns   H5I_GROUP                
   6     /    var   H5I_GROUP                
   7     /   varm   H5I_GROUP                
   8     /   varp   H5I_GROUP                
   > # h5read(): read one dataset; then name its rows and columns
   > x <- h5read("ch18/counts.h5ad", "/X")
   > rownames(x) <- h5read("ch18/counts.h5ad", "/var/gene_id/values")
   > colnames(x) <- h5read("ch18/counts.h5ad", "/obs/sample/values")
   > x["YAL068C", ]
               WT_REP1             WT_REP2   RAP1_IAA_30M_REP1 
                     4                   4                   3 
   RAP1_UNINDUCED_REP1 RAP1_UNINDUCED_REP2 
                     4                  20 
   > # native = TRUE: the order the file stores, samples in rows
   > dim(h5read("ch18/counts.h5ad", "/X", native = TRUE))
   [1]   5 124
   ```

   ## Python

   ```{.python .transcript filename="Python (laptop): ch18/explore.py"}
   >>> import anndata as ad
   >>> # read_h5ad(): the whole file as one AnnData object
   >>> adata = ad.read_h5ad("ch18/counts.h5ad")
   >>> adata.shape
   (5, 124)
   >>> adata.obs_names[:2].tolist()
   ['WT_REP1', 'WT_REP2']
   >>> adata.var_names[:3].tolist()
   ['YAL069W', 'YAL068W-A', 'YAL068C']
   >>> # One gene's column; .ravel(): its five counts in one row
   >>> adata[:, "YAL068C"].X.ravel().tolist()
   [4, 4, 3, 4, 20]
   ```
   :::

   (Both *checked* 2026-12-14 on the scratch copy, R at
   `options(width = 62)`; the counts match `YAL068C`'s row in
   `gene_counts.tsv`. `.tolist()` because `.X.ravel()` alone prints
   anndata's `ArrayView(…)`. Whether the R box is split after `h5ls()`
   is a drafting choice.) The `/values` paths are how **this** file
   stores its text columns (anndata 0.13.5 wrote them as nullable
   strings, a `values` and a `mask` array, *checked* in `h5ls`);
   another anndata version or setting can store them differently, and
   the text says so beside the box.

   *Then name it* with `fig-hdf5-tree`: **HDF5** is a file system
   inside one file: **groups** (folders) holding **datasets** (typed
   arrays, any number of dimensions) with **attributes** (small labels;
   the root says `encoding-type: anndata`, *checked*). A dataset can be
   chunked and compressed, so a tool reads one block of a huge matrix
   without the rest; this file's `X` is small, dense, contiguous, and
   uncompressed (anndata's default here), so it shows the layout, not
   those features. **`.h5ad`** is AnnData's layout inside HDF5: `X`
   the matrix (dense here; often sparse in single-cell data, stored as
   a group of three arrays), `obs` a table about the rows, `var` a
   table about the columns, plus `layers`, `obsm`, `uns` for more.
   *The 5 × 124 vs 124 × 5*, taught as AnnData's rule first, then the
   R view: AnnData (Python, Scanpy) puts **observations** (samples,
   cells) in rows and **variables** (genes) in columns, so
   `make_h5ad.py` turned Chapter 12's genes × samples table round with
   `.T`; Bioconductor (SummarizedExperiment, DESeq2) puts genes in
   rows. Separately, HDF5 stores a matrix row by row while R fills
   matrices column by column, so rhdf5's default view shows the
   transpose (`native = TRUE` keeps the stored order). Same bytes, two
   views: check the dimension names, never assume. *Size:* the `.h5ad`
   is 39,632 bytes and holds both input tables, which together are
   3,240 bytes (2,834 + 406, *checked*): HDF5's structure costs more
   than this tiny matrix; it pays off at single-cell scale (tens of
   thousands of genes × cells, stored sparse, mostly zeros).
   *Where you will meet it:* `tbl-ch18-single-cell`, names only, links
   to the Transcriptomics book: `.h5ad` (Scanpy), 10x Genomics'
   `filtered_feature_bc_matrix.h5`, loom, Seurat's `.rds`,
   SingleCellExperiment with HDF5Array, **Zarr** (the same idea as
   files in a folder, for cloud storage; anndata writes it too). R's
   proper reader for `.h5ad` (anndataR, zellkonverter) named, not
   installed (*to check* which Bioconductor release and R version
   anndataR needs). **No cluster pitfall callout:**
   `make_h5ad.py`, `h5ls`, and rhdf5 work in project storage, home, and
   scratch on Nova, Ceres, and Atlas, login and compute nodes, with
   nothing set (*checked* 2026-12-14, `chapter_18_checks.md`). One
   sentence in the text instead, true on any computer: HDF5 locks a
   file while a program has it open, so "unable to lock file" (or, from
   `h5ls`, "unable to open file") usually means another program, often
   your own R or Python session, still has it open; close it there.
   `HDF5_USE_FILE_LOCKING` is not taught.
   Misconception `matrix-orientation-is-fixed`.
   [`fig-hdf5-tree`, `tbl-ch18-single-cell`; misconception callout;
   self-check]

8. **Choosing a format.** *Start with a question:* for each of five
   jobs, which format? (Readers answer before the table.) A table for a
   collaborator who uses Excel; a 50-million-row per-read table you
   query from R and Python; a fitted DESeq2 object you will reload
   tomorrow; a count matrix with sample and gene tables for a
   single-cell tool; files deposited with a paper. *Then
   `tbl-format-choice`:* who reads it next, how big, how long it must
   last → TSV (`.gz`) for small tables, people, and tools that expect
   text; Parquet for large tables, several languages, typed columns;
   `.rds`/pickle for one-language caches of objects; HDF5/`.h5ad` for
   matrices with their tables; the field's own format where one exists
   (FASTQ, BAM/CRAM, VCF/BCF: Chapters 15–17), read with its tools;
   a database (Chapter 19) when many queries join many tables. **For
   archives:** start from a concrete rule: the formats the receiving
   repository or journal accepts (its own list, e.g. GEO's for
   sequencing submissions, linked); among those, an open, documented
   format with readers in several languages (TSV, Parquet, HDF5),
   never only a pickle or `.rds`. The README records the format and
   package versions, each column's **units**, and the **missing-value
   convention** (`NA`, empty, `NaN`: §4 showed two readers disagreeing
   about `NaN`) (provenance, Chapter 3). **One closing quick
   reference**, `tbl-ch18-formats` (format · text or binary · magic
   bytes · read in the shell / R / Python · good for), folding in the
   former command table, reusing the magic bytes from §1–§7 (`PAR1`,
   `\211HDF\r\n\032\n`, `ARROW1`, `80 05`, gzip `1f 8b`, BAM `BAM\1`
   inside BGZF, *checked*). [`tbl-format-choice`, `tbl-ch18-formats`;
   key idea repeated; self-check]

## Visuals and teaching aids

### Figures (SVG, §7)

Color roles (STYLE-GUIDE §2): `given` for file content (bytes, values);
the accent for the part being named (a column, a magic number, a
group); `good` only for "comes back exact"; `warn` only for what is
lost (a dropped zero, a rounded digit); everything else neutral.
Outcomes labeled in text, never color alone.

| Label | Section | Kind | What it shows |
|:------|:-------:|:-----|:--------------|
| `fig-text-vs-binary` | 2 | static | `230218` as seven byte cells (`2` `3` `0` `2` `1` `8` `\n`) vs four (`4a 83 03 00`); below, `0.30000000000000004` through two writers: base R's `0.3` (`warn`, "15 digits") and readr's full digits (`good`), and `007` → `7`. |
| `fig-row-vs-column` | 5 | stepped (4 steps) | The first rows of `read_stats.tsv`: (1) as stored in text, row after row; (2) the same values regrouped by column; (3) `run` dictionary- and run-length-encoded to one value × 100,000 within its column chunk, `length` likewise; (4) a read of two columns lights up only `mate` and `avg_qual` (projection), and the footer holding the schema and each column's size. No row-group skipping (one row group; Chapter 19). One sentence per step. |
| `fig-hdf5-tree` | 7 | static | `counts.h5ad` as a folder tree (`/`, `X`, `obs`, `var`, …) beside the matrix drawn twice, axes named: 5 × 124 "anndata (stored order): obs = samples × var = genes" and 124 × 5 "rhdf5's default view: genes × samples", arrows to the same stored block. |

### Interactive figure (Observable JS, optional)

- None. (Considered: a "bytes of a number" toggle between text and
  binary; the `printf`/`od` box teaches it better and is real.)

### Tables (§5)

| Label | Section | Columns |
|:------|:-------:|:--------|
| `tbl-ch18-magic` | 1 (built through the chapter) | Format · first bytes (as `od` shows them) · what `file` says |
| `tbl-text-binary` | 2 | Property · text · binary — readable, tools, types, digits, size, speed, random access, lifetime |
| `tbl-native-formats` | 4 | Property · `.rds` · `.RData` · pickle — holds, read by, compressed, version-bound, safe to load from others, use for |
| `tbl-ch18-sizes` | 5 | File · bytes · read in R · read in Python · keeps types · read by (above) |
| `tbl-ch18-single-cell` | 7 | Format · from · layout · read in Python · read in R (names and links only) |
| `tbl-format-choice` | 8 | Job · format · why |
| `tbl-ch18-formats` | 8 | The one quick reference (the former `tbl-ch18-commands` folded in after the Codex review): format · text/binary · magic bytes · read in the shell · R · Python · good for |

### Code (§6)

- **Where commands run:** laptop throughout, `filename="Terminal
  (laptop)"`; R and Python as Chapter 14's draft labels them:
  `filename="R console (laptop): ch18/explore.R"` and
  `filename="Python (laptop): ch18/explore.py"` (exact Python label
  *to check* against Chapter 15's final form), and
  `filename="ch18/make_h5ad.py"` for the supplied script.
- **Output layout** (STYLE-GUIDE *Commands and their output*):
  - transcripts for short commands that print and belong together
    (§1 bytes, §2 number, §3 table, §4 `file`, every tabset box above);
  - split boxes where the text asks a question between commands (§2's
    round trip splits before the `==` lines, "predict first") or
    output is long (§7's `h5ls -r`, 28 lines: its own `.console` box);
  - plain box + one `.console` when only the last command prints
    (§1 `file`, §5's trap schema, §7 script run; §3's build and the
    §4–§6 write lines print nothing);
  - a transcript cannot show output whose first line starts `> ` after
    a bash command; no output here does (*checked* by eye: `od`,
    `wc`, `file`, `head` outputs).
- **Comments:** every flag the first time in the chapter (`-c`, `-t
  x1`, `-t d4`, gzip's `-c`, fx2tab's `-n -i -l -g -q`, `-r`), `\x4a` in
  `printf`, `>>`, `col_types` letters, `col_select`, `columns=`;
  everyday commands (`mkdir -p`, `head`, `cat`) uncommented. Under ~70
  characters, ~62 inside tabsets (the tabset comments above were
  written to that width; *to check* in the browser).
- **Packages:** R comments name readr, arrow, dplyr, rhdf5 the first
  time; `library()` in each section's first R box; `::` only for
  `nanoparquet::read_parquet_metadata()` (one call to a package the
  chapter does not load) and inside the `pixi run Rscript -e` shell
  lines of §4–§5 (`readr::`, `arrow::`: one-off calls, and no
  `library()` start-up messages in a silent line). Python: `import pandas as pd`, `import
  pyarrow.parquet as pq`, `import anndata as ad`, `import numpy as
  np`; a box that continues `explore.py` imports only what is new.
- **No annotations.**
- **Tier:** captured, as Chapters 14–16. `scripts/ch18_values.sh`
  builds a scratch project from the pinned files and prints every
  shell value (`file`, `od`, sizes, MD5, `h5ls`); `scripts/ch18_values.R`
  and `scripts/ch18_values.py` print every tabset value and the
  `tbl-ch18-sizes` times (5 reads after one warm-up, as above). Under
  `set -euo pipefail`: no `… | head` previews (status 141), as Chapter
  15's capture script.
- **Supplied files:** `ch18/make_h5ad.py` embedded in the chapter; no
  download.

### Plots

- None. Sizes and times are a table (seven rows read better than a
  bar chart, and times are one machine's).

### Animation (manim)

- None. Row vs column storage is a stepped SVG.

### Callouts (§3, at most ~3 per screen)

| Section | Type | Content |
|:-------:|:-----|:--------|
| 1 | Learning goals | the five goals above |
| 1 | Before you start | Know / Have, ending with the catch-up line |
| 1 | Key idea | Every file is bytes; choose a format by who reads it next, how big it is, and how long it must last. |
| 2 | Misconception | `text-keeps-numbers-exact` |
| 2 | Misconception | `binary-means-compressed` (or as a self-check, if §2 has too many callouts) |
| 4 | Pitfall | A pickle can run code when it is loaded; Python's documentation: "Only unpickle data you trust" (quoted and linked, nothing stronger or looser). |
| 4 | Misconception | `native-format-for-sharing` |
| 5 | Misconception | `parquet-always-smaller` |
| 5 | Background | pandas 3 and pyarrow (Chapter 14's promise) |
| 7 | Misconception | `matrix-orientation-is-fixed` |

### Self-checks and exercises (§4)

- **Self-checks** (one per concept section, answer folded):
  - §1: A file is called `results.txt`. `file` says `gzip compressed
    data`. What do you know, and what do you not know yet? How would
    you look at what is inside? (It is gzip-compressed, whatever its
    name; `file` has named only the wrapper. Look inside with `gzip
    -dc results.txt | head -c 16 | od -c`, or `file -z`, then use the
    tool for what you find.)
  - §2: You compute `p <- 1 / 3` in R and save it with base R's
    `write.table()`; the file says `0.333333333333333`. Read back, is
    it equal to `1 / 3`? And if you had used readr's `write_tsv()`?
    (No: `write.table()` writes 15 significant digits and the double
    needs 16–17; with `write_tsv()` the file says `0.3333333333333333`
    and it is equal. The writer and its settings decide, not the
    number.)
  - §2: Is every binary file compressed? (No: an uncompressed Parquet
    or the 4-byte `n.bin` is binary and not compressed.)
  - §3: Which column of `read_stats.tsv` takes the most bytes, and why?
    (`read_id`: long, and 50,000 different values, each twice.)
  - §4: A file `results.pkl` arrives by email from an address you do
    not know. Open it with `pd.read_pickle()`? (No: loading a pickle
    can run code, and Python's documentation says "Only unpickle data
    you trust". Ask for TSV or Parquet.)
  - §5: R wrote a Parquet file; pandas reads `mate` as `1.0`, `2.0`.
    Whose fault? (The R table had `mate` as double, from readr's
    guess; the file kept it, as `read_stats_guess.parquet` showed. Set
    `col_types` before writing.)
  - §5: Parquet came out bigger than the gzipped TSV. Did something go
    wrong? (No: default snappy favors speed; zstd is smaller; types and
    column reads are the point.)
  - §7: An `.h5ad` read in R has genes in columns. Is it broken? (No:
    AnnData stores samples or cells in rows, and the R reader may
    show the transpose; check dimension names.)
  - §8: Which format for files deposited with a paper? (An open format
    with readers in several languages, TSV or Parquet or HDF5, with the
    format and versions in the README; not a pickle.)
- **Exercises** (overview: all optional; run, inspect, adapt):
  1. **Same answer three ways.** The chapter's check: the per-mate
     mean quality and low-quality count from `read_stats.tsv` with `awk`,
     and from `read_stats.parquet` in R and in Python (32.05 / 3,049; 31.94
     / 4,252; *checked* in R and Python).
  2. **Which column costs most?** Write the table again with zstd to
     its own file, `ch18/read_stats_zstd.parquet` (so `read_stats.parquet` stays
     the snappy file to compare with), compare the per-column sizes
     with §5's table, and say which columns zstd helps most.
     (*checked* 2026-12-14 on the `int32` files: `read_id` 953,759 →
     538,650; `run` gets slightly bigger, 350 → 392.)
  3. **Do the zeros survive?** Write a three-row table with IDs `007`,
     `010`, `100` to TSV and to Parquet, and read both back in your
     language with its defaults. (TSV: pandas and `read.delim()` give
     7, 10, 100, readr keeps text; Parquet: text in both, *checked* for
     two rows.)
  4. **Four runs** (four-run state): extend §3's loop to every run in
     `data/meta/reads.tsv` (eight files, 400,000 rows); compare the
     TSV, gzip, and Parquet sizes with one run. (*to check*: values.)
  5. **Same counts, two orientations.** Read `ch18/counts.h5ad` in your
     language and show that `YAL068C`'s five counts equal its row in
     `data/counts/gene_counts.tsv` (4, 4, 3, 4, 20; *checked* in R).

## Examples and data

- **Toy examples** (in `ch18/`): `n.txt` (7 bytes) and `n.bin` (4
  bytes, `4a 83 03 00`), §2; `digits_base.tsv`, `digits_readr.tsv`,
  `digits_pd.tsv` (two rows, `007`/`010`, `0.1 + 0.2`, `1/3`), §2. All
  *checked*.
- **Derived from the running dataset:** `ch18/read_stats.tsv` from
  `data/raw/SRR6357070_1/_2.fastq.gz` with seqkit 2.14.0: 100,001
  lines, 4,876,261 bytes, MD5 `1e032539741a28ae8315f14aca7694e6`
  (*checked*; the MD5 depends on seqkit's number formatting, so it is
  re-checked whenever seqkit's version changes); its copies `.tsv.gz`,
  `.rds`, `.pkl`, `.parquet`, `_r.parquet`, `_guess.parquet`,
  `_zstd.parquet`, `.feather` (sizes in `tbl-ch18-sizes`).
  87 rows have `NaN` in `gc` (all-`N` reads); §4 reads them as
  missing in both languages, so both Parquet files hold 87 nulls
  (*checked*).
  `ch18/counts.h5ad` from Chapter 12's `gene_counts.tsv` (124 genes ×
  5 samples, 156 of 620 values zero, *checked*) and `count_samples.tsv`
  (39,632 bytes, *checked*; HDF5 files are not byte-for-byte
  reproducible, so no MD5 is printed).
- **No new download**, so no `data/README.md` row and no manifest row.
- **Where commands run:** laptop; same on a login node (small files).

## Misconceptions

New entries for `misconceptions.yml` (added when the plan is agreed):

- `text-keeps-numbers-exact`: "Saving a table as CSV or TSV keeps my
  numbers exactly as they were." Reality: the writer decides how many
  digits to write (base R's `write.table()` writes 15 significant
  digits, so `0.1 + 0.2` does not come back equal), and every reader
  re-guesses types, dropping leading zeros. Binary formats such as
  Parquet store the typed values. Probe: you write `p = 0.1 + 0.2` with
  `write.table()` and read it back; does `p == 0.1 + 0.2`? (No: the
  file holds `0.3`.) [§2 callout; self-check]
- `binary-means-compressed`: "A binary file is just a compressed text
  file." Reality: binary means values stored in a layout only its tools
  read; compression is separate. A gzipped TSV is compressed text, an
  uncompressed Parquet file is binary, a BAM is both. Probe: is a
  Parquet file written with `compression=None` binary? (Yes.) [§2,
  callout or self-check]
- `native-format-for-sharing`: "An `.rds` or a pickle is a good way to
  send or archive results." Reality: only one language reads it, it
  can depend on package versions, and loading a pickle can run code.
  Use them as your own caches; share and archive TSV, Parquet, or HDF5.
  Probe: a reviewer asks for your results table; you have
  `results.pkl`. What do you send? (A TSV or Parquet file, with the
  versions in the README.) [§4 callout]
- `parquet-always-smaller`: "Parquet is always smaller than a gzipped
  text file." Reality: with its default compression (snappy, chosen
  for speed) it can be larger: 1.20 MB vs 0.89 MB for this chapter's
  table (1,202,216 vs 888,567 bytes); zstd gives 0.74 MB. Its advantages are types, reading only
  some columns, speed, and one file for every language. Probe: your
  Parquet file is bigger than the `.tsv.gz`. Switch back to text? (Not
  for that reason; try zstd, and weigh types and speed.) [§5 callout]
- `matrix-orientation-is-fixed`: "A count matrix always has genes in
  rows and samples in columns." Reality: Bioconductor and DESeq2 put
  genes in rows; AnnData and Scanpy put samples or cells in rows; and an
  HDF5 matrix read with rhdf5's defaults shows the transpose of what
  Python shows. Check the dimension names. Probe: the same `.h5ad` is
  5 × 124 in Python and 124 × 5 with rhdf5's default `h5read()`. Which
  is right? (Both hold the same numbers; the names say which axis is
  genes, and `native = TRUE` gives the stored order.) [§7 callout]

Revisited (`chapters:` gains `18-efficient-formats`):
`reader-keeps-text` (§2: the writing side), `open-to-look` (§1: a
binary file in an editor), `cram-is-just-smaller-bam` (§8: a format
that is small because the reference is outside it).

## Links to other chapters and books

- **Builds on:** Chapter 5 (`file`, binary noise), 6 (gzip), 12 (R,
  `readRDS()` promise, `.RData`), 13 (pandas, types), 14 (types after
  reading; pandas 3 and pyarrow promise; `fread()`, Polars, Parquet,
  Arrow promise), 15 (seqkit `fx2tab`, `.fai`, `.sra`), 16 (BAM,
  BGZF).
- **Leads to:** Chapter 19 (DuckDB over Parquet; footer statistics),
  20 (archives' file formats), 23 (environments: why the packages
  came with a tagged release), 35 (timing properly), 36 (integers,
  floating point, byte order); Transcriptomics (AnnData,
  SingleCellExperiment, sparse matrices).

## Official links to include

- Apache Parquet: <https://parquet.apache.org/> (file format docs:
  footer, row groups, encodings).
- Apache Arrow: <https://arrow.apache.org/>; R package
  <https://arrow.apache.org/docs/r/>; pyarrow
  <https://arrow.apache.org/docs/python/>.
- nanoparquet: <https://nanoparquet.r-lib.org/> (*to check* URL).
- pandas IO tools (Parquet, pickle):
  <https://pandas.pydata.org/docs/user_guide/io.html>.
- Python `pickle` documentation and its security warning:
  <https://docs.python.org/3/library/pickle.html>.
- R `saveRDS()`/`readRDS()`: R documentation page (`?saveRDS`; link to
  the R manual page on stat.ethz.ch, as Chapter 12 links Startup).
- readr `write_tsv()`: <https://readr.tidyverse.org/>.
- The HDF Group: <https://www.hdfgroup.org/solutions/hdf5/>; `h5ls`
  docs (*to check* URL).
- anndata: <https://anndata.readthedocs.io/>; rhdf5 on Bioconductor:
  <https://bioconductor.org/packages/rhdf5/>.
- h5py: <https://docs.h5py.org/>.
- Zarr: <https://zarr.dev/> (one mention).
- `file` and magic numbers: the `file` man page (`man file`), no
  external link needed.

## Further reading (candidates)

All verified with scite on 2026-12-13 (DOI resolves, no editorial
notices); BibTeX to be fetched from the DOI at drafting (keys follow
the series rule). Two are already in `references.bib`.

- **Virshup et al. 2024**, "anndata: Access and store annotated data
  matrices", *JOSS*, doi:10.21105/joss.04371. Why the `.h5ad` layout
  is what it is; short. New entry.
- **Wolf, Angerer & Theis 2018**, "SCANPY: large-scale single-cell gene
  expression data analysis", *Genome Biology*,
  doi:10.1186/s13059-017-1382-0. Where AnnData came from; the
  samples-in-rows convention. New entry. (Possibly better left to the
  Transcriptomics book; keep only one of these two if the list is
  long.)
- **Wilson et al. 2017**, "Good enough practices in scientific
  computing", *PLoS Comput Biol*, doi:10.1371/journal.pcbi.1005510
  (`wilson2017good`, already in the bib). Its data-management advice:
  keep raw data, save in open formats.
- **Broman & Woo 2018**, "Data organization in spreadsheets", *The
  American Statistician*, doi:10.1080/00031305.2017.1375989
  (`broman2018data`, already in the bib). Plain-text tables as the
  shareable form; pairs with §2 and §8.
- **Melnik et al. 2010**, "Dremel: interactive analysis of web-scale
  datasets", *PVLDB*, doi:10.14778/1920841.1920886. The paper Parquet's
  nested columnar layout comes from; for the curious, optional. New
  entry.
- Non-paper anchor: the Apache Parquet format documentation (official
  link above) as the reference for §5.

## Checks to capture

1. (done 2026-12-14, `chapter_18_checks.md`: `file` 5.39 on Nova and
   5.46 on Ubuntu 26.04. Both call Feather only `data`; 5.46 calls a
   BAM plain gzip and words the pickle line differently.)
2. (done: GNU and uutils `od` print every box as in the plan.)
3. (done: GNU gzip 1.12 and 1.14 give 888,092 bytes, Apple's 888,567.)
4. (done: §3's loop gives MD5 `1e032539…`, *checked*.)
5. **Every size and time re-captured from the final files** (the
   `int32`, NaN-as-missing tables of §4): `tbl-ch18-sizes`, the
   per-column table, exercise 2. Times recorded with what each call
   returns and whether it guesses, is given, or reads its types; zstd
   Parquet and Feather read times in R.
6. Python `ad.read_h5ad()` block output; exact `make_h5ad.py` output
   with anndata 0.13.5 (the `layers:` line).
7. `nanoparquet::read_parquet_metadata()` box output width inside a
   tabset (~62 characters; may need `[, c(…)]` columns).
8. (done 2026-12-14: no HDF5 lock problem on Nova, Ceres, or Atlas;
   §7's pitfall dropped, `chapter_18_checks.md`.)
9. Whether `pd.read_csv(…, dtype_backend="pyarrow")` works as one line
   for Chapter 14's promise, and what `dtypes` shows (*checked* by
   Codex to work; output still to capture).
10. (dropped: the "100 million rows" sentence is gone.)
11. (done: `deseq2_results.tsv` is written by base `write.table()` in
    `scripts/ch12_count_tables.R`, *checked*.)
12. anndataR's Bioconductor release and R version (named in §7).
13. Fresh `pixi install --locked` of the combined pair: done on linux-64
    (Nova, Ceres, Atlas, Ubuntu 26.04 on WSL, 2026-12-14) and osx-64
    (56 s, 2.9 GB, same day); osx-arm64 still to run, and an upgrade from the last published
    pair (*Before you start*, *Environment checks before publishing*).
14. (done on WSL: the pre-flight lines succeed; R's prints arrow's
    attach note. The message when a package is missing is still to
    capture.)
15. The `tests/catchup/ch19.sh` smoke run in a temporary `ch18/`
    (§3–§5 and §7 values), in CI on Linux as well as the Mac.
16. **Earlier chapters' pandas output with pyarrow installed.** With
    pyarrow in the environment, pandas 3 stores text columns through
    pyarrow instead of Python objects. No captured output in Chapters
    13–16 shows the storage directly (*checked* with `grep`
    2026-12-14). **Done 2026-12-14:** their capture scripts print the
    same values with the `2026-12-10-ch16` pair and the combined pair
    (`chapter_18_checks.md`, section 4).

## Drafting tasks (beyond the chapter itself)

1. `setup/pixi.toml`, `pixi.lock`, `env-versions.tsv` (*Environment*):
   in place 2026-12-14, shared with Chapters 17 and 19.
2. Catch-up: `LAST_KNOWN` 19, `tests/catchup/ch19.sh` with the smoke
   run (*Before you start*), CI list, and Chapter 18's first command
   at the end of `tests/catchup/ch18.sh`. `SETUP_URL` and `setup-url`
   pointed at the tag when the pair is published.
3. Chapter 14, Background callout "Text in pandas 3": now says pyarrow
   is "included in the book environment". Done 2026-12-14.
4. Chapter 2's `tbl-setup-by-chapter`: the **19** row (*Before you start*).
5. `misconceptions.yml`: five new entries, three revisits.
6. `index.qmd`: nothing changes (label stays overview).
7. `references.bib`: three new entries from their DOIs.

## Drafted (2026-12-14)

`chapters/18-efficient-formats.qmd` is a first draft. Every value comes
from `scripts/ch18_values.sh` (with its `.R` and `.py`), run on osx-64.
Where the draft differs from the plan above:

- **Gzipped table: 888,092 bytes**, not 888,567. Chapter 1 has Mac
  readers install GNU gzip, so Apple's size is the exception and is
  named in one sentence.
- **Read times re-measured** with the types given and every column
  filled: R 47, 67, 72, 22, 22, 21 ms and Python 29, 41, 3, 7, 6, 4 ms
  in the table's order. `.rds` is slower than text in R, so the text
  claims speed for Parquet and Feather only.
- **The footer box in R** builds a small data frame: once readr or dplyr
  is loaded, the planned line prints `<chr [1]>` instead of the names.
- **Python tabs use `print()`**, so `ch18/explore.py` shows the same
  output run as a script or line by line.
- **The folder of Parquet files** is written by a shell line
  (`ch18/by_mate`), read in the tabs.
- **Signatures are one table in §1** (`tbl-ch18-magic`), not repeated in
  `tbl-ch18-formats`. A new `tbl-ch18-columns` holds the column sizes;
  zstd's are in exercise 1.
- **The check** moved to its own section at the end, so there are four
  exercises, not five.
- **`binary-means-compressed`** is a self-check, not a callout.
- anndataR needs R 4.5 or later (Bioconductor 3.22 on), so it and
  zellkonverter are named, not installed.

Not done: the message shown when a package is missing (check 14), the
osx-arm64 install and the upgrade (check 13).

## Austin's notes

-

## Decisions (Austin, 2026-12-14)

All seven open questions of the 2026-12-13 draft, decided as
recommended (and an eighth after the Codex review); the plan text above already follows them.

1. **Nothing added to the project.** Practice files in `ch18/` and the
   environment only; no snapshot. Chapter 19's plan decides whether it
   needs a Parquet file and builds it itself.
2. **Chapter 17 first, in chapter order.** Chapter 17's `pixi.toml`,
   `LAST_KNOWN`, and `src/` changes go in first; this chapter's packages
   follow, the lock is re-solved once, and `env-versions.tsv` gets one
   row per published pair. **Checked against `plans/chapter_17.md`
   (draft, 2026-12-14):** it adds bedtools, bcftools, rtracklayer,
   VariantAnnotation, and pyranges1, claims `src/09_check_annotation.sh`,
   and raises `LAST_KNOWN` to 18; this chapter claims no `src/` number
   and raises it to 19. Chapter 17 owns `bgzip`, `tabix`, and VCF and
   names BCF in one sentence, saying binary formats are Chapter 18's;
   so BCF gets one row in `tbl-ch18-formats` (binary VCF, read with
   `bcftools view`) and no more. Chapter 18 reads none of Chapter 17's
   output, so the catch-up script need not run
   `src/09_check_annotation.sh` for Chapter 18 (answers Chapter 17's
   question).
3. **Label stays overview.** No required exercises; tabsets optional
   for readers who code in neither language.
4. **nanoparquet kept**, used once as
   `nanoparquet::read_parquet_metadata()` in §5's R tab.
5. **Shell lines first for the cross-read** (§5): before the tabset,
   every reader runs one `pixi run Rscript -e …` and one `pixi run
   python -c …` line that write `ch18/read_stats_r.parquet` and
   `ch18/read_stats.parquet` (both with the types set), so each tab reads
   the other language's file. The tabsets then read and compare, and
   no longer write. *Applied after the Codex review (2026-12-14):* the
   same pattern starts in §4 (two shell lines write `read_stats.rds` and
   `read_stats.pkl` with the types set and `NaN` read as missing), §5's two
   lines write Parquet from those files, and the exact commands are in
   §4 and §5 (*checked*: both Parquet files `int32` for `mate` and
   `length`, 87 nulls in `gc`). The tabsets show each file's schema
   and the per-mate summary.
6. **Read times kept** in `tbl-ch18-sizes` (one machine, after one
   warm-up read, "your times will differ"), from the capture scripts;
   method stays in Chapter 35.
7. **Feather kept**: one row in `tbl-ch18-sizes`, one paragraph in §6.
8. **The chapter's table is `ch18/read_stats.tsv`** (Austin,
   2026-12-14, after the Codex review), not `ch18/reads.tsv`, which
   clashed with Chapter 3's `data/meta/reads.tsv`; its copies follow
   (`read_stats.tsv.gz`, `.rds`, `.pkl`, `.parquet`, `_r.parquet`,
   `_guess.parquet`, `_zstd.parquet`, `.feather`). Sizes and the MD5
   are unchanged. The R and Python object stays `reads`.

## Codex review (2026-12-14)

`chapter_18_codex_review.md`, read point by point; each factual claim
was re-run in the scratch environment before the plan changed.

**Taken (all claims reproduced):**

- §1's transcript: `data/meta/reads.tsv` starts `s a m p`, not
  `r u n \t` (that was this chapter's own table, then also named
  `read_stats.tsv`, a wrong copy; renamed, *Decisions* 8). Fixed; the
  file and the `.bai` are in *Have*; signatures taught as clues at
  known places and `file` as a guess that may name only the wrapper.
- §5's schemas: Python wrote `int64` and nulls, R `int32` and NaN
  (87 all-`N` reads). Both readers now set `int32` and read `NaN` as
  missing; the shell writes both files once; the tabs read and show
  schemas; the type-guess trap has its own `read_stats_guess.parquet`.
- Shell path: every inspected file is made by a shell line (`.rds`,
  `.pkl`, both Parquet files, Feather); `gzip -c … >` replaces
  `gzip -k`; exercise 2 writes its own `read_stats_zstd.parquet`.
- Setup: Chapter 2's entry moves to the 19 row; `ch19.sh` gets a
  smoke run; edited-`pixi.toml` readers get a check line; combined
  lock, upgrade, and tagged URL listed before publishing.
- §2: readr's read back and an explicit string type in each tab; the
  self-check uses a known input and writer; the DESeq2 file's writer
  confirmed (`write.table()`); format claims tied to formats and
  settings.
- §5–§6: sizes in bytes (0.85 MB was MiB beside MB; now 0.89 MB);
  `read_id` has 50,000 values, each twice; projection only, row-group
  skipping to Chapter 19; dictionaries per column chunk; Arrow
  sharing qualified; Feather is the Arrow IPC file and is
  **lz4-compressed by default** (*checked*: 2,267,090 bytes vs
  7,692,986 uncompressed; the plan had called it "memory written as
  it is"); the 100-million-row sentence dropped; timing notes say
  what each call does.
- §7: AnnData's axes taught first; rhdf5's default view labeled, with
  `native = TRUE` (*checked*); `/values` paths marked as this file's
  encoding; dense, uncompressed `X` said; size compared with both
  inputs, 3,240 bytes.
- §4: `identical()` for exact values (on `as.data.frame()`, *checked*
  `TRUE`, simpler for beginners than a per-column `mapply()`);
  `all.equal()` no longer used; `to_pickle()` vs `pickle` wording; the
  `.rds` header's uncompressed size is 6,877,733 for the typed table;
  "Only unpickle data you trust" used throughout.
- Cluster note: local or scratch storage first; any workaround on one
  command, never `export`.
- §8: archive rule starts from the repository's accepted formats;
  README adds units and the missing-value convention;
  `tbl-ch18-commands` folded into `tbl-ch18-formats`; the footer-reading
  code is optional.

**Already resolved before this review was applied:** the Chapter 17
plan's `ch18.sh` no longer checks a generated BED and its Chapter 2
row promises only the script (*checked* in `chapter_17.md`).

**Taken in part, or not taken:**

- *Overview path:* the per-column **size table** stays in the main
  text (it is the evidence for "stored by column"; the review itself
  says keep the size table); only the footer-reading code becomes
  optional.
- *Quick reference:* `tbl-format-choice` (job → format) stays separate
  from the folded `tbl-ch18-formats`: it answers §8's opening question,
  and merging it would make one very wide table.
- *Same schema in both files:* even with matched settings the files
  differ in `string` vs `large_string` (pandas writes `large_string`,
  *checked*). Not forced to match with an explicit schema (that adds
  pyarrow code beginners do not need); the text names the difference
  in one sentence instead.
- *HDF5 user block:* named in one clause, not shown; the chapter's
  files have none.

## Review of the draft (2026-12-15)

Codex's review of the written chapter
(`reviews/chapter_18_codex_review.md`), each claim tested first; values
in `scripts/ch18_values.sh`.

**Taken:** all nine findings in substance, in the chapter's text.
Testing added three things the review did not have:

- readr's *reader* is not exact: 131 of 1,000 random numbers written by
  `write_tsv()` come back off in about the last digit;
  `read.delim()` and pandas are exact.
- `.rds` is not slow because of gzip: uncompressed it is only a little
  faster.
- HDF5 locks: two readers are fine; any writer blocks the rest.

**Not taken:**

- *VariantAnnotation in the BCF row:* `readVcf()` 1.52.0 misreads BCF
  with no error (three records become two rows at position 0). Now a
  pitfall callout instead.
- *Staging and strict mode for the per-read table:* an overview chapter;
  it gets a required row count instead (Chapter 8 teaches the rest).
- *Null-count code in the tabs:* one sentence instead.
- *HDF5 signature at offset 512; broken pipe with `head`:* left out
  (rare; Chapter 8 covers `141`).
- *Chapter 19 forward references:* kept; its plan covers them.

## Open questions

- None open. The cluster and WSL checks are done
  (`chapter_18_checks.md`).
