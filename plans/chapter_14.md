---
title: "Chapter 14 — Tabular data"
subtitle: "Chapter plan · core · draft"
date: 2026-12-09
---

**Part:** IV — Data, formats, and references · **Label:** core ·
**Status:** chapter drafted 2026-12-10 (*Drafting (2026-12-10)* at the end); plan agreed 2026-12-10 (open questions decided). Numbers marked
*checked* were run on the Intel Mac on 2026-12-09 with the repository's
book environment (`setup/pixi.toml`: R 4.4.3, readr 2.2.0, dplyr 1.2.1,
tidyr 1.3.2; Python 3.12.16, pandas 3.1.2), in a scratch project built
from the catch-up snapshots (`ch10` tables, `ch12` count tables) and
the eight FASTQ files of the four-run state (`seqkit stats -T`
rebuilt `results/read_counts.tsv`: 8 rows, every file 50,000 reads).
Anything not checked is marked *to check* and listed under *Checks to
capture*. **Revised 2026-12-09 after the Codex review**
(`chapter_14_codex_review.md`): sections reordered (types and keys
before reshaping), joins split into coverage vs cardinality, the
script given an explicit validation contract, and the mixed-state
recovery fixed; Codex's scratch results (same environment) are marked
*checked (Codex)*, and the claims I re-ran are plain *checked*.

## From `PLAN_CHAPTERS.md`

- CSV vs TSV; why bioinformatics uses tabs
- Tidy data
- Spreadsheet pitfalls (gene names turned into dates)
- Identifiers as text; missing or duplicate sample IDs
- Check column types after reading: IDs read as numbers lose leading
  zeros; one stray text value turns a numeric column into text
- Joining counts to metadata: unmatched rows, row multiplication, order
- Missing value vs zero
- Reading and writing tables in R and Python, including gzipped files

**Proposed additions** (all inside existing topics; each one is a
promise made by a drafted chapter, listed under *What this chapter
builds on*):

- **Quoting, CRLF, and the byte order mark** (§2): what a real CSV
  reader does that `cut -d,` and `while read` cannot (Chapters 6, 7, 8).
- **Readers differ in their defaults** (§4): readr, base R, and pandas
  disagree on leading zeros, surrounding spaces, `NA` strings, and
  column names. One comparison table, every row *checked*.
- **Exact duplicates vs conflicting rows; the table vs the files on
  disk** (§4): Chapter 6's practice sample table, now in R and Python.
- **Lining tables up by key** (§6e): Chapter 12's shuffled
  `count_samples` table, put in the count matrix's order and checked.
- **Writing missing values** (§7): readr writes `NA`, pandas writes an
  empty field (*checked*). The script's TSV rules (§8): a reserved
  missing marker, no tabs or line breaks inside values.
- **A supplied script in both languages** (§9): `src/06_run_table.R`
  and `src/06_run_table.py` write the same `results/run_table.tsv`
  (*Open questions* 1).

`PLAN_CHAPTERS.md` and `misconceptions.yml` to be updated now that the
plan is agreed (next step).

## What this chapter builds on

Promises made by drafted chapters (each becomes a forward link kept
here; all are `@sec-tabular-data` links in the chapter text):

- **Chapter 3** (`03-organizing-projects.qmd`): `reads.tsv` and
  `samples.tsv` are one row per run, and "`run` never does [repeat],
  and it is the column that joins the two tables"; "spreadsheets with
  merged cells, color coding, or notes in the margins (spreadsheet
  pitfalls)"; self-check answer "a trailing space makes a different
  ID … the two tables fail to match when joined; @sec-tabular-data
  shows how to detect it". Broman & Woo 2018 was **moved here** from
  Chapter 3's reading list. Kept in §3, §4, §6b.
- **Chapter 6** (`06-text-tools.qmd`): "Two rows with the same sample
  name and **different** values are a conflict to resolve, not a
  duplicate to drop"; "`sample_D` and `sample_E` have no read files …
  a sample table and the files on disk can disagree, which
  @sec-tabular-data checks properly"; "A comma-separated file with
  commas **inside** quoted fields defeats `cut -d,`; that needs a real
  table reader". Kept in §2 and §4 (Chapter 5's practice files in
  `practice/share/`).
- **Chapter 7** (`07-linux-system.qmd`, line endings): "CRLF is normal
  in CSV files, and proper CSV readers in R and Python handle it";
  Excel's CSV UTF-8 byte order mark; misconception `csv-is-csv`
  (already lists `14-tabular-data`). Kept in §2.
- **Chapter 8** (`08-shell-scripts.qmd`): limits of `while read`
  (empty fields shift silently; last line without newline) "Real
  sample sheets are read with R or Python"; `IFS=,` "works for this
  simple file only; a real CSV reader handles quoted commas"; outputs
  written through a `.tmp` name; the git routine. Kept in §2 and §9.
- **Chapter 12** (`12-r-essentials.qmd`): "Missing is not zero:
  @sec-tabular-data returns to this"; "Checking the order
  (`identical()`) is not the same as putting the rows in order;
  @sec-tabular-data owns lining tables up"; `pivot_longer()` shown
  once, "tidy data in depth is @sec-tabular-data"; `tbl-read-functions`
  (readers and writers, reference); misconception
  `membership-means-matched` (already lists `14-tabular-data`). Kept
  in §5, §6e, §7, §8. Data: `data/counts/gene_counts.tsv` (124 genes ×
  5 labels), `deseq2_results.tsv` (18 `padj` `NA`),
  `data/meta/count_samples.tsv` (one row per count column; `runs` and
  `geo_samples` hold **comma-separated** lists, *checked*).
- **Chapter 13** (`13-python-essentials.qmd`): `toy_counts.csv`'s two
  surprises (`float64` from one blank; `00123` read as 123) and
  "`Int64` … @sec-tabular-data goes further with both surprises";
  "Joining tables is @sec-tabular-data"; "Part IV starts with
  @sec-tabular-data, which goes deeper into tables in both languages";
  its review's "leave backend/type-policy depth to Chapter 14". Kept in
  §4 and §6. `.shape`, `.dtypes`, `.is_unique`, `.isna().sum()`,
  `.loc` are assumed.
- **Chapter 10** (`10-hpc-slurm.qmd`): the four-run data and the
  updated `src/01_count_reads.sh` that counts every FASTQ (the
  mixed-state recovery below); the two runs labeled `WT_REP1` are
  separate biological samples in ENA (the Outcome's "sample labels").
  Kept in §9 and the Outcome.

**Either language.** Part III lets readers learn one language first,
so every hands-on step is an R | Python tabset
(`::: {.panel-tabset group="language"}`, STYLE-GUIDE §6: allowed in
this book only; Chapter 11 already uses it). The group makes a reader's
choice stick for the page. The text between tabsets is about tables,
not about either language. A reader who did only Chapter 12 or only
Chapter 13 can follow every required step in their tab (*Open
questions* 3).

**Input state.**

| Input | Required baseline (from) | Extra state |
|:------|:-------------------------|:------------|
| `data/meta/reads.tsv`, `samples.tsv` | 1 run (Chapter 3) | 4 runs (Chapter 10's local data step, or the catch-up script) |
| `results/read_counts.tsv` | 2 rows (Chapters 3/8) | 8 rows if Chapter 10's version of `src/01_count_reads.sh` was rerun after Chapter 10's downloads |
| `data/meta/samplesheet_upstream.csv` | 7 rows (Chapter 3) | — |
| `data/counts/*.tsv`, `data/meta/count_samples.tsv` | Chapter 12, or the catch-up script for readers who skipped it | — |
| `practice/share/meta/samples.tsv`, `samples_from_excel.csv` | Chapter 5 (catch-up: `STATE` ≥ 6) | — |

Every required step works with the baseline column; where a number
depends on the state the text gives both, as Chapter 13 does. One real
mixed state to plan for: **4-run metadata with a 2-row
`read_counts.tsv`** (the reader did Chapter 10's downloads but never
reran the count script; Austin's Mac project is in exactly this
state, *checked*). The supplied script stops with a message naming
the three runs without read counts (*checked (Codex)*: `SRR6357071`,
`SRR6357072`, `SRR6357076`) and what to do (§9); the text presents
that as the script doing its job and treats the mixed state as a
**supported diagnostic path**, not a corner case.

**Recovery depends on which count script the reader has**
(*checked (Codex)*, and I confirmed the cause in the snapshots):
Chapter 10's `src/01_count_reads.sh` counts every FASTQ and checks for
a header plus one row per file, so rerunning it gives 8 rows. Chapter
8's version hard-codes "a header and 2 rows"
(`setup/snapshots/ch08/src/01_count_reads.sh`), so with eight files it
fails with `read_counts: expected a header and 2 rows` and leaves the
old 2-row table in place. The message therefore says: "update
`src/01_count_reads.sh` to Chapter 10's version
(@sec-hpc-slurm, section id to confirm), then run `pixi run bash
src/01_count_reads.sh`". Rerunning the catch-up script is **not** the
fix for a populated project: at `STATE` ≥ 9 it runs `run_all.sh` only
when `results/read_counts.tsv` or `results/gtf_feature_counts.tsv` is
missing (`setup/bioinf-computing-setup.sh`, "Results the next chapters
read"), so an existing stale pair stays. Only a fresh project gets 8
rows from it.

**Boundaries.**

- Chapter 6 owns shell tools on tables (`cut`, `sort`, `uniq`, `awk`);
  here they appear only to show where they stop.
- Chapters 12–13 own reading a table, `.shape`/`dim()`, selecting and
  filtering, and the `padj` NA filter. Here: choosing types, checking
  keys, reshaping, joining, aligning, missing values, writing.
- Chapter 15 owns reference builds and chromosome names (`chr1` vs `1`,
  a join key problem in disguise: one sentence and a forward link).
- Chapter 17 owns the GTF attribute column (no attribute parsing here).
- Chapter 18 owns binary formats (`.rds`, Parquet, Arrow) and the
  pandas vs Polars comparison; pandas' `pyarrow` dtype backend is
  named once here (§4) and left there.
- Chapter 19 owns SQL `JOIN`; this chapter's join vocabulary (inner,
  left, anti, keys, one-to-one) is chosen so Chapter 19 can say "the
  same joins, in SQL".
- Chapter 26 owns nf-core's sample-sheet format and its schema checks.
- Chapter 36 owns text encodings beyond "save as UTF-8".
- Statistics for Omics / Transcriptomics own normalization and what
  `padj` means; here `padj` `NA` is only "not a number to replace".

## Outcome and check

- **Outcome:** readers can read a CSV or TSV in R or Python with the
  column types and missing-value tokens they chose, check its key
  column (unique, complete, not empty, no stray spaces or case
  differences), reshape between wide and long, join two tables on a
  key while catching missing keys and row multiplication (two separate
  failures, two separate checks), put a metadata table in the order of a count matrix,
  tell a missing value from a zero, and write a plain TSV (gzipped or
  not) that the other language reads back unchanged.
- **Check (laptop, no cluster):** from the project folder, run the
  supplied script in the language you use, then compare:

  ```bash
  pixi run Rscript --vanilla src/06_run_table.R     # or:
  pixi run python src/06_run_table.py
  cat results/run_table.tsv
  ```

  Expected: the script prints `run table: 4 runs, 3 sample labels;
  every run has metadata and read counts; read 1 = read 2 for every
  run` (one run and one label in the baseline state) and writes
  `results/run_table.tsv` with columns `run`, `sample`, `geo_sample`,
  `condition`, `replicate`, `reads_1`, `reads_2`; four rows, all
  `50000` / `50000` (*to check* with the written scripts; the join
  itself is *checked* in both languages, see §6). "Sample labels",
  not "samples": the two runs labeled `WT_REP1` are separate
  biological samples in ENA (Chapter 10), and the text says so in one
  sentence. **Output format** (what byte equality needs): UTF-8, LF
  endings, a header row, the seven columns in that order, rows sorted
  by `run`, integers without decimals or thousands separators, no
  quotes, `NA` as the missing marker (none expected). **Same answer two
  ways:** readers who run both scripts (`md5sum results/run_table.tsv`
  after each) get the **same MD5**, one per input state, which the
  chapter prints. Optional for readers (exercise 5), required in the
  catch-up test. Codex's scratch exports matched byte for byte
  (`e7aa4f27…` one run, `b42d6732…` four runs); recheck with the
  finished scripts (*to check*).

## Learning goals (draft of the opening callout)

By the end of this chapter you should be able to:

1. Explain why bioinformatics prefers TSV, and read CSV files with
   quoted commas, Windows line endings, or a byte order mark in R or
   Python.
2. Read a table with the column types and missing-value tokens you
   chose, and spot what a reader changed on the way in (lost zeros,
   trimmed spaces, text in a number column, missing-value strings).
3. Check a key column for duplicates, gaps, empty values, and
   spelling, and compare a sample table with the files on disk.
4. Reshape between wide and long, join two tables while checking
   separately for missing keys and for row multiplication, and put
   metadata in the order of a count matrix.
5. Tell a missing value from a zero, and write a TSV that R, Python, and
   the shell read the same way.

## Before you start (callout) and the catch-up script

Same form as Chapters 11–13 (`plans/book_folder_setup.md`; checklist in
`setup/README.md`, *Adding a chapter*):

- **Know:** reading a table and checking it in one language
  (`@sec-r-essentials-read` and `@sec-r-essentials-select`, **or**
  `@sec-python-essentials-pandas`; either chapter is enough, and the
  callout says so) · the project's metadata tables
  (`@sec-organizing-projects-metadata`) · sorting and counting with
  shell tools (`@sec-text-tools`, the `sort | uniq -c` table) · line
  endings (`@sec-linux-system-line-endings`) · Chapter 8's numbered
  scripts and git routine (`@sec-shell-scripts-pipeline`,
  `@sec-shell-scripts-git`). Section ids to confirm against the
  drafted chapters at drafting time.
- **Have:** on the laptop, the book folder as Chapter 13 leaves it:
  the book environment (with Chapter 12's R packages and Chapter 13's
  Python packages, both already in the tagged environment), the tables
  in `data/meta/`, `results/read_counts.tsv` from Chapter 8's script,
  Chapter 12's count tables in `data/counts/` with
  `data/meta/count_samples.tsv`, and Chapter 5's practice folder
  `practice/share/`. "If you skipped Chapter 12 (Python first), the
  catch-up script adds its count tables without touching your files."
  Four-run or one-run tables both work; the text gives both numbers.
  The callout ends "Skipped ahead? On the laptop: `bash
  ~/bioinf-computing-setup.sh 14` (@sec-book-setup-skipping)".
- **Adds to the project:** `src/06_run_table.R`, `src/06_run_table.py`
  (and their output `results/run_table.tsv`, git-ignored with
  `results/`). Practice files (`quoted.csv`, `ids.csv`,
  `counts_lt5.csv`, the two toy join tables, the conflicting
  `practice/share` copy, `samples_messy.csv`, the supplied input sets
  for §9's breakages, `samples.tsv.gz`) go in
  `~/bioinf-computing/ch14/`; the first hands-on block starts with
  `mkdir -p ch14` (the catch-up script builds prerequisites only, never
  chapter practice folders). So drafting includes:
  - **Snapshot** `setup/snapshots/ch14/`: `src/06_run_table.R` and
    `src/06_run_table.py`, each a `block` row in `snapshots/index.tsv`
    (only one chapter block each may carry the `filename=`; the
    annotated copy and breakages use other labels, as in Chapter 13).
  - **Script:** `LAST_KNOWN` raised to 15, so the supported chapter
    advances; but no new folder, no download, and no new conditional
    project-building step, so no manifest row. `results/run_table.tsv`
    is not made by the script: Chapter 15's plan reads
    `results/read_counts.tsv` directly, not the run table (checked
    in `plans/chapter_15.md`). A **fresh** project from the script
    gets an 8-row `read_counts.tsv` (it downloads Chapter 10's FASTQs
    and selects the newer snapshot before running `run_all.sh`;
    *checked (Codex)*: `run.sh 14` passes). A **populated** project
    keeps its existing results pair, so it can still be in the mixed
    state: the chapter's text, not the script, handles that (*Input
    state*).
  - **Environment:** no change (`.xlsx` is reference only, *Open
    questions* 2).
  - **Test:** `tests/catchup/ch15.sh`: both scripts run in a fresh
    process and print the summary line; their outputs have the same
    MD5 (the four-run one the chapter prints: a fresh catch-up home is
    always in the four-run state; `scripts/ch14_values.{R,py}` checks
    the one-run MD5). Then the breakage fixtures (§9, the one-run
    supplied input sets), each run with the output path pointed at a
    scratch file that already holds a good table: assert a nonzero
    exit, the intended diagnostic in stderr, and that the scratch
    output is unchanged. Fixtures: missing run, trailing-space key,
    duplicated key, missing mate, invalid count (`-1` or `12.5`), mate
    path that belongs to another run. Then Chapter 15's first command.
    Add 15 to CI's chapter list in `.github/workflows/catchup.yml`.
  - **`tests/catchup/ch14.sh`** (written with Chapter 13) ends with
    `pd.read_csv("results/read_counts.tsv", …).shape` as "Chapter 14's
    first command", printed but not asserted (*checked (Codex)*: it
    printed `(8, 8)`). Replace it with this chapter's real first
    command (§1, reading `samples.tsv` in both languages) and assert
    the expected header or shape.
  - **Chapter 2:** a row in `tbl-setup-by-chapter`: "| 15 |
    @sec-tabular-data's scripts `src/06_run_table.R` and
    `src/06_run_table.py` |".
  - **Done when** `make check` and `HOME=$(mktemp -d) bash
    tests/catchup/run.sh 15` pass.

## Sections

Same pattern as Chapters 1–13: each section opens with something
readers run, then names the idea. **Working directory:** every command
runs from the project folder (`cd ~/bioinf-computing`); R runs through
`pixi run Rscript` or the console from Chapter 12, Python through
`pixi run python` or a `# %%` cell from Chapter 13. Practice files live
in `ch14/` and are addressed as `ch14/…` from the project folder.

**Two sittings.** Sitting A (§1–§4) ends with **a checked input
table**: read with chosen types and missing tokens, its key checked.
Sitting B (§5–§9) reshapes, joins, writes, and ends with the supplied
script's checked run table. Order follows Codex's suggestion: types
and keys come **before** reshaping, so every later step works on a
table already checked. Required: all except blocks marked *extension*
or *reference*. Extensions: §3 opening a gene list in a spreadsheet
program, §8 large-file reading and partial reads, exercises 5–6.

1. **What this chapter does.** Learning-goals callout. One paragraph:
   most of what goes wrong in an analysis before any statistics goes
   wrong in a table: a sample that silently drops out of a join, an ID
   that lost its zeros, a gene name turned into a date. *Start
   hands-on (laptop):* `mkdir -p ch14`, then look at three tables the
   project already holds, with Chapter 7's `cat -A` (tabs show as
   `^I`, Windows endings as `^M`):

   ```bash
   head -3 data/meta/samples.tsv | cat -A
   head -3 data/meta/samplesheet_upstream.csv | cat -A
   head -3 practice/share/meta/samples_from_excel.csv | cat -A
   ```

   Tab-separated; comma-separated with LF; comma-separated with CRLF
   (*checked*: `sample,run_folder,condition,reads^M$`). Then one line in
   each language that reads `samples.tsv` and prints its shape (the
   new first command for `tests/catchup/ch14.sh`, with its shape
   asserted). Key idea: "Every time you read a table, check what the
   reader did to it: the types, the key column, and the missing
   values." [learning goals; key idea]

2. **CSV and TSV: separators, quotes, and line endings.**
   *Start hands-on:* readers make `ch14/quoted.csv` with one supplied
   `printf` line: a byte order mark, CRLF endings, a description with a
   comma inside quotes, and a sample ID with a trailing space
   (`"wild type, rep 1"`, `WT_REP2 `). Then:
   - `cat -A ch14/quoted.csv` shows the physical bytes (`M-oM-;M-?` for
     the BOM on the header, `^M$` line ends). `cat -A` is the check,
     not the editor's display (which depends on VS Code's language mode
     and settings);
   - `cut -d, -f3 ch14/quoted.csv` gives the wrong column for the
     quoted row: ` rep 1"` instead of `12` (*checked (Codex)*;
     Chapter 6's promise). The failure here is about **quoting**; the
     BOM is a separate problem a byte-oriented tool also carries along
     on the header line (one sentence);
   - R `read_csv("ch14/quoted.csv")` and pandas
     `pd.read_csv("ch14/quoted.csv")` both give three columns named
     `sample`, `description`, `reads`, with `reads` numeric
     (*checked*: on this file the BOM is removed, the quoted comma
     stays inside its field, CRLF is handled; base R's `read.csv` also,
     R 4.4.3, *checked*). Say "on this file": this is not a guarantee
     about every encoding (Chapter 36);
   - Chapter 5's `practice/share/meta/samples_from_excel.csv` (CRLF):
     the reader's `reads` column is a number and sums to **194** with
     the duplicate row (*checked (Codex)* in both languages), where
     Chapter 8's `while read` saw `12\r`.
   The trailing space is kept for §4.
   *Then name it:* a **delimited text** table has one record per line
   **in the usual case** and a **separator** between fields; **CSV**
   uses commas and protects a comma inside a field with double quotes
   (and a quote inside a quoted field by doubling it), as RFC 4180
   describes. One short note: RFC 4180 also allows a line break inside
   a quoted field, so a CSV record can span two physical lines, which
   is one more thing `wc -l` and `while read` get wrong. **TSV** uses
   tabs and, in practice, no quoting. Why bioinformatics uses tabs:
   commas are common inside values (descriptions, author lists,
   `wild type, rep 1`), tabs almost never; tab is `cut`'s default; and
   the field formats (BED, GTF, GFF3, SAM, VCF; Chapters 16–17) are all
   tab-separated. Pitfall: an editor that turns typed tabs into spaces
   (VS Code's *Insert Spaces*); supplied fixtures are made with
   `printf '\t'` so they contain real tabs whatever the editor does, and
   `cat -A` shows `^I` for a real tab. CRLF and the BOM: harmless to
   the R and Python readers on this file, harmful to shell tools
   (`csv-is-csv` revisited). [`fig-delimited-anatomy`,
   `tbl-delimited-formats`; misconception `csv-is-csv` (revisited);
   self-check]

3. **Spreadsheets: what they do to data** (motivation for §4).
   *Start with real cases* (no human data is used; gene symbols are
   names, cited from the papers): spreadsheet programs convert some
   gene symbols to dates (`SEPT2` → `2-Sep`, `MARCH1` → `1-Mar`) and
   some IDs to numbers in scientific notation. Two separate
   observations, not one trend line (figures *checked* against the
   papers through scite, 2026-12-09):
   - Ziemann et al. 2016 screened supplementary Excel files from 18
     selected journals (2005–2015) and confirmed gene name errors in
     **704 of 3,597** papers with Excel gene lists (**19.6%**);
   - Abeysooriya et al. 2021 scanned PubMed Central (2014–2020) with an
     improved detector that also caught dates stored as five-digit
     serial numbers, and found errors in **30.9% (3,436 of 11,117)**
     of articles with supplementary Excel gene lists. Different sample
     and detector, so the two percentages are not a measured rise.
   In 2020 the HGNC renamed the affected human genes (`SEPTIN2`,
   `MARCHF1`; Bruford et al. 2020) so that spreadsheets stop converting
   them. One sentence: current Excel releases have data-conversion
   settings (Microsoft's *Advanced options*), so what happens depends
   on version, settings, locale, and how the file is opened.
   *Optional hands-on (extension, captured for everyone):* save a
   supplied gene list as `ch14/genes.csv`, open it in Excel, Numbers,
   or LibreOffice Calc, save, and compare with `diff`. The capture
   names the program, version, import route (double-click vs import
   wizard), conversion settings, and locale (*to check* on Austin's
   Mac).
   *Then name the damage* in `tbl-spreadsheet-damage`: dates from
   names, leading zeros dropped (`00123`), long numbers rounded or
   shown as `1.23E+11`, text like `1-2` turned into a date, cells
   trimmed or not, colors and merged cells that carry meaning no reader
   keeps, two tables on one sheet, the row limit (1,048,576 in `.xlsx`).
   Key point: **reading cells as text cannot undo a conversion**: an ID
   already stored as a date or number in the workbook stays converted,
   and exporting that workbook to CSV writes the damage out.
   *Then the rules* (Broman & Woo 2018), as a short list: one header
   row; one thing per cell; no meaning in color or formatting; dates as
   `YYYY-MM-DD` (ISO 8601) text; a missing value written the same way
   every time; keep a data dictionary (a README line per column,
   Chapter 3); keep the original read-only; export to CSV/TSV and read
   the export with code, never edit the analysis copy in a spreadsheet.
   *Reading `.xlsx` (reference):* `readxl::read_excel(path, col_types =
   "text")` in R, `pd.read_excel(path, dtype=str)` in Python (needs
   openpyxl): import identifier columns as text, then set types; this
   protects what is still text in the file, nothing more (*Open
   questions* 2). [`tbl-spreadsheet-damage`; misconception
   `spreadsheet-is-harmless`; self-check]

4. **Identifiers, column types, and missing tokens: what the reader
   changed.** *Start hands-on* with **two** supplied files, so each
   shows one thing (Codex: pandas infers different types for the two
   cases):
   - `ch14/ids.csv` (a header and six rows): IDs `00123`, `00456`, `00789`, one
     written `00456 ` with a trailing space, one ID that is literally
     `NA` (a real sample name that a reader can turn missing), an empty
     ID; a column header `WT-REP1`; a count column with one blank and
     one `n/a` (no `<5` here);
   - `ch14/counts_lt5.csv`: the same counts with a `<5` and no blank.
   Read each with each reader the reader's tab offers (R: readr and
   base R `read.csv`; Python: pandas) and compare. Every row of
   `tbl-reader-defaults` is *checked*:

   | What | readr `read_csv` / `read_tsv` | base R `read.csv` | pandas `read_csv` |
   |:-----|:-----------------|:------------------|:------------------|
   | `00123` | kept as text `"00123"` | number 123 | number 123 |
   | `WT_REP2 ` (trailing space) | trimmed (`trim_ws = TRUE`, both functions) | kept | kept |
   | header `WT-REP1`, `2h` | kept | `WT.REP1`, `X2h` (`check.names`) | kept |
   | `NA`, even in a text ID column | missing | missing | missing |
   | `null`, `n/a` | kept as text | kept as text (*checked*) | missing (default `na_values`) |
   | an empty text field | missing | `""` (*checked (Codex)*) | missing |
   | a blank number | missing | missing | NaN; column becomes `float64` |
   | `<5` among numbers | whole column text | whole column text (*checked*) | whole column text (`str`) |

   Lesson in one line: **three readers, three sets of defaults**;
   "it read without an error" says nothing about what it kept
   (`no-error-means-correct` revisited). Choosing the type of the ID
   column is not enough: a string ID column still loses a sample
   called `NA` (*checked* in both readers) and, in pandas, `null`.
   *Then choose an import schema: types and missing tokens together.*
   R `read_csv(…, col_types = cols(id = col_character(), count =
   col_integer()), na = c("", "n/a"), trim_ws = FALSE)`; pandas
   `dtype={"id": "str", "count": "Int64"}, keep_default_na=False,
   na_values=["", "n/a"]` (Chapter 13's surprise, resolved): now `NA`
   stays a name and only the tokens you listed become missing
   (*checked*: `keep_default_na=False` keeps `NA` and `null` as text).
   Then the `<5` file: readr with `col_integer()` gives `NA`, warns,
   and `problems()` names the row and column, expected "an integer",
   actual `<5` (*checked* on the first fixture: row 3, column 2); pandas
   `Int64` stops: `ValueError: Unable to parse string '<5' at position
   …` (*checked*: position 1 on the first fixture; both positions to
   recapture on `counts_lt5.csv`). To find such values,
   `pd.to_numeric(col, errors="coerce")` / `as.integer()` turns them
   into missing, so count **new** missing values only:
   `(coerced.isna() & col.notna()).sum()` / `sum(is.na(x2) &
   !is.na(x))`, so blanks already missing do not inflate the count
   (*checked*: 1). A number column that arrives as text is a message,
   not a nuisance: find the value (`<5`, `1,234`, `n/a`) and decide
   what it means. One background note: pandas 3 stores text as `str`
   and can store columns with Arrow (`dtype_backend="pyarrow"`), named
   only (Chapter 18; pyarrow is not in the book environment,
   *checked*).
   *Then check the key column* (`tbl-table-checks`, R | Python | what
   to look for): unique (`anyDuplicated()` / `.is_unique`), complete
   (`anyNA()` / `.isna().sum()`), **not empty or whitespace-only**
   (`trimws(x) == ""` / `s.str.strip() == ""`), no surrounding spaces
   (`any(x != trimws(x))` / `(s != s.str.strip()).any()`; needs
   `trim_ws = FALSE` in readr, or readr has already hidden it), one
   spelling (`sort(unique(x))` / `.value_counts()` shows `WT_REP1` and
   `WT_rep1` side by side), expected values only (`%in%` / `.isin()`).
   Rule: **detect and stop, do not silently fix**; trimming or
   upper-casing IDs is a decision to record (Chapter 3's notebook).
   *Then Chapter 6's promises, on `practice/share/meta/samples.tsv`*
   (7 lines: `sample_B` twice with identical values): exact duplicates
   (`duplicated()` / `.duplicated()` on all columns) can be dropped with
   `distinct()` / `.drop_duplicates()`; a supplied edited copy where
   the second `sample_B` row says `31` reads is a **conflict**:
   duplicated key, different values, so stop and ask (`duplicated` on
   the key column only finds it). Then the table vs the disk:
   `file.exists(file.path("practice/share", run_folder))` /
   `Path("practice/share", f).exists()` → `sample_D` (`run4`) and
   `sample_E` (`run5`) have no folder (*checked (Codex)* in both).
   Sitting A ends here, with a checked input table.
   [`tbl-reader-defaults`, `tbl-table-checks`; misconceptions
   `reader-keeps-text`, `uniq-finds-all-duplicates` (revisited, from
   Chapter 6); self-check]

5. **Tidy data: one row per observation**, on tables already checked.
   For each example the text first **names the observation** (what one
   row is). *Start hands-on* with Chapter 12's count matrix in both
   shapes: `gene_counts.tsv` is **wide** (124 rows × 6 columns:
   `gene_id` and five sample columns); `pivot_longer()` / `melt()`
   makes it **long**, one row per gene–sample pair (620 rows:
   `gene_id`, `sample`, `count`; *checked* in both). Then back:
   `pivot_wider()` / `.pivot()` recovers the 124 × 6 matrix with the
   same labels and values, checked, not assumed (*checked (Codex)* in
   both). Then two untidy columns the project already has:
   - `count_samples.tsv` (observation: one count column) has `runs`
     holding two runs in one cell for `WT_REP1` and
     `RAP1_UNINDUCED_REP2` (`SRR6357070,SRR6357071`), and the parallel
     `geo_samples`. Split both **together** so run and GEO sample stay
     paired: R `separate_longer_delim(cs, c(runs, geo_samples), delim =
     ",")`, pandas `explode` of both split columns at once; 5 rows
     become 7 run–GEO pairs (*checked (Codex)* in both; single-column
     split *checked*). One sentence on why splitting the two columns
     separately can mismatch them.
   - `read_counts.tsv` (observation: one FASTQ file = one run–mate)
     has a `file` column holding two facts, the run and the mate
     (`data/raw/SRR6357070_1.fastq.gz`). Extract both (R `sub()` on
     `basename()`, pandas
     `.str.extract(r"(SRR\d+)_([12])\.fastq\.gz$")`), then
     `pivot_wider()` / `.pivot()` to the summary observation, one row
     per run with `reads_1`, `reads_2` (*checked*: 4 rows × 3 columns
     in the four-run state; pandas leaves a `columns.name` of `mate` to
     clear, *checked*). `.pivot()` refuses a duplicated run–mate pair
     and `pivot_wider()` warns with list-columns (*to check* both
     messages): one more reason to check the key first.
   *Then name it* (Wickham 2014): **tidy** = each variable a column,
   each observation a row, each value a cell. Tidy is the shape for
   joining, filtering, and plotting; the wide matrix is still the right
   shape to **hand to** a tool that expects one (DESeq2's count matrix,
   Chapter 12), so the skill is converting both ways, not always being
   long. One sentence: an nf-core sample sheet is tidy by run, which is
   why labels repeat. [`fig-tidy-shapes`; self-check]

6. **Joining tables.** *Start hands-on* with two toy tables typed in
   (four rows each, small enough to check by hand): `runs` (run,
   sample) and `conditions` (sample, condition), where one sample is
   spelled `WT_rep2`, one run's sample is missing from `conditions`,
   and `conditions` lists `WT_REP1` twice by mistake. Then the project
   tables. The section teaches **two independent failures** and a
   check for each: keys that do not match (coverage) and keys that
   repeat (cardinality). A matching row count proves neither: a dropped
   row and a duplicated row can cancel out (the figure and exercise 3
   show it).
   *(a) Inner and left joins.* `inner_join()` / `merge(how="inner")`
   drops the unmatched run without a word; `left_join()` /
   `how="left"` keeps it with `NA` in `condition`. Name the **key**
   (the column the rows are matched on) and the join types in
   `tbl-join-types` (inner, left, right, full, anti; dplyr | pandas |
   keeps | typical use).
   *(b) Coverage: which keys have no partner?* Two anti-joins, one in
   each direction (`anti_join(x, y)` and `anti_join(y, x)`), name the
   missing and the extra keys; in pandas, an **outer** merge with
   `indicator=True` and `_merge.value_counts()`: every row must be
   `both` (*checked*: `both 4`, `left_only 0`, `right_only 0` on samples
   vs read counts). The toy's `WT_rep2` and a supplied trailing-space
   copy (`WT_REP1 `) are found this way: Chapter 3's promise (read with
   `trim_ws = FALSE` in R, or readr hides the space first).
   *(c) Cardinality: row multiplication.* The duplicated `WT_REP1` row
   in `conditions` doubles that sample's runs. On the project tables
   (four-run state): joining `reads.tsv` to `samples.tsv` **by
   `sample`** gives 6 rows instead of 4 (*checked* in both: `WT_REP1`
   has two runs in each table, 2 × 2); dplyr warns "Detected an
   unexpected many-to-many relationship between `x` and `y`"
   (*checked*); pandas says nothing (*checked*). By `run` it gives 4.
   Baseline readers (one run) see it only in the toy; the text says so.
   *(d) Say what you expect, and know what each argument checks.*
   - dplyr `relationship = "one-to-one"` and pandas
     `validate="one_to_one"` check **uniqueness of matches** only. With
     `by = "sample"`: "Each row in `x` must match at most 1 row in `y`"
     (*checked*); pandas: `MergeError: Merge keys are not unique in
     either left or right dataset; not a one-to-one merge` (*checked*).
   - dplyr `unmatched = "error"` checks only the keys that **would be
     dropped**: in a left join, only `y`'s. A four-run `samples.tsv`
     left-joined to a one-run count table with `relationship =
     "one-to-one", unmatched = "error"` **passes** and leaves three
     `NA` rows (*checked*); the reverse direction errors (*checked*).
     An **inner** join with `unmatched = "error"` checks both sides:
     "Each row of `x` must have a match in `y`. Row 2 of `x` does not
     have a match." (*checked*). pandas has no such argument: use the
     outer-merge indicator from (b).
   - Missing keys match each other: a missing key on both sides is
     joined as if it were a value, in dplyr (default `na_matches =
     "na"`) and pandas, even with one-to-one validation (*checked*).
     So check keys complete and unique (§4) before joining.
   - The recipe for tables that must have the same keys: check keys
     (§4), two anti-joins (or the indicator), then a join with the
     relationship stated, then count rows. In dplyr `inner_join(…,
     relationship = "one-to-one", unmatched = "error")` does the last
     two in one call.
   - Also: joining `reads.tsv` and `samples.tsv` by `run` only gives
     two sample columns, `sample.x`/`sample.y` (R) or
     `sample_x`/`sample_y` (pandas) (*checked*): join by both columns,
     or join by `run` and check the two agree; never keep one and drop
     the other unchecked.
   *(e) Order: lining metadata up with a count matrix* (Chapter 12's
   promise), after keys are validated on both sides. Shuffle
   `count_samples.tsv` (supplied seed). First the labels: the count
   table's sample labels are its columns **minus `gene_id`** (R
   `colnames(counts)[-1]`; pandas `counts.columns.drop("gene_id")`, or
   `set_index("gene_id")` first and say so). Check both label sets are
   complete and unique and that the sets agree (Chapter 12's three
   checks). Then reorder: R `cs[match(labels, cs$sample), ]`, pandas
   `cs.set_index("sample").loc[labels]`; then compare the aligned
   order with the desired one (`identical(...)` / `list(...) ==
   list(...)` → `TRUE`, *checked* in both). Pitfall from the review,
   *checked*: `cs.set_index("sample").loc[counts.columns]` on the table
   as read raises `KeyError: "['gene_id'] not in index"`. `match()`
   returns `NA` for a missing label and `.loc` raises `KeyError`, which
   is why the set checks come first. Why it matters: this count-matrix
   workflow (Chapter 12's DESeq2 example) needs the sample table rows
   in the count columns' order before building the model input; no
   general claim about what any tool does with mismatched names. Join
   order: pandas documents that a left merge (`sort=False`, the
   default) keeps the left keys' order; dplyr says it keeps the left
   input's order "as much as possible". Keep the explicit order check
   anyway. One more sentence: `chr1` vs `1` in two annotation files is
   the same problem, a key spelled two ways (Chapter 15).
   [`fig-join-types` (stepped), `fig-align-by-key`, `tbl-join-types`;
   misconceptions `join-keeps-rows`, `membership-means-matched`
   (revisited); pitfall "check keys on both sides, then rows before and
   after every join"; self-check]

7. **Missing value vs zero.** *Start hands-on* straight from §6's
   left-join result: the four-run `samples.tsv` joined to a read-count
   table that holds only `SRR6357070` (the baseline state, or a
   one-row toy), the very call that passed `unmatched = "error"`: the
   other three runs get `NA` (R) or `NaN` (pandas), and pandas turns
   `reads_1` into `float64` and prints `50000.0` (*checked*). Replacing
   those with 0 (`replace_na()` / `.fillna(0)`) would claim three runs
   had **zero reads**; they were never counted. What the `NA` tells
   you is only that the join found no matching record: inspect the
   inputs to tell an uncounted run from a stale result or a misspelled
   key. *Then the cases where zero is right:* `gene_counts.tsv` lists
   every gene in the annotation, so a 0 means zero reads or fragments
   **assigned to that gene under the counting tool's rules**, not
   evidence that the gene is not expressed; a tool that writes only
   non-zero rows makes a missing gene a zero count, but only its
   documentation can tell you that. `padj` `NA` in
   `deseq2_results.tsv` (18 of 124, *checked*; 17 of those 18 have zero
   counts in all five samples, *checked*) means no adjusted p-value is
   available for that row, neither 0 nor 1; why is left to
   Transcriptomics. *Then the arithmetic:* a mean over three values
   with one missing is different when the missing value is skipped or
   counted as 0 (toy). *Then writing it out:* readr's `write_tsv()`
   writes `NA`; pandas' `to_csv()` writes an empty field; base R
   `write.table()` adds row names and quotes unless told (all
   *checked*). Each language reads the other's default back as missing
   (readr's default `na = c("", "NA")`; pandas' default list includes
   `NA`), but shell tools and other programs do not: choose one marker
   for the project and set it (`na =` / `na_rep=`); the supplied
   scripts write `NA` (*Open questions* 5). [`tbl-missing-vs-zero`;
   misconception `blank-means-zero`; self-check]

8. **Reading and writing tables in R and Python.** One short hands-on,
   then reference. *Hands-on:* write `samples.tsv` to
   `ch14/samples.tsv.gz` in each language, show it with
   `zcat < ch14/samples.tsv.gz | head`, and read it back.
   - Both read `.gz` directly and choose compression from the name
     when writing (readr `write_tsv("x.tsv.gz")`; pandas
     `compression="infer"` by default); both write real gzip that
     `zcat` reads (*checked (Codex)*).
   - Writing a plain TSV: R `write_tsv(df, path)` (no quotes on plain
     text, no row names); pandas `df.to_csv(path, sep="\t",
     index=False)` (Chapter 13); base R needs `sep = "\t", quote =
     FALSE, row.names = FALSE`.
   - **A shell-readable TSV is a contract, not a default.** The
     project's rule: one header row, a reserved missing marker (`NA`),
     and **no tabs, carriage returns, or line breaks inside values**.
     The writers do not enforce it: `write_tsv()` given a value with an
     embedded tab or newline produced extra fields and extra lines
     (*checked (Codex)*). Scripts check values before writing.
   - **Round trip under one schema:** write, read back with the **same
     column types and missing tokens**, then compare values, column
     names, and row order (`all.equal()` on data frames / `.equals()`).
     `identical()` on a tibble read back is `FALSE` even when the
     values match, because readr attaches a column specification
     (*checked*); readr passed a value comparison and pandas its typed
     round trip (*checked (Codex)*).
   - *Reference:* reading part of a file (`col_select =` / `usecols=`;
     `n_max =` / `nrows=` for a first look); large tables
     (*extension*: `data.table::fread()`, Polars, and the binary formats
     of Chapter 18; no memory multiplier quoted unless measured);
     `.xlsx` (§3, reference). Encoding: save text tables as UTF-8 (one
     sentence; Chapter 36).
   [`tbl-read-write-tables` (extends Chapter 12's `tbl-read-functions`
   with a Python column); self-check]

9. **The supplied script: one checked run table.** *Start hands-on:*
   readers save `src/06_run_table.R` **or** `src/06_run_table.py`
   (both embedded, about 80 lines each; *Open questions* 1), read it
   with the annotations beside it, run it from the project folder in a
   fresh process (the Outcome check), and commit it. **The validation
   contract**: every check below stops with a message naming the
   offending values and a nonzero exit, and the previous output is
   left untouched. In order (each step one of §2–§8):
   1. settings block: the three input paths and the output path (so
      the breakages point at copies in `ch14/` and a scratch output,
      never at the real metadata or results);
   2. read `reads.tsv`, `samples.tsv` with every column text except
      `replicate` (integer), **no missing tokens** (`na =
      character()` / `keep_default_na=False, na_values=[]`) and
      `trim_ws = FALSE` in R, so `NA` stays a name and spaces stay
      visible; read `read_counts.tsv` keeping `file` and `num_seqs`.
      In R, stop if `problems()` is not empty;
   3. required columns present in all three tables (stop naming the
      missing column);
   4. no empty or whitespace-only field in a column the checks or the
      output use; `run` unique, no surrounding spaces, in both metadata
      tables;
   5. read counts: each `file` matches `SRR…_1/2.fastq.gz` (stop
      otherwise); `num_seqs` a nonnegative whole number; exactly
      **one row per `(run, mate)`**; **both mates for every run**
      (a missing mate gets its own message: "SRR6357071: read 2 count
      missing", distinct from a run with no counts at all); then pivot
      to one row per run;
   6. coverage and agreement between `reads` and `samples`: two
      anti-joins (or the indicator), stop listing missing and extra
      runs; then join by `run`, one-to-one, and check the two `sample`
      columns agree;
   7. coverage of the read counts: a metadata run with no counts stops
      with the mixed-state message (*Input state*: "update
      `src/01_count_reads.sh` to Chapter 10's version, then rerun
      it"); a count-table run **absent from the metadata** also stops
      (policy for the book's one- and four-run inputs: the two must
      agree exactly);
   8. the count table's file paths agree with `fastq_1` / `fastq_2`
      for the same run (so equal totals from the wrong run's files
      cannot pass); every FASTQ path in `reads.tsv` exists; read 1 =
      read 2 for every run;
   9. no tab, CR, or LF inside any value (§8's contract); sort by
      `run`; write `results/run_table.tsv` through a `.tmp` name
      (Chapter 8) in the Outcome's exact format, `NA` as the marker;
      print the summary line only after the file is in place.
   The two scripts write **byte-identical** files in each input state
   (*to check*; Codex's scratch exports already matched).
   *Then adapt it:* add `condition` counts to the summary (one line).
   *Then break it on purpose.* Every reader gets the **same** supplied
   input sets in `ch14/breaks/`, built from the **one-run baseline**
   (`SRR6357070`, whose two FASTQs every reader has): a good set
   (`reads.tsv`, `samples.tsv`, a 2-row `read_counts.tsv`) and three
   copies of it, each with **one** error. All three inputs are
   supplied, so the reader's own state (one or four runs, mixed or not)
   never changes the result. First run the good set with the output
   at `ch14/run_table_test.tsv` (a good table to protect), then each
   broken set by changing the settings block: (a) `samples.tsv` with
   the run typed `SRR6357007` → step 6's anti-joins name it on both
   sides; (b) `reads.tsv` with `SRR6357070 ` (trailing space) → step 4
   in both scripts (the R script reads with `trim_ws = FALSE` on
   purpose, and says why); (c) `samples.tsv` with its row duplicated →
   step 4. Each error is caught before the steps that touch FASTQ
   files. Readers check three things each time: the exit status
   (`echo $?` nonzero), the message, and that
   `ch14/run_table_test.tsv` is unchanged (`md5sum` before and after).
   The catch-up test adds the missing-mate, invalid-count, and
   wrong-path sets, built the same way (*Before you start*). Commit with
   Chapter 8's routine.
   [annotated script; pitfall "trust the output only from a run that
   printed the summary line"; self-check]

10. **Summary and exercises.** Summary bullets, one per section, and an
    R | Python summary table of the functions used (as Chapter 13's
    closing table).

## Visuals and teaching aids

### Figures (SVG, §7)

Color roles (STYLE-GUIDE §2): `given` for data tables and files;
`good` only for checks that pass (rows matched, order identical);
`warn` only for problems (an unmatched row, a duplicated key, a
multiplied row, a converted gene name); keys highlighted with the
accent; everything else neutral `ink`, `line`, `surface`. Outcomes
labeled in text, never color alone.

| Label | Section | Kind | What it shows |
|:------|:-------:|:-----|:--------------|
| `fig-delimited-anatomy` | 2 | static | The bytes of `quoted.csv`'s first two lines: BOM (`EF BB BF`), fields, the quoted comma inside `"wild type, rep 1"`, `\r\n`; under it, the same row as TSV (tabs as →). Arrows: "`cut -d,` splits here" (`warn`) vs "a CSV reader splits here". |
| `fig-tidy-shapes` | 5 | static | Left: the wide count matrix (3 genes × 3 samples, cut from `gene_counts.tsv`); right: the same values long (`gene_id`, `sample`, `count`); arrows `pivot_longer` / `melt` and back. Below: a cell holding `SRR6357070,SRR6357071` split into two rows. |
| `fig-join-types` | 6 | stepped (5 steps) | One close-to-final example (the toy tables), keys highlighted: (1) the two key sets side by side, the missing key and the repeated key marked; (2) inner join: the unmatched run gone; (3) left join: kept with NA; (4) the repeated key multiplying rows; (5) both problems at once: the row count equals the input's because one dropped row and one extra row cancel out, which is why the checks are on keys, not counts. Each step states the input key sets and the output row count; one sentence per step. Exercise 3 uses the same key sets. |
| `fig-align-by-key` | 6 | static | Count-matrix sample columns in order across the top (`gene_id` set aside); the shuffled `count_samples` rows on the left; lines from each row to its column; after `match()` / `.loc` the rows line up; `identical()` → TRUE (`good`). |

Possible fifth, only if the text needs it: `fig-spreadsheet-damage`
(three cells before and after a save: `SEPT2`, `00123`,
`2310009E13`). Prefer the table.

### Interactive figure (Observable JS, optional)

- None. (A "pick a join type, see the rows" widget would duplicate the
  stepped figure.)

### Tables (§5)

| Label | Section | Columns |
|:------|:-------:|:--------|
| `tbl-delimited-formats` | 2 | Format · separator · quoting · where you meet it · read with — CSV, TSV, BED/GTF/GFF3/SAM/VCF (tab, own rules, Chapters 16–17), `.xlsx` (not text) |
| `tbl-spreadsheet-damage` | 3 | Typed · becomes · why · prevention — gene symbol → date, leading zeros, long IDs → `E+` notation, `1-2` → date, row limit, color/merged cells |
| `tbl-reader-defaults` | 4 | What · readr · base R · pandas (rows in §4, all *checked*) |
| `tbl-table-checks` | 4 | Question · R · Python · look for — shape, types, unique key, missing, empty or whitespace-only, spaces, spelling, allowed values |
| `tbl-join-types` | 6 | Join · dplyr · pandas · keeps · use it to — inner, left, right, full, anti, plus the expectation arguments and **what each one checks** (`relationship` / `validate`: matches unique; `unmatched`: only keys that would be dropped; `indicator`: coverage on both sides) |
| `tbl-missing-vs-zero` | 7 | Value · means · example in this project · safe to replace with 0? |
| `tbl-read-write-tables` | 8 | Task · R (readr) · R (base) · Python (pandas) — read TSV/CSV, read `.gz`, choose types, choose missing tokens, keep spaces, write TSV, write `.gz`, missing marker, part of a file |

### Code (§6)

- **Where commands run:** laptop throughout:
  `filename="Terminal (laptop)"`, `filename="R console (laptop)"`
  (Chapter 12's label), `filename="ch14/explore.py"` or a Python REPL
  label as Chapter 13 used; `filename="src/06_run_table.R"`,
  `filename="src/06_run_table.py"` for the snapshot blocks only.
- **Tabsets:** every step with code is a `group="language"` tabset, R
  first, then Python (Chapter 11's order). Shell-only steps (§1, §2's
  `cut`) are not in tabsets.
- **Tier:** *captured* output, as Chapter 13 decided: a
  `scripts/ch14_values.R` and `scripts/ch14_values.py` pair builds a
  scratch project from the pinned test data and the snapshots, prints
  every value the text shows, runs both supplied scripts and their
  breakages, and checks the two outputs' MD5s. The build needs neither
  language. Chapter 12 used executed R chunks with `freeze`; mixing
  executed R with captured Python on one page would make the two tabs
  behave differently, so captured for both (*Open questions* 4).
- **Supplied files:** embedded in the chapter (Chapter 10's
  convention), all made with `printf` so tabs are real: `quoted.csv`,
  `ids.csv`, `counts_lt5.csv`, the two toy join tables, the conflicting copy of `practice/share`'s table,
  the `ch14/breaks/` input sets, both scripts. `genes.csv` for the optional
  spreadsheet test.
- **Annotations** on the first `col_types` / `dtype` block, the
  first join with expectations, the `match()` / `.loc` alignment, and
  both scripts' check steps.

### Plots

- None required. (Tables are the subject; Chapter 12 and 13 already
  plot.)

### Animation (manim)

- None.

### Callouts (§3, at most ~3 per screen)

| Section | Type | Content |
|:-------:|:-----|:--------|
| 1 | Learning goals | the five goals above |
| 1 | Key idea | Every time you read a table, check what the reader did: types, key column, missing values. |
| 2 | Misconception | `csv-is-csv` (revisited: harmless to readers, harmful to shell tools) |
| 3 | Misconception | `spreadsheet-is-harmless` |
| 4 | Misconception | `reader-keeps-text` |
| 4 | Background | pandas 3 text (`str`) and the Arrow backend, named only (Chapter 18) |
| 6 | Misconception | `join-keeps-rows` |
| 6 | Pitfall | Missing keys and repeated keys are separate failures: check coverage (anti-joins or the indicator) and uniqueness, state the relationship, then count rows. |
| 7 | Misconception | `blank-means-zero` |
| 9 | Pitfall | Trust an output only from a run that printed its summary line; a failed run exits nonzero and leaves the last good output in place. |

### Self-checks and exercises (§4)

- **Self-checks** (one per concept section, answer folded):
  - §2: Why does `cut -d, -f2` give the wrong field on
    `WT_REP1,"wild type, rep 1",50000`? (The comma inside quotes; `cut`
    knows nothing about quoting.)
  - §3: A collaborator sends `samples.xlsx`. What do you do before
    reading it? (Keep the original read-only; import ID columns as
    text or export to CSV; check IDs and dates, knowing that text
    import cannot undo a conversion already stored in the workbook.)
  - §4: pandas reads `count` as `str`. What do you look for? (A
    non-number such as `<5` or `1,234`; find it with
    `pd.to_numeric(…, errors="coerce")` and count the **new** NaN.)
  - §4: In R, readr reads `WT_REP1 ` as `WT_REP1`. Is that good?
    (Convenient, but a silent change; base R and pandas would keep the
    space, so a table that works in R can fail to join in Python.)
  - §4: A sample is really called `NA`. You read the ID column as
    text. Is it safe? (No: both readers still turn `NA` into missing
    unless you set the missing tokens too.)
  - §5: Is `count_samples.tsv` tidy? Which column is not, and what
    does splitting it change? (`runs`, and `geo_samples` beside it:
    two values in one cell; split them together, 5 rows become 7.)
  - §6: A table of 4 runs joined to a sample table gives 6 rows. Two
    causes? (A duplicated key in the other table, or joining on a
    column that is not unique on either side.)
  - §6: A left join with `relationship = "one-to-one", unmatched =
    "error"` ran without error. Does every left row have a partner?
    (No: in a left join `unmatched` checks only the right table; use
    an anti-join or an inner join with `unmatched = "error"`.)
  - §6: `match()` returns an `NA`. What does it tell you? (A count
    column has no metadata row; fix that before ordering.)
  - §7: After a left join, three runs have `NaN` reads. Replace with
    0? (No: they were not counted; 0 would claim they were.)
  - §8: You write a table with pandas' defaults and read it with
    `awk`. How does a missing value look? (An empty field between two
    tabs.)
  - §9: The R script stops with "3 runs have no read counts". What
    happened, and what do you run? (Chapter 10's runs were downloaded
    but the counts were not redone; make sure `src/01_count_reads.sh`
    is Chapter 10's version, since Chapter 8's expects two files, then
    `pixi run bash src/01_count_reads.sh`.)
- **Exercises** (core: run, inspect, adapt supplied code; laptop):
  1. **Read it your way.** Read `ch14/ids.csv` (which has only blank
     and `n/a` as missing counts, no `<5`) so that the IDs keep their
     zeros and the sample called `NA`, the count is a whole-number
     column with missing values, and `n/a` counts as missing; print the
     types, the same fixture in both languages. (R `col_types` + `na`,
     pandas `dtype` + `keep_default_na=False` + `na_values`.) Then
     `ch14/counts_lt5.csv`: detect the bad value, decide what it means,
     and only then assert the integer type.
  2. **Tidy the count metadata.** Split `count_samples.tsv` to one row
     per run (keeping run and GEO sample paired) and join it to the
     upstream sample sheet's run list (runs extracted from
     `fastq_1`). Every run must match; report the row counts before and
     after. (*Checked (Codex):* 7 run–GEO pairs, 7 one-to-one matches.)
  3. **Predict, then join.** Given the key sets of two small supplied
     tables (one key missing from the right, one key repeated in the
     right; the same tables as `fig-join-types`), write down the
     expected output keys and row count for an inner and a left join,
     then run both and compare **keys**, not just counts: the left
     join's row count equals the input's even though a row is missing
     a partner and another is doubled. Then on the project: join
     `deseq2_results.tsv` to `gene_counts.tsv` by `gene_id` with a
     one-to-one check (*checked*: 124 rows, 12 columns) and count the
     genes with `padj` `NA` whose counts are all zero (*checked*: 17
     of 18).
  4. **Find the problems.** A supplied `ch14/samples_messy.csv` (made
     by `printf`, with CRLF, a trailing space, a case variant, an exact
     duplicate, a conflicting duplicate, and a `<5`): run
     `tbl-table-checks`, write in `NOTEBOOK.md` each problem and what
     you would do (drop, fix and record, or ask).
  5. **(Optional) Run the other script.** Readers who did both Chapter
     12 and Chapter 13: run both scripts and confirm the MD5s match
     (required in the catch-up test, optional for readers).
  6. **(Optional) Spreadsheet test.** Open `ch14/genes.csv` in a
     spreadsheet program, save it, and `diff` it with the original;
     note the program, version, how you opened it, and your locale.

## Examples and data

- **Toy examples:** `quoted.csv` (BOM, CRLF, quoted comma, trailing
  space); `ids.csv` (leading zeros, trailing space, an ID `NA`, an
  empty ID, `WT-REP1` header, blank and `n/a` counts);
  `counts_lt5.csv` (the `<5` case on its own); the two four-row join
  tables; `ch14/breaks/` (§9: a good one-run input set and copies
  with one error each, the same for every reader); a one-row read
  count table (§7); a three-value mean (§7); `genes.csv` (a short gene
  symbol list for the optional spreadsheet test; symbols only, no
  human data); `samples_messy.csv` (exercise 4).
- **Running dataset:** project tables only (input table above):
  `data/meta/reads.tsv`, `samples.tsv` (1 or 4 runs),
  `samplesheet_upstream.csv` (7 rows), `results/read_counts.tsv` (2 or
  8 rows), `data/counts/gene_counts.tsv` (124 × 6),
  `deseq2_results.tsv` (124 × 7, 18 `padj` `NA`),
  `data/meta/count_samples.tsv` (5 rows; 7 after splitting `runs`); all
  *checked*. Chapter 5's `practice/share/meta/` tables.
- **New results:** `results/run_table.tsv` (1 or 4 rows).
- **`data/README.md`:** no new third-party files. If the optional
  spreadsheet test captures program output, nothing new is
  distributed.
- **Book environment:** no change.
- **Where commands run:** laptop throughout. No cluster section: these
  tables are tiny; one sentence that the same scripts run unchanged in
  a job (Chapter 10's pattern, as Chapters 12–13).

## Misconceptions

New entries for `misconceptions.yml`:

- `spreadsheet-is-harmless`: "Opening a CSV in Excel and saving it
  changes nothing." Spreadsheets convert some gene symbols to dates,
  drop leading zeros, and round long numbers on open, and saving
  writes the converted values. Probe: "A gene list goes through Excel
  and back; `SEPT2` is now `2-Sep`. Can you recover it from the file?"
  (Not reliably, and reading the cell as text does not undo it; keep
  the original read-only and import ID columns as text.) [§3 callout]
- `reader-keeps-text`: "A table reader gives me exactly what is in the
  file." Readers guess types and apply defaults: leading zeros lost,
  spaces trimmed, `n/a` or a sample called `NA` turned missing, names
  changed, and the defaults differ between readr, base R, and pandas. Probe: "readr and
  pandas read the same CSV; one join works in R and fails in Python.
  One likely cause?" (readr trimmed a trailing space; pandas kept it.)
  [§4 callout]
- `join-keeps-rows`: "A join gives back as many rows as my table had."
  A duplicated key multiplies rows, and an inner join drops unmatched
  ones, both silently in pandas; and the two can cancel, so an
  unchanged row count proves nothing. Probe: "4 runs joined to a sample
  table give 6 rows. What do you check?" (Duplicates of the key on
  both sides; join by the unique key, or state the relationship; and
  separately, anti-joins for keys without a partner.)
  [§6 callout]
- `blank-means-zero`: "An empty cell, `NA`, or `NaN` in a count column
  is a zero." Missing means not measured, not computed, or no
  matching record found; zero means counted and none assigned under
  the tool's rules. Replace with 0 only when the tool's
  documentation says absent rows are zeros. Probe: §7 self-check.
  [§7 callout]

Revisited (add `14-tabular-data` to their `chapters:`):
`membership-means-matched` (§6e, already listed), `csv-is-csv` (§2,
already listed), `uniq-finds-all-duplicates` (§4),
`no-error-means-correct` (§4: read without error, changed anyway; §6:
a left join with `unmatched = "error"` that passed with three `NA`
rows),
`filter-drops-na` (§7: NA in conditions after a join),
`nan-equals-nan` (§7), `docs-match-my-version` (§6: dplyr's
`unmatched` arrived in 1.1.0 and `relationship` in 1.1.1, which also
deprecated 1.1.0's `multiple = "error"`; older answers online lack
them; *checked* in the installed dplyr's NEWS).

## Links to other chapters and books

- **Builds on:** Chapters 3, 5, 6, 7, 8, 10 (as listed above); 12 or 13
  (one is enough).
- **Leads to:** 15 (chromosome names as a key spelled two ways), 16–17
  (tab-separated field formats; GTF attributes), 18 (binary table
  formats, Arrow, pandas vs Polars), 19 (the same joins in SQL; DuckDB
  reading these TSVs), 20 (metadata from ENA/GEO as tables), 26
  (nf-core sample sheets and their schema check), 36 (encodings).
- **Other books:** Transcriptomics (count matrix + sample table into
  DESeq2; tximport); Statistics for Omics (tidy data for models).

## Official links to include

- RFC 4180 (CSV), rfc-editor.org; ISO 8601 named for dates (no link
  needed beyond a standard reference, or iso.org's page).
- readr (readr.tidyverse.org: `read_delim`, column types,
  `problems()`), dplyr (dplyr.tidyverse.org: mutating joins, filtering
  joins, `relationship`, `unmatched`, `na_matches`), tidyr
  (tidyr.tidyverse.org: `pivot_longer`, `pivot_wider`,
  `separate_longer_delim`), base R `read.table` help (r-project.org
  manual).
- pandas User Guide (pandas.pydata.org): IO tools (CSV: `dtype`,
  `na_values`, `keep_default_na`, compression), `pandas.merge`
  reference (`validate`, `indicator`, `sort` and order), reshaping
  (`melt`, `pivot`, `explode`), nullable integer data type.
- HGNC FAQ (hgnc.genenames.org/help/faq/) on symbols affected by
  spreadsheets (page from the Codex review; confirm the anchor).
- Microsoft Support, Excel *Advanced options* (automatic data
  conversion settings).
- readxl "Cell and column types" article (readxl.tidyverse.org), for
  the reference paragraph in §3.
- VS Code docs: indentation / *Insert Spaces* setting
  (code.visualstudio.com).

## Further reading (candidates)

Final list 3–6 annotated picks. DOIs below verified with scite on
2026-12-09 (all found, no editorial notices); fetch BibTeX from the DOI
before adding (STYLE-GUIDE §9).

- Broman & Woo 2018, "Data organization in spreadsheets", *The
  American Statistician*, doi:10.1080/00031305.2017.1375989 — the
  rules in §3, short and practical (moved here from Chapter 3).
- Wickham 2014, "Tidy data", *Journal of Statistical Software*,
  doi:10.18637/jss.v059.i10 — the source of §5's definition.
- Ziemann, Eren & El-Osta 2016, "Gene name errors are widespread in
  the scientific literature", *Genome Biology*,
  doi:10.1186/s13059-016-1044-7 — the measured scale of the date
  problem (704 of 3,597 papers, 19.6%, 18 journals).
- Abeysooriya et al. 2021, "Gene name errors: Lessons not learned",
  *PLOS Computational Biology*, doi:10.1371/journal.pcbi.1008984 —
  a wider scan with a better detector (30.9%, 3,436 of 11,117);
  not directly comparable with Ziemann's figure.
- Bruford et al. 2020, "Guidelines for human gene nomenclature",
  *Nature Genetics*, doi:10.1038/s41588-020-0669-3 — cited beside the
  `SEPTIN2` renaming, not necessarily further reading.
- Official guides as picks: R for Data Science (2e), the chapters on
  data tidying and joins (r4ds.hadley.nz, by the tidyverse authors);
  pandas User Guide, "Merge, join, concatenate and compare".

## Checks to capture

Done since the first draft (moved into the text as *checked* or
*checked (Codex)*): `cut` output on `quoted.csv`; the 194 sum; base R
on `null`, `n/a`, `<5`; `melt` (620) and the round trip back; paired
splitting (7); the `practice/share` folders; exercise 2 (7 = 7) and
3 (124 × 12; 17 of 18); gzip in both writers; the readr round trip;
the paper figures (scite full text); the catch-up's 8-row table in a
fresh home; the left-join `unmatched` gap, NA-key matching, the
pandas `.loc` KeyError, `read_tsv` trimming, `NA` as an ID.

Still to do (laptop unless said):

1. `cat -A ch14/quoted.csv` exact output for the figure.
2. The two supplied scripts, once written: summary line in both
   states (1 and 4 runs); the mixed-state message, with recovery tried
   from **both** the Chapter 8 and Chapter 10 versions of
   `src/01_count_reads.sh`; byte-identical outputs (MD5 per state);
   each breakage fixture (missing run, trailing space, duplicated key,
   missing mate, invalid count, wrong-run path): nonzero exit, the
   intended message, the previous output unchanged.
3. `pd.pivot` and `pivot_wider` messages on a duplicated run–mate
   pair; readr `problems()` row/column and pandas' `position` on
   `counts_lt5.csv`; the "new missing" count (1) on the new fixtures.
4. dplyr's and pandas' documented order wording, quoted from the
   installed versions' docs.
5. Spreadsheet test (optional extension): Excel and/or Numbers on the
   Mac, LibreOffice if available: what `SEPT2`, `MARCH1`, `00123`,
   `2310009E13`, `1-2` become after open and save; program version,
   import route, conversion settings, locale.
6. VS Code: does *Insert Spaces* apply to `.tsv` files, and does
   typing Tab insert a tab there? (Nice to know; the fixtures no
   longer depend on it.)
7. The HGNC FAQ anchor and the Microsoft options page, before linking.

## Austin's notes

-

## Open questions

All decided by Austin on 2026-12-10, each as recommended:

1. **Script:** two, `src/06_run_table.R` and `src/06_run_table.py`,
   byte-identical output (*decided*).
2. **`.xlsx`:** reference only; no new packages (*decided*).
3. **Tabsets:** an R | Python tabset on every code step (*decided*).
4. **Code tier:** captured output for both languages from
   `scripts/ch14_values.{R,py}` (*decided*).
5. **Missing marker:** `NA`, written explicitly; scripts reject a
   literal `NA` ID (*decided*).
6. **Excel:** cited papers in the text, plus Austin's captured test as
   an optional exercise (*decided*).
7. **Missing vs zero placement** (Codex review): its own §7 after
   joins, opening with §6's left-join result (*decided*).

No open questions remain; next step is updating `PLAN_CHAPTERS.md`
and `misconceptions.yml` and drafting.

## Drafting (2026-12-10)

Drafted as `chapters/14-tabular-data.qmd`, with
`setup/snapshots/ch14/src/06_run_table.{R,py}` (two `block` rows in
`snapshots/index.tsv`), `LAST_KNOWN` 15, `tests/catchup/ch15.sh` (in
CI), `tests/catchup/ch14.sh`'s first command replaced (shape of
`samples.tsv` asserted in both languages), Chapter 2's row 15, four
SVGs (`delimited-anatomy`, `tidy-shapes`, `join-types` stepped,
`align-by-key`), and five references (BibTeX from the DOI). Every
output is captured by `scripts/ch14_values.py` (and `.R`), run on the
Intel Mac.

**Checks to capture, now done:** 1 (`cat -A` of `quoted.csv`); 2 (both
scripts: summary line in both states, MD5 `b42d6732…` four runs and
`e7aa4f27…` one run from both languages, the mixed-state message, the
recovery from Chapter 8's script (fails, keeps the 3-line table) and
Chapter 10's (9 lines, then the run table builds), and all six breakage
sets: exit 1, message, output unchanged); 3 (pivot messages, readr
`problems()` row 3 col 2 and pandas position 1 on `counts_lt5.csv`, new
missing = 1); 4 (dplyr "as much as possible", pandas "preserve the
order of the left keys", from the installed docs). 5 (spreadsheet test, run by Austin on
2026-12-10: Excel for Mac 16.114.1, Microsoft 365, `en_US`, default
settings). Opening the CSV shows a dialog listing three default
conversions with **Convert** / **Don't Convert**. Convert, by
double-click and by Data > From Text: `SEPT2` → `2-Sep`, `MARCH1` →
`1-Mar`, `00123` → `123`, `2310009E13` → `2.31E+19`, `1-2` → `2-Jan`.
Don't Convert: the first four kept, `1-2` still → `2-Jan`. Every Save
As CSV UTF-8 added a BOM, CRLF endings, and no final newline. Settings:
Excel > Preferences > Edit > Automatic Data Conversion (one master
switch, four options, "notify me" for CSV). Now `tbl-excel-test` in §3
and exercise 6's answer; the settings are named by menu path, so the
Microsoft page is no longer needed. Import route rechecked the same day
(screenshots): Data > From Text opens the Text Import Wizard (step 1
Delimited, file origin Macintosh; step 2 guessed **Tab** for the `.csv`;
step 3 column format **General**, date order MDY), then Import Data
(existing sheet, `$A$1`); **no conversion dialog**, and General
converted all five, saved bytes identical to Convert. With step 3 set
to **Text**, all five values kept (`1-2` too); BOM and CRLF still added.
`tbl-excel-test` now has four columns. 6 (VS Code, checked by Austin 2026-12-10: VS Code 1.143.1 on
the Mac, defaults): a new `.tsv` opens as Plain Text with "Spaces: 4";
typing a, Tab, b, Tab, c saved `a   b   c` (`cat -A`, no `^I`);
`data/meta/samples.tsv` also opens with "Spaces: 4". Fix checked the same
day: click "Spaces: 4", *Indent Using Tabs*, then pick a size (4) in
the second list (skipping that step left it unchanged); status bar
"Tab Size: 4", and the same typing saved `a^Ib^Ic$`. Now in the
pitfall. HGNC FAQ checked by Austin (screenshot): question "Excel is
corrupting some of my gene symbols…" under *Download problems*, no
anchor; it says the decision to rename was taken in **2019** (the draft
had said 2020; now "decided in 2019 … announced in its 2020
guidelines"), that old symbols remain in the previous-symbol field, and
it links an import video. ISO 8601 page
(iso.org/iso-8601-date-and-time-format.html) refuses scripted checks
but loads in a browser (Austin, screenshot: "ISO 8601 — Date and time
format"), so it is now linked. **Nothing left open.**

**Where the draft differs from the plan:**

- Both scripts stop through one `fail()` that prints `run_table: …` to
  standard error, so the R and Python messages are identical (the
  catch-up test checks the same strings in both). They are about 110
  and 125 lines, not 80.
- The R script reads every column as text (`replicate` too) and checks
  `replicate` and `num_seqs` with a whole-number pattern, as Python
  does; `problems()` still stops on ragged rows. Counts are written with
  `sprintf("%.0f")`, because readr writes some whole doubles as `1e5`.
  The forbidden characters include `"` (so no writer ever quotes), and
  pandas writes with `lineterminator="\n"`.
- The toy `conditions` table has five rows, and the misspelled
  `WT_rep2` is the one run without a partner. The inner join then has
  4 rows from 4 runs (one dropped, one doubled), so the cancelling
  example is the **inner** join; exercise 3 says so (the plan said the
  left join, which gives 5).
- Readers break a **copy** of the script (`ch14/run_table_break.*`) by
  editing its settings block, so the real script never points at
  practice files. Sets are `good`, `a_typo`, `b_space`, `c_dup` (the
  test adds `d_mate`, `e_count`, `f_path`).
- §1 shows only the header line of each table (`head -n 1`): the
  upstream sheet's data lines are long URLs.
- Figures: the theme has no accent class for SVGs, so key columns are
  outlined and bold, with a legend.

## After the Codex review of the draft (2026-12-10)

Review: `reviews/chapter_14_codex_review.md` (revision `88b8d17`).
Its claims were tested before changing anything (book environment:
`as.integer("2.7")` is 2; dplyr's one-to-one check passes left keys
`a, z, z` against `a`; dplyr's NEWS puts `relationship` in 1.1.1;
pandas 3.1 has `how="left_anti"`; plain `awk` and `IFS=$'\t' read`
drop the empty field of `x<TAB><TAB>7`). All six findings held.

- **Scripts (findings 1–3):** both now check the file before parsing
  (at least one data row, no quote character, no repeated column name,
  every line with the header's field count); `replicate` up to 9
  digits and `num_seqs` up to 15 (exact in R), with the bad value in
  the message; a temporary file named with the process number, and a
  failed rename deletes it and stops (`could not replace …`). The
  per-value tab/line-break/quote check went: a quote ban plus the field
  count cover it. Outcome-check commands chained with `&&`. Snapshots
  regenerated; output MD5s unchanged.
- **Tests:** `tests/catchup/ch15.sh` and `scripts/ch14_values.py` add
  `g_ragged`, `h_header`, `i_empty`, `j_quote`, `k_big`, and an
  output that is a directory (no `.tmp` left); same messages in R and
  Python. Fixtures copy files into each set, so rerunning the block
  resets them (checked).
- **Prose (findings 4–6 and the teaching list):** dplyr vs pandas
  one-to-one checks told apart; `left_anti` in the join table, keys
  named in its calls; version sentence fixed; the BOM is not in
  `cut -f3`'s output; empty fields with `awk -F '\t'`, plain `awk`,
  `read`, and `cut -f2`; the gzip round trip states the `NA` marker
  in both writers and readers; coercion finds unparseable values only
  (`"2.7"`); missing counts are "absent from the right-hand table",
  not "never counted" (also in `misconceptions.yml`); both
  `count_samples.tsv` pairs named, with a prediction first; defaults
  table captioned as observations; NA-safe whitespace check; git
  commands in language tabs; `float64` question, exercise 4 (naming
  rule, `trim_ws = FALSE`), "Both FASTQ paths", patch versions
  16.114.1 and 1.143.1; `**Reality.**` lead-ins; "Every R or Python
  step" in the introduction.
- **Not taken:** the end-of-chapter code table stays (a one-page recap
  is the book's pattern); the final `(run, sample)` join stays as the
  one-call dplyr recipe (an inner join with `unmatched = "error"` does
  catch a run under two labels; the chapter already teaches the
  join-by-`run`-then-compare route, and the capstone uses it); the
  alignment demo keeps printing its checks rather than stopping (it is
  interactive exploration; the text says the checks come first); no
  extra toy left join for one-run readers (the text already tells them
  to read the four-run output); the Before-you-start packages line
  stays (one book environment holds both languages).
