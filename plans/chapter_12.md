---
title: "Chapter 12 — R essentials"
subtitle: "Chapter plan · core · draft"
date: 2026-11-24
---

**Part:** III — Languages · **Label:** core · **Status:** chapter drafted 2026-12-09 (*Draft* below); plan
2026-11-24, revised the same day after `chapter_12_codex_review.md`
(what changed and why: *Review response* at the end), then after
Austin's decisions the same day (*Decisions*; the main change is
**tidyverse first** for tables, base R for the count matrix). Not yet checked
on a cluster or inside the book's pixi environment. Outputs marked
*checked (laptop R 4.5.3)* were run on 2026-11-24 with the Mac's own R
4.5.3 and DESeq2 1.50.2, **not** the book environment (R 4.4 in
`setup/pixi.toml`). They are base-R messages that rarely change
between versions, but every console block is recaptured with `pixi run`
at drafting (*Checks to capture*). Upstream files were downloaded from
the pinned `testdata-url` the same day. Anything not checked is marked
*to check*.

## From `PLAN_CHAPTERS.md`

- Running R scripts vs interactive work
- Objects and assignment; calling a function, changing a named argument,
  saving the result
- Types: strings, numbers, logicals, missing values (`NA`)
  - Integer vs double: counts are whole numbers; DESeq2 stops with "some
    values in assay are not integers" if given decimal (estimated) counts
  - Logicals come from conditions (`padj < 0.05`) and select rows
  - Floating-point surprise: `0.1 + 0.2 == 0.3` is `FALSE`; compare
    decimals with `isTRUE(all.equal(x, y))`, never `==` (why: Chapter 36)
- Vectors, lists, matrices, data frames
- Selecting rows/columns; filtering with a condition; checking dimensions
  and sample names
- Packages: CRAN and Bioconductor; reading a vignette
- Base R vs tidyverse
- Running a supplied script: adjust paths, filenames, documented settings
- Reading an error; restart and run from a clean session
- Reading files and making a quick plot; rendering one small Quarto report

**Proposed additions** (small; inside existing topics, no new chapter),
each keeping a promise an earlier chapter made (*What this chapter
builds on*) or needed to read the chapter's own examples:

- Setting up R in VS Code (R extension, `languageserver`), promised by
  Chapter 2 (§2).
- Column and row sums (`colSums()`, `rowSums()`): the step from a
  selected table to a useful answer, and what the supplied script
  computes (§5).
- `NA` inside a condition: `filter()` drops rows whose condition is
  `NA`, while base R's `res[res$padj < 0.05, ]` brings back all-`NA`
  rows; readers meet both (§5).
- `pkg::fun()` and what `library()` does and does not do (§6).
- R and cores, briefly: ordinary R code runs on one core; packages have
  their own options; on a cluster the job's allocation, not
  `parallel::detectCores()`, says what is yours (§10). Chapter 1's
  `tbl-language-threads` says this chapter "shows how".
- Running an R script as a SLURM job (§10, optional): Chapter 10's
  leads-to.
- `sessionInfo()` and a minimal example, promised by Chapter 4 (§8).

**Wording change to one outline bullet:** "compare decimals with
`isTRUE(all.equal(x, y))`, never `==`" becomes "computed decimals
often need a tolerance; `==` is right for IDs, logicals, and whole
counts" (*Review response* 7). `PLAN_CHAPTERS.md` is updated to match
once this plan is agreed (same practice as Chapter 10).

## What this chapter builds on

Promises earlier chapters made, each kept here (forward links in the
written text):

- **Chapter 1:** `tbl-language-threads` ("R: one core … `data.table`,
  `parallel`, multi-threaded BLAS"; "@sec-r-essentials and
  @sec-python-essentials show how"); the self-check "Running DESeq2 …
  on this book's small yeast count matrix" → laptop; `tbl-data-sizes`
  row "Count matrix … 2.8 kB (124 genes × 5 samples)", made by
  `scripts/ch01_file_sizes.R`. This chapter hands readers that matrix.
- **Chapter 2:** the book environment has `r-base` 4.4 and the `check`
  task prints `Rscript (R) version 4.4.3`; `tbl-vscode-extensions` row
  "R · REditorSupport · needs the `languageserver` R package · remote
  side · @sec-r-essentials"; "setting up Python and R inside VS Code
  waits for @sec-r-essentials"; `tbl-editors` rows RStudio, Positron
  ("this table only"), Quarto ("@sec-r-essentials (one small
  report)").
- **Chapter 3:** project layout (`data/meta/`, `results/`, `src/`,
  `logs/`, `NOTEBOOK.md`); `data/meta/samples.tsv` (one row per **run**
  in the project: `sample`, `run`, `geo_sample`, `condition`,
  `replicate`); the fixture's sample labels are a test grouping, not
  biology; "Quarto (@sec-r-essentials) uses the same marks" (Markdown
  box); `relative-to-script`.
- **Chapter 4:** `tbl-help-sources` row "R's `?` · `?read.csv`
  (@sec-r-essentials)"; the reading-errors exercise with `pixi run
  Rscript -e 'read.csv("data/meta/samples.csv")'` (`cannot open the
  connection`, `Calls:`, `Execution halted`);
  `as.integer(c("12","7","n/a"))` → `NAs introduced by coercion`; "R's
  `could not find function` … come with @sec-r-essentials"; `pixi run
  Rscript -e 'sessionInfo()'`; `reprex` ("@sec-r-essentials");
  misconceptions `no-error-means-correct`, `last-line-is-the-error`,
  `docs-match-my-version`, `ai-code-is-tested`.
- **Chapter 6:** regexes in R, `grepl("^SRR[0-9]+", x)`, and `"\\."`
  inside an R string; streams (stdout vs stderr); "a one-liner that
  grows past one line belongs … in R or Python"; `awk` sums.
- **Chapter 7:** `#!/usr/bin/env Rscript` ("R and Python scripts
  follow the same pattern"); `PATH` and `type -a` to see which R runs.
- **Chapter 8:** "Bash arithmetic is integers only … Anything with
  decimals belongs in R or Python"; "When a script's arguments get
  complicated … R or Python"; supplied numbered scripts
  (`src/01_count_reads.sh`, `src/02_gtf_summary.sh`, exercise 4's
  `src/03_transcript_biotypes.sh`); outputs written through a `.tmp`
  name; the git routine for saved scripts.
- **Chapter 10:** its plan's "Leads to: Chapters 12–13 (R and Python
  scripts submitted the same way)" (`chapter_10.md`, not the chapter
  text); `jobs/01_count_reads.sbatch` as the model
  (submit from the project folder, `mkdir -p logs`, `--account` line,
  test inside an interactive job first); `cpus-sets-threads`;
  `free` shows the whole node while the allocation says what is yours
  (`nproc` showed the allocation on Nova and Ceres, and may show the
  node on other sites); the real-world note that 2 GB of R packages (67,000 files) in home were
  slow to move.

**Boundaries.** Chapter 11 (overview) says why R and Python both exist;
this chapter only uses R. Chapter 13 teaches Python on its own files
(*Parallel with Chapter 13*). Chapter 14 owns tabular-data pitfalls in
depth (column types, joins and aligning tables, spreadsheet damage);
here only reading a table, checking it, and why membership is not
alignment. Chapter 23 owns environments (renv, rv, pixi in depth); here
only "the book's R and its packages come from pixi". Chapter 34 owns
writing functions, `optparse`, debuggers, and tests; here readers
**call** functions and **adapt** a supplied script. Chapter 35 owns
parallel R; Chapter 36 owns why floating point and integer limits
behave as they do. The Transcriptomics book owns DESeq2 and tximport as
an analysis: here DESeq2 appears only as an error message to read and a
vignette to find. No loops, no function writing, no statistics.

## Outcome and check

- **Outcome:** readers can run R in the console (in VS Code) and as a
  script (`Rscript`); read a count table and its metadata; check shape,
  types, and labels; select and filter rows, including when values are
  missing; compute per-sample summaries and write them to a file; load
  and look up a package; run and adapt a supplied script, read its
  errors, and confirm it runs in a fresh R; make a quick ggplot2 plot;
  and render one small Quarto report from the script's results.
- **Check (laptop, no cluster needed):** from the project folder, run
  the supplied script, then render the report, which reads the
  script's output:

  ```bash
  pixi run Rscript --vanilla src/04_count_summary.R
  pixi run quarto render reports/count_summary.qmd
  ```

  Expected (numbers *to capture* from the real matrix at drafting):
  the script prints `read 124 genes x 5 samples`, `counts: numeric,
  finite, non-negative, whole: OK`, `count columns found in
  data/meta/count_samples.tsv: 5 of 5, no duplicates: OK`, and writes
  `results/library_sizes.tsv` (5 rows plus a header: `sample`,
  `total_counts`, `min_count`, `genes_ge_min_count`) and
  `results/library_sizes.png`. `reports/count_summary.html` shows the
  same five rows and the same plot. The check is the numbers, not the
  absence of errors: readers compare one sample's total with `awk`
  from Chapter 6, naming the column (`WT_REP1` is column 2 of
  `gene_counts.tsv`, *to confirm*):

  ```bash
  awk -F'\t' 'NR == 1 {print "column 2 is", $2} NR > 1 {s += $2} END {print s}' data/counts/gene_counts.tsv
  ```

  Two languages, one number. Then the threshold test: change
  `min_count` in the script's settings block, rerun the script,
  re-render, and confirm the report's `genes_ge_min_count` and
  `min_count` columns changed with it.
- **Check (cluster path, optional):** the same script as a batch job
  (`jobs/04_count_summary.sbatch`, Chapter 10's pattern), after copying
  the new tables, metadata, script, and report to the cluster with
  Chapter 9's `rsync`; `sacct` shows `COMPLETED 0:0`, and
  `results/library_sizes.tsv` matches the laptop's (`md5sum`; same
  inputs, same `min_count`, rows in the count table's column order).

## Learning goals (draft of the opening callout)

By the end of this chapter you should be able to:

1. Run R code in the console and as a script with `Rscript`, and say
   which one holds your analysis.
2. Call a function, change a named argument, and save the result as an
   object.
3. Check a table's shape, types, and labels, and explain why a count
   table must hold whole numbers for DESeq2's usual input route and why
   computed decimals are compared with a tolerance.
4. Select and filter rows without letting missing values slip through,
   and compute per-sample totals.
5. Load and look up a package, run and adapt a supplied script, read
   an R error, show that the script runs in a fresh R, and render a
   short report from its results.

## Sections

Same pattern as Chapters 1–10: each section opens with something
readers run, then names the idea. Practice uses the book project
(`~/bioinf-computing`) and the practice folder `~/bioinf-computing/ch12`
(inside the book folder, left out of git and rsync;
`plans/book_folder_setup.md`). New in the project: `data/counts/` (the
supplied count table and results table, read-only like `data/raw/`,
with `checksums.md5`), `data/meta/count_samples.tsv` (fixture metadata
for the count columns), `src/04_count_summary.R`, `reports/`, and a
small `_quarto.yml` for the reader's project (§9). Everything runs on
the **laptop**; §10 adds the optional cluster route. Readers need only
Chapter 3's project (with or without Chapter 10's extra runs): nothing
here depends on which FASTQ files are present.

**Before you start (callout) and the catch-up script**
(`plans/_chapter_template.md`; checklist in `setup/README.md`,
*Adding a chapter*). Updated 2026-12-08 to the form Chapter 11 uses:

- **Know:** the project layout and the sample sheet
  (`@sec-organizing-projects-layout`, `@sec-organizing-projects-metadata`),
  reading an error message (`@sec-getting-help-errors`), the shebang
  line (`@sec-linux-system-scripts`), Chapter 8's numbered scripts and
  saving them with git (`@sec-shell-scripts-pipeline`,
  `@sec-shell-scripts-git`), and where R fits
  (`@sec-language-landscape-r-python`). §10's optional cluster route
  also links `@sec-hpc-slurm-first-job` and
  `@sec-working-remotely-transfer`.
- **Have:** on the laptop, the book folder as Chapter 11 leaves it:
  the book environment (Chapter 2; its tagged release already holds
  this chapter's R packages, *Decisions* 1), Chapter 3's project
  folders and `data/meta/samples.tsv`, `samplesheet_upstream.csv`, and
  Chapter 8's scripts in a git repository. No FASTQ file is needed
  (any of Chapter 10's states will do). The callout ends "Skipped
  ahead? On the laptop: `bash ~/bioinf-computing-setup.sh 12`
  (@sec-book-setup-skipping)".
- **Adds to the project** (the files listed above), so drafting
  includes:
  - **Snapshot** `setup/snapshots/ch12/`: `data/counts/gene_counts.tsv`,
    `deseq2_results.tsv`, `checksums.md5`, `data/meta/count_samples.tsv`,
    `src/04_count_summary.R`, `reports/count_summary.qmd`, the
    project's `_quarto.yml`, `jobs/04_count_summary.sbatch` (with
    the `--account=<project>` line the script already handles), and
    the project's `.gitignore`: Chapter 8's lines plus `*.bak`
    (*Decisions 2026-12-09* 3) and `.quarto/`, which `quarto render`
    makes at the project root (check at drafting whether the report's
    `reports/*_files/` belongs there too). Rows in
    `snapshots/index.tsv`: `block` for the files shown in the chapter
    (`.gitignore` included, so the chapter shows its new lines), `md5`
    for the three downloaded files (`gene_counts.tsv`,
    `deseq2_results.tsv`, `count_samples.tsv`; the chapter prints
    their checksums). The script copies them from the snapshot,
    not from `bookdata-url` (*Decisions 2026-12-09* 1). `countFile.tsv`
    stays in the practice folder `ch12/` and no later chapter needs
    it, so no manifest row.
  - **Script:** `LAST_KNOWN` raised to 13; a `[ "$STATE" -ge 13 ]` step
    makes `data/counts/` read-only (a copy cannot do that); `reports`
    and `_quarto.yml` join `first_commit()`'s file list for
    `STATE` ≥ 13. Results (`results/library_sizes.*`) are not made
    (*Decisions 2026-12-09* 2).
  - **Environment:** the R packages go into `setup/pixi.toml` and
    `pixi.lock` (*Decisions* 1). That is not a snapshot: the script
    compares the reader's pair with the book's current one. A pair
    that matches an older book version is replaced, with a backup
    (*Decisions 2026-12-09* 3); this is the first chapter that
    changes the pair, so the change to the script lands with it.
  - **Test:** `tests/catchup/ch13.sh` checks that state: `library()`
    for each R package, the checksums of `data/counts/`, `pixi run
    Rscript --vanilla src/04_count_summary.R` printing `read 124 genes
    x 5 samples`, and Chapter 13's first command that needs only
    today's environment (`pixi run python --version`). `import
    pandas` belongs in `ch14.sh`: pandas joins the environment with
    Chapter 13. Add 13 to CI's chapter list in
    `.github/workflows/catchup.yml`.
  - **Chapter 2:** a row in `tbl-setup-by-chapter`: "| 13 |
    @sec-r-essentials's count tables, sample metadata, script, report,
    and job script |".
  - **Done when** `make check` and `HOME=$(mktemp -d) bash
    tests/catchup/run.sh 13` pass.

**One product.** The chapter builds toward one result: a checked
summary table, a plot, and a short report, all made from saved code.
Sections 1–9 are the path to it, in order; §10 is for later.

**Minimum route.** §1 → §3 → §4 → §5 → §6 → §7 → §8 → §9 (all needed
for the chapter check). §2 (VS Code setup) can wait if the terminal
route works; §10 (styles, cluster, cores) is recognition material.
Large reference tables (`tbl-r-operators`, `tbl-r-help`,
`tbl-r-errors`, `tbl-base-vs-tidy`) sit where they belong but are
marked "for reference"; readers need not learn every row first.

Visual items in brackets are specified under *Visuals and teaching
aids*.

1. **What this chapter does; the console and a first script.**
   Learning-goals callout. *Start hands-on (laptop, project folder):*
   `pixi run R` opens the R console. Type `1 + 1`, `sqrt(16)`,
   `R.version.string`. *Name what you see, at once:* `>` is R's prompt;
   `[1]` is the position of the first value on that output line (long
   outputs show `[13]` etc. at the start of later lines); `+` at the
   start of a line means R is waiting for the rest of an expression,
   usually a missing `)` or `"`: press {{< kbd Esc >}} in VS Code's R
   terminal or {{< kbd Ctrl-C >}} in a plain terminal to cancel (*to
   check* both). `#` starts a comment; text goes in quotes
   (`"WT_REP1"`). Leave with `q()` and answer `n` to "Save workspace
   image?" (why: §8). Then the same R from the shell, one line: `pixi
   run Rscript -e 'sqrt(16)'` → `[1] 4`. Then a three-line script saved
   as `~/bioinf-computing/ch12/hello.R`:

   ```r
   x <- sqrt(16)      # assignment: stores the value, prints nothing
   x                  # a bare value at top level: printed
   cat("x is", x, "\n")
   ```

   `pixi run Rscript ~/bioinf-computing/ch12/hello.R` prints `[1] 4`
   and `x is 4` (*checked (laptop R 4.5.3)*: `Rscript` prints visible
   top-level values, like the console; assignment is silent). One
   sentence: `source("file.R")` from inside R does **not** print bare
   values unless told to (`echo = TRUE`), so scripts that should show
   something use `print()` or `cat()`: then the output is the same
   however the script is run. *Then name it:* the **console**
   (interactive: try, look, explore; objects pile up as you go) vs a
   script run with **`Rscript`** (a new R process that reads the file
   top to bottom and exits; it does not inherit your console's objects
   and does not restore a saved workspace). The analysis lives in the
   script; the console is for trying. `type -a R Rscript` inside `pixi
   shell` vs outside (Chapter 7) shows which R runs: a Mac may also
   have CRAN's R in `/usr/local/bin`, a cluster an `R` module
   (`installed-everywhere` revisited). [`fig-r-run-modes`,
   `tbl-r-run-modes`; key idea "the script is the analysis";
   self-check]

2. **The same R in VS Code.** *Start hands-on:* install the R extension
   (Chapter 2's table), open the project folder, create
   `~/bioinf-computing/ch12/try.R`, and send lines to an R terminal with
   {{< kbd Ctrl-Enter >}} ({{< kbd Cmd-Enter >}} on a Mac). *Then make
   it the book's R:* the extension has two separate settings, one for
   the **R terminal** (`r.rterm.*`) and one for **background R**
   (`r.rpath.*`, used by the language server and help); both should
   point at the environment's R, set per workspace (exact recipe for
   macOS and Linux/WSL *to capture*; on Remote-SSH the settings live on
   the remote side). Opening VS Code from a `pixi shell` is not enough
   proof by itself, so readers verify inside the R terminal:
   `R.home()` (a path inside the project's `.pixi/`),
   `R.version.string`, and `find.package("languageserver")` (also
   inside `.pixi/`). Matching version numbers alone do not prove it is
   the same R. The extension already starts its terminal with
   `--no-save --no-restore` by default (from its configuration
   source; *to confirm* in the installed version). Plots: the extension
   can show them in a pane; `r-httpgd` is in the environment
   (*Decisions* 1), so the extension's httpgd viewer is available
   (*to check* that it is picked up by default); scripts save them
   with `ggsave()` (§6) regardless. On a cluster the extension's R runs
   on the **remote side** (Chapter 2): an Open OnDemand VS Code or a
   compute-node session, never R work on a login node. If the
   extension will not cooperate, the plain terminal route from §1
   works for the whole chapter. RStudio and Positron: one comparison
   row in `tbl-r-run-modes`; they find R their own way, so the same
   `R.home()` check applies. [`fig-r-run-modes`; self-check]

3. **Objects, calls, vectors, and basic types.** Compact; each idea run
   first, named second.
   - **Objects and calls.** `n_reads <- 50000`, `n_reads / 4`;
     `round(2.567)`, `round(2.567, digits = 1)`,
     `round(digits = 1, x = 2.567)`; `log(100)`, `log(100, base = 10)`;
     `?round` (Chapter 4's `?`): the **Usage** line `round(x, digits =
     0)` shows each argument and its **default**. Printing vs saving:
     `round(2.567, digits = 1)` prints and is gone; `r <- round(…)`
     keeps it. *Name it:* an **object** is a named value; `<-` assigns
     (`=` inside a call names an argument); names are case-sensitive
     and cannot start with a digit. A **function call** is
     `name(arguments)`; arguments match by **position** or **name**;
     the book names every argument after the first. Functions return a
     value and leave their inputs alone: `x` changes only when you
     write `x <- round(x)`. [`fig-function-call`; tip "name the
     arguments"]
   - **Vectors.** `lib <- c(WT_REP1 = 120, WT_REP2 = 95)` (toy values);
     `lib / 10` (one operation, every element); `length(lib)`,
     `names(lib)`, `lib["WT_REP2"]`, `lib[2]`. **R counts from 1**:
     `lib[1]` is the first element (Chapter 13 contrasts Python's 0).
     `1:3` is `1 2 3`. Recycling: `1:6 + c(10, 20)` → `11 22 13 24 15
     26` with **no** warning; `1:6 + 1:4` warns `longer object length
     is not a multiple of shorter object length` (both *checked*). So
     R does not always warn when lengths differ; a filter needs one
     `TRUE`/`FALSE` per row.
   - **Types.** `class(50000)`, `class(50000L)`, `class("WT_REP1")`,
     `class(TRUE)`, `class(NA)`. An **atomic vector** holds one type,
     so mixing coerces up the ladder logical → integer → double →
     character (`c(1, "a")` is two strings). Chapter 4's
     `as.integer(c("12","7","n/a"))` → `12 7 NA` with `NAs introduced
     by coercion` is that ladder walked down by hand: a warning, not an
     error, and `as.integer(2.9)` is `2` (it truncates, *checked*), so
     `as.integer()` is never a quiet way to "fix" a column
     (`no-error-means-correct` revisited). `is.integer(c(12, 7))` is
     `FALSE` (typed numbers are doubles even when whole);
     `is.integer(7L)` is `TRUE`. For counts, what matters is that the
     values are **whole**, not how they are stored (§4).
     [`fig-r-coercion`, `tbl-r-types`]
   - **Logicals from conditions.** `padj <- c(0.01, 0.2, 0.04)`;
     `padj < 0.05` → `TRUE FALSE TRUE`; `sum(padj < 0.05)` → `2`.
     `&`, `|`, `!` work element by element, which is what filtering
     needs; put each comparison in parentheses when combining
     (`(padj < 0.05) & (lfc > 1)`). `&&` and `||` (one value only)
     appear in `if (…)` lines such as the supplied script's checks;
     readers recognise them, they do not filter with them.
   - **Missing values.** Many operations pass `NA` on: `mean(c(1,
     NA))` → `NA`, `NA == NA` → `NA`, `sum(c(0.01, 0.2, NA) < 0.05)` →
     `NA`, with `na.rm = TRUE` → `1`; but not all: `NA & FALSE` is
     `FALSE`, `NA | TRUE` is `TRUE` (all *checked*), because the answer
     is known whatever the missing value is. `is.na()` is the test.
     `NULL` (nothing) and `NaN` (`0/0`) in one sentence each; missing
     is not zero (Chapter 14).
   - **Floating-point aside.** `0.1 + 0.2 == 0.3` → `FALSE`;
     `sprintf("%.17f", 0.1 + 0.2)` → `"0.30000000000000004"`;
     `isTRUE(all.equal(0.1 + 0.2, 0.3))` → `TRUE` (all *checked*).
     Rule: computed decimals often need a **tolerance**; `==` is right
     for IDs, logicals, and the whole-number counts in this chapter
     (whole numbers are exact in a double up to about 9 × 10¹⁵;
     Chapter 36). `all.equal()` compares two whole objects with a small
     default tolerance and returns a description when they differ (so
     wrap it in `isTRUE()`); it is not a row filter, and its default is
     not automatically the right scientific threshold. R FAQ 7.31 is
     the official short answer. Misconception `float-equals` (shared
     with Chapter 13). [`fig-float-gap`]
   - **Lists and factors (recognition only).** A list describing one
     fixture label: `s <- list(sample = "WT_REP1", runs =
     c("SRR6357070", "SRR6357071"), paired = TRUE)`; `str(s)`. `s["runs"]`
     is still a list; `s[["runs"]]` and `s$runs` are the vector inside
     (most package results are lists underneath). Factors in a short
     aside: categories with fixed **levels** (what model formulas and
     DESeq2's sample table use; the reference level matters in
     Transcriptomics); `read.delim()` no longer makes them by default
     (R ≥ 4.0); the trap `as.numeric(factor(c("10", "5")))` → `1 2`
     (*checked*).
   [`fig-function-call`, `fig-r-coercion`, `fig-float-gap`,
   `tbl-r-types`, `tbl-r-operators` (reference); misconception
   `float-equals`; self-checks]

4. **Read and inspect the count table.** *Start hands-on (project
   folder):* `getwd()` must be the project root (the VS Code R terminal
   starts in the opened folder, *to check*). Then:

   ```r
   library(readr)
   counts <- read_tsv("data/counts/gene_counts.tsv")
   counts
   dim(counts)
   str(counts)            # glimpse(counts) once dplyr is loaded (§5)
   ```

   (values *to capture*: a tibble, 124 rows × 6 columns expected from
   Chapter 1: `gene_id` as text, then `WT_REP1`, `WT_REP2`,
   `RAP1_IAA_30M_REP1`, `RAP1_UNINDUCED_REP1`, `RAP1_UNINDUCED_REP2` as
   numbers). *Then name it:* `read_tsv()` prints a **column
   specification** (`chr (1): gene_id`, `dbl (5): …`; *checked* in
   that form on `countFile.tsv` with readr 2.2.0): read it, it is the
   first check of what the file holds; `show_col_types = FALSE`
   silences it once you have. It returns a **tibble**, a data frame
   that prints only the first rows and shows each column's type
   (`<chr>`, `<dbl>`). Gene IDs stay an ordinary column, `gene_id`.
   readr reads every number as double (`dbl`), even whole counts; that
   is fine, because what matters is that the values are whole (below).
   `read_csv()` for commas (`csv-is-csv` revisited). Paths are relative
   to the **working directory**, not to the script
   (`relative-to-script` revisited): the book always runs R from the
   project root, and scripts never call `setwd()`. Files ending `.gz`
   are read directly (*to check*).
   *Then the matrix form* (base R; what count tools want): a data frame
   is a set of equal-length columns, each its own type; a **matrix** is
   one type throughout, with genes as **row names**:

   ```r
   m <- counts |> tibble::column_to_rownames("gene_id") |> as.matrix()
   dim(m)
   m[1:3, ]
   ```

   `as.matrix()` gives a numeric matrix only when every remaining
   column is numeric: leave one text column in (a `gene_name`, say)
   and the whole matrix is text, so the ID column is moved to row names
   first. Row names are labels, not a column. Base R's
   `read.delim("…", row.names = 1)` gets to the same place in one step
   and is what readers will see in older and Bioconductor code (it
   returns a `data.frame` whose columns are `int` when every value is
   whole and fits; one value above 2,147,483,647 makes it double,
   *checked*; Chapter 36). `tbl-read-functions` (reference).
   *Then check it is a count table*, as supplied lines readers run and
   later meet again in the script:

   ```r
   stopifnot(nrow(counts) > 0, ncol(counts) > 1)
   stopifnot(all(vapply(counts[-1], is.numeric, logical(1))))  # every count column numeric
   stopifnot(!anyNA(m), all(is.finite(m)), all(m >= 0), all(m == round(m)))
   ```

   Why each line (one sentence each): empty tables pass the other
   checks; a text column would make `m` text; `m == round(m)` alone
   lets through negative numbers and gives `NA` for missing values, so
   missing, infinite, and negative values are ruled out first. (In the
   script these come before `as.matrix()`; here readers have already
   made `m` to look at it.)
   *Then the pitfall, now that readers have looked at a numeric
   table:* nf-core's own test file `countFile.tsv` (practice folder `ch12/`)
   holds **estimated** counts. `read_tsv()`'s column specification shows
   `chr (2): gene_id, gene_name` and `dbl (5)`, and the values print as
   `0 3.02 2.16 …` (*checked*); the whole-number check fails. Given to DESeq2's ordinary constructor
   (both annotation columns removed, a five-row sample table), it
   stops with `Error in DESeqDataSet(se, design = design, ignoreRank) :
   some values in assay are not integers` / `Calls:
   DESeqDataSetFromMatrix -> DESeqDataSet` (*checked, DESeq2 1.50.2*;
   shown, not run). The lesson is the difference between how values
   are **stored** and what they **mean and where they came from**:
   `DESeqDataSetFromMatrix()` expects non-negative whole counts;
   output from a quantifier needs that tool's documented import route
   (tximport, from the original quantifier files and their metadata),
   which the Transcriptomics book teaches. Never round estimated or
   normalized values into apparent counts, and never coerce with
   `as.integer()`. Other tools have other rules (edgeR documents
   routes for fractional counts); read the input section of the
   tool's vignette. Misconception `counts-are-just-numbers`.
   [`fig-r-structures`, `tbl-r-structures`, `tbl-read-functions`;
   misconception `counts-are-just-numbers`; self-check]

5. **Select, filter, check labels, and summarize.**
   - **Selecting and filtering (dplyr).** *Start hands-on:*

     ```r
     library(dplyr)
     counts |> select(gene_id, WT_REP1, WT_REP2)
     counts |> filter(WT_REP2 > 1000)
     counts |> filter(WT_REP2 > 1000) |> select(gene_id, WT_REP1, WT_REP2)
     counts |> filter(gene_id == "YAL005C")          # gene ID *to confirm*
     counts |> filter(grepl("^YAL0", gene_id))       # regex from Chapter 6
     counts |> arrange(desc(WT_REP2)) |> slice_head(n = 5)
     ```

     *Name it* with the stepped `fig-r-indexing`: `select()` keeps
     columns by name, `filter()` keeps rows where a condition is
     `TRUE` (one value per row), `arrange()` sorts; each takes a table
     and returns a new table, and `|>` passes the result on ("then").
     Nothing changes `counts` until you assign (`big <- counts |>
     filter(…)`). Asking for a column that does not exist stops
     clearly: `Can't select columns that don't exist.` / `✖ Column
     \`WT_REP3\` doesn't exist.` (*checked*, dplyr 1.2.1). `"\\."` in
     an R string (Chapter 6). The verbs go in `tbl-select-filter`
     (reference) beside their base-R forms.
   - **One column, and the base-R brackets.** `counts$WT_REP2` and
     `counts[["WT_REP2"]]` take one column as a vector; `pull(counts,
     WT_REP2)` is the dplyr form. On a tibble, a misspelled `$` name
     warns `Unknown or uninitialised column: \`WT\`.` and returns
     `NULL` (*checked*); on a plain data frame, `$` **partially
     matches** instead (`f$WT` returned `WT_REP2`'s values, *checked*)
     and a miss returns `NULL` silently. Either way, in scripts select
     by exact name (`select()`, `[["name"]]`); `typo-variable-errors`
     revisited. Pitfall callout. Base R's `x[rows, columns]` appears in
     the matrix work (`m[1:3, ]`, `m[, "WT_REP2"]`, `m["YAL005C", ]`)
     and in most Bioconductor code, so readers learn to read it here:
     by number, by name, or by a logical vector; empty means "all";
     **R counts from 1** (already met in §3). `m[, "WT_REP2"]` gives a
     vector, `m[, "WT_REP2", drop = FALSE]` keeps a one-column matrix
     (use it when the next step expects a table).
   - **`NA` in a condition.** On the supplied results table
     (`deseq2_results.tsv`, *Examples and data*), `res |> filter(padj <
     0.05)` keeps only rows where the condition is `TRUE`: rows whose
     `padj` is `NA` are **dropped without a message** (*checked* on a
     4-row toy: 2 rows back). Base R's `res[res$padj < 0.05, ]`, which
     readers will meet in older code and many DESeq2 tutorials, keeps
     the matching rows **and** one all-`NA` row for every `NA`
     (*checked*: 3 rows back, one printed as `NA`). Two lessons: count
     the `NA`s before filtering (`sum(is.na(res$padj))`), so you know
     what `filter()` dropped; in base R, write the missing values out
     of the condition (`res[!is.na(res$padj) & res$padj < 0.05, ]`; or
     `which()`, *checked*). DESeq2 sets `padj` to `NA` on purpose for
     some genes, so this happens on real results tables; the table is
     used here as a table, never interpreted. A fixed worked answer
     (one toy table, three forms, rows returned) sits in the text;
     `fig-na-filter` (interactive) lets readers try thresholds.
     Misconception `filter-drops-na`.
   - **Checking labels.** *Start hands-on:* `colnames(m)` (the count
     columns, without `gene_id`) against the project's own `samples.tsv`
     (`samples <- read_tsv("data/meta/samples.tsv")`):
     `setdiff(colnames(m), samples$sample)` lists the labels with
     no row (two `RAP1_UNINDUCED_*` labels after Chapter 10; four after
     Chapter 3 alone), and after Chapter 10's extra runs
     `duplicated(samples$sample)` shows `WT_REP1` twice (Chapter 3
     alone leaves one run, one row). That is expected: `samples.tsv` describes the **runs whose
     reads are in this project**, while the count table's columns are
     the **fixture's labels**, five labels over seven runs grouped for
     testing the pipeline (Chapter 3). Two questions, two tables
     (`tbl-two-metadata`): the project keeps `samples.tsv` as it is,
     and the chapter supplies `data/meta/count_samples.tsv`, one row
     per count column (`sample`, `runs`, `geo_samples`, `layout`,
     `source`), taken from the upstream samplesheet's run-to-label
     mapping and labelled as **fixture metadata**: no replicate numbers
     or conditions invented for merged labels (exact columns *to
     settle at drafting*; Chapter 3's ENA records give the GSM IDs).
     Then the checks on the right table:
     `all(colnames(m) %in% cs$sample)`,
     `anyDuplicated(cs$sample) == 0`, `!anyNA(cs$sample)`. Then the
     limit: these check **membership**, not **order** or biological
     identity. A shuffled toy metadata table passes the same three
     checks while its rows are in a different order from the count
     columns, so `identical(colnames(m), cs$sample)` is `FALSE`;
     model inputs need the same order, and Chapter 14 owns lining
     tables up. Misconception `membership-means-matched`.
   - **Summarizing.** *Start with a toy readers can check by hand:*

     ```r
     toy <- matrix(c(5, 0, 2, 12), nrow = 2,
                   dimnames = list(c("g1", "g2"), c("A", "B")))
     colSums(toy)          # A 5, B 14: one total per sample (column)
     rowSums(toy)          # g1 7, g2 12: one total per gene (row)
     colSums(toy >= 10)    # A 0, B 1: genes with at least 10 counts
     ```

     `toy >= 10` is a table of `TRUE`/`FALSE`, and `colSums()` counts
     the `TRUE`s per column. *Name it* with `fig-row-col-sums`: columns
     are samples, rows are genes; `colSums()` collapses the genes and
     gives one number per sample, `rowSums()` collapses the samples.
     *Then the real table:*

     ```r
     min_count <- 10
     totals <- colSums(m)
     genes_ge_min <- colSums(m >= min_count)
     summary_df <- tibble(
       sample = names(totals),
       total_counts = unname(totals),
       min_count = min_count,
       genes_ge_min_count = unname(genes_ge_min)
     )
     summary_df
     ```

     The threshold goes into the table itself, so the file says what
     `genes_ge_min_count` was counted against. The same totals the
     tidyverse way, shown once so readers recognise it:
     `counts |> summarise(across(where(is.numeric), sum))` (*checked*
     on `countFile.tsv`): one row, one column per sample, which is why
     the book uses the matrix and `colSums()` for per-sample summaries.
     Also supplied for the exercises: `sum(rowSums(m) == 0)` (genes
     with no counts anywhere) and `counts |> slice_max(WT_REP2, n = 1)`
     (gene with the largest count). *Then write it and read it back:*

     ```r
     write_tsv(summary_df, "results/library_sizes.tsv")
     read_tsv("results/library_sizes.tsv")
     ```

     `write_tsv()` writes tabs, no quotes around plain text, and no row
     names, which is the plain TSV the rest of the project expects (base
     R's `write.table()` needs `sep = "\t", quote = FALSE, row.names =
     FALSE` for the same file; one sentence, since readers will see it
     in older code). What these totals
     are, said once: the **sum of gene-assigned counts in this
     fixture**, read pairs for three labels and single reads for two,
     over chromosome I only; not sequencing depth, not comparable
     between labels.
   [`fig-r-indexing` (stepped), `fig-row-col-sums`, `fig-na-filter`
   (Observable JS), `tbl-select-filter` (reference), `tbl-two-metadata`;
   misconceptions `filter-drops-na`, `membership-means-matched`;
   pitfall "`$` partial matches and returns `NULL`"; self-checks]

6. **Packages and one plot.**
   - **Packages.** *Start hands-on:* `ggplot2::ggplot` (prints the
     function: the package is installed, nothing attached),
     `library(ggplot2)`, then `ggplot` alone works; `library(notapkg)`
     → `there is no package called ‘notapkg’` (*checked*);
     `packageVersion("ggplot2")`; `.libPaths()` and
     `find.package("ggplot2")` inside `pixi run` (both inside `.pixi/`,
     *to capture*). *Then name it:* a package must be **installed** in
     a library folder R can see; **`library()`** attaches it, so its
     functions work by their short names in this session;
     `pkg::fun()` uses one function without attaching (this is how
     `parallel::detectCores()` is written in this chapter, and how a
     name clash is settled: `dplyr::filter()` when the stats package's
     `filter()` could be meant).
     Chapter 4's `could not find function "ggplot"` usually means a
     missing `library()` line. Misconception `installed-means-loaded`.
     **Where packages come from** (`fig-package-routes`; Chapter 11's
     `@tbl-package-sources` already lists the repositories, so link it
     rather than repeat it): CRAN and Bioconductor are the upstream
     repositories; conda-forge (`r-ggplot2`) and bioconda
     (`bioconductor-deseq2`) package the same software for pixi and
     conda. A package installed from GitHub should name a tag or
     commit (`user/repo@<commit>`), never the moving default branch;
     depth in Chapter 23 (added 2026-12-03). The book's route: add the package to the environment with
     pixi (`pixi add r-<name>`, then `pixi install`; recorded in
     `pixi.lock`), restart R so it sees the package, then `library()`; readers see this route in the text, not as a
     required step, so their lock stays the book's (*Decisions*
     1). Inside R, `install.packages()` and
     `BiocManager::install()` install into the **first writable folder
     in `.libPaths()`**: inside a pixi R that can be the environment
     itself, changed behind `pixi.lock`'s back; elsewhere a personal
     library such as `~/R/…`, which R may offer to create. Either way
     the install is outside the environment's record, and existing
     personal libraries can also appear on the search path, which is
     why `find.package()` is the check. Bioconductor releases are made
     for a matching R version; mixing incompatible ones fails
     (Bioconductor's install page). **Cluster pitfall:** a personal
     library in `$HOME` grows to gigabytes and tens of thousands of
     files and can fill the home quota; it is also slow to move, as
     Chapter 10's real-world note shows (2 GB, 67,000 files). **Vignettes:** `vignette(package = "ggplot2")`,
     `browseVignettes()`, and DESeq2's Bioconductor landing page as the
     example of where Bioconductor documentation lives; check that it
     matches **your** version (`docs-match-my-version` revisited).
     `citation("ggplot2")` in one line.
   - **One plot.** *Start hands-on:* the summary from §5 as a bar chart:

     ```r
     library(ggplot2)
     lib <- read_tsv("results/library_sizes.tsv", show_col_types = FALSE)
     p <- ggplot(lib, aes(x = sample, y = total_counts / 1e3)) +
       geom_col() +
       labs(x = NULL, y = "Sum of gene counts (thousands)") +
       theme_minimal()
     p
     ggsave("results/library_sizes.png", plot = p, width = 6, height = 4, dpi = 150)
     ```

     *Then name it:* data + `aes()` mapping + a geom + labels, added
     with `+`; the plot is an object (`p`) that is shown by printing
     it and saved by naming it in `ggsave(plot = p)` (without `plot =`,
     `ggsave()` saves the last plot made or changed, `last_plot()`,
     which breaks once there are two). Caption: the fixture mixes paired and single-end
     labels over one chromosome, so the bars are a computing exercise,
     not a comparison of conditions. Series rules: ggplot2 only, axis
     labels with units, Okabe-Ito when colour encodes a group, samples
     by position and label (STYLE-GUIDE §7). Base R's `plot()` appears
     in older code; the book does not use it.
   [`fig-package-routes`, link to Chapter 11's `tbl-package-sources`,
   `tbl-r-help` (reference), plot `fig-library-sizes`; misconception
   `installed-means-loaded`; pitfall "personal library in home";
   self-checks]

7. **Read, run, and adapt the supplied script.** Readers have now done
   every step by hand, so the script is familiar. *Start hands-on:* save
   the supplied `src/04_count_summary.R` (shown in full, about 50
   lines; `04` because Chapter 8's exercise may have used `03` and
   Chapter 13's script is `05`), read it top to bottom against
   `fig-r-script-anatomy`, then from the project root: `mkdir -p
   results` and `pixi run Rscript src/04_count_summary.R`. Its parts,
   in file order:
   - `#!/usr/bin/env Rscript` on line 1 (Chapter 7; with `chmod +x`,
     `./src/04_count_summary.R` works inside `pixi shell`), then a
     header comment (what, inputs, outputs, how to run);
   - a **settings block**: input paths, `min_count <- 10`, output
     paths, each line commented; this is what readers change;
   - an optional argument, `commandArgs(trailingOnly = TRUE)`, that
     replaces the count-table path (Chapter 8's promise; `optparse` is
     Chapter 34);
   - **checks** with readable stop messages: §4's count checks and
     §5's label checks against `data/meta/count_samples.tsv`;
   - the work: §5's `summary_df`;
   - outputs written to a temporary file **in the same folder**
     (`tempfile(tmpdir = dirname(out), fileext = ".png")` for the
     plot, `".tsv"` for the table: `ggsave()` picks the format from
     the extension and stops without one), then `file.rename()`, whose
     `TRUE`/`FALSE` is checked before the success message (`if
     (!file.rename(tmp, out)) stop(…)`); supplied safeguards, as in
     Chapter 8, explained but not designed by readers;
   - the plot, saved with `ggsave(plot = p)`;
   - one `message()` per output written. `message()` goes to standard
     error, `cat()`/`print()` to standard output (Chapter 6's
     streams), so a log captures both with `2>&1` or a job's
     `--output`.
   *Adapt:* (a) set `min_count` to 1 and rerun:
   `genes_ge_min_count` can only stay the same or rise when the
   threshold is lowered (whether it rises here *to capture*); (b) run
   it on a copy of the table, with the full path, still from the
   project root so pixi and the relative output paths work:
   `pixi run Rscript src/04_count_summary.R
   ~/bioinf-computing/ch12/gene_counts_copy.tsv`. Rerun twice to see
   that a second run replaces the outputs cleanly. *Then name it:* a
   supplied script is changed in its settings block, not in the
   middle; commit before and after (Chapter 8's routine).
   [`fig-r-script-anatomy`; tip "change the settings block, not the
   middle"; self-check]

8. **Read an error; prove a fresh run works.** *Start hands-on: break it
   on purpose,* in four scratch copies of the script (never the
   project's), each run with `pixi run Rscript` (messages *checked
   (laptop R 4.5.3)* unless marked):
   (a) a misspelled object → `Error: object 'countz' not found`;
   (b) a missing bracket → `Error: unexpected symbol in:` followed by
   the two lines R was reading;
   (c) a column that does not exist, on the tibble the script reads →
   ``Error in `f[, 10]`:`` / ``! Can't subset columns past the end.`` /
   ``ℹ Location 10 doesn't exist.`` (tidyverse style; checked on the
   laptop's R 4.5.3 with tibble 3.3.1, exact lines including any
   `Backtrace:` *to capture* with `pixi run`; a base data frame says
   `undefined columns selected` instead);
   (d) the `library(ggplot2)` line removed → `could not find function
   "ggplot"` (*to capture*).
   *Then name it* with `fig-r-error-anatomy`: find the **first useful
   line**. `Error in <call> : <message>` names the call that failed and
   why (tidyverse errors put the message on its own `!` line, with `ℹ`
   hints below); object and syntax errors start with plain `Error:`; a
   `Warning message:` printed **below** the error, after `In
   addition:`, can hold the real clue (Chapter 4's file-reading
   example names the missing path in its warning);
   `Calls:` is the chain that led there, innermost at the right;
   `Execution halted` is how `Rscript` usually ends after an error,
   never the cause (`last-line-is-the-error` revisited). Interactively,
   `traceback()` prints the chain. **When the error happens matters:**
   `Rscript` runs each complete expression as it reads it, so in (b)
   every line **before** the broken one has already run (*checked*: a
   `cat()` before the syntax error printed first). If those lines wrote
   or replaced files, that happened; `source()` from inside R checks
   the whole file first and runs nothing. This is one more reason the
   script writes its outputs at the end, through temporary names.
   `tbl-r-errors` (reference) collects the messages readers will meet;
   Chapter 4's troubleshooting steps apply unchanged.
   *Then the fresh run:* `fig-clean-session` (stepped): in the VS Code
   R terminal you send the script's lines one by one; objects
   `counts` and `min_count` pile up. You delete the `min_count <-` line
   from the file. Sending the lines again still "works", because the
   console remembers `min_count`. A fresh run, `pixi run Rscript
   --vanilla src/04_count_summary.R`, stops with `object 'min_count'
   not found`. Rule: before you trust or share a script, run it in a
   new R process, top to bottom. `--vanilla` also skips startup files
   (`.Rprofile`, site settings), so nothing personal leaks in; plain
   `Rscript` already skips the saved workspace but still reads startup
   files (R's startup documentation). Do not save the workspace
   (`.RData`). Misconception `my-session-is-the-script`.
   *Asking for help, R edition* (Chapter 4's promises): `sessionInfo()`
   (*to capture*: R version, platform, attached packages); a minimal
   example built by hand, a few lines that make a tiny data frame with
   `data.frame()` (or `dput(head(x))`) and the failing call, run with
   `Rscript --vanilla` to prove it fails the same way. `reprex` is in
   the environment (*Decisions* 1): `pixi run Rscript -e
   'reprex::reprex(input = "small.R")'` runs the file in a clean
   session and writes the code with its output, ready to paste (it
   uses the clipboard when there is one and writes a file otherwise;
   *to capture* on the laptop and over Remote-SSH). One short
   demonstration on the hand-built example. AI assistants: paste the code and the message, never the
   data, and run the answer in a fresh R before trusting it
   (`ai-code-is-tested` revisited). [`fig-r-error-anatomy`,
   `fig-clean-session` (stepped), `tbl-r-errors` (reference);
   misconception `my-session-is-the-script`; key idea "find the first
   useful line"; self-check]

9. **Render a small report from the results.** *Start hands-on:* save
   the reader's project configuration `~/bioinf-computing/_quarto.yml`
   (said plainly: this is **your project's** file, not the book's):

   ```yaml
   project:
     type: default
     execute-dir: project

   format:
     html:
       embed-resources: true
   ```

   then the supplied `reports/count_summary.qmd` (title, three short
   paragraphs, two R chunks: read `results/library_sizes.tsv` and show
   it with `knitr::kable()`; include `results/library_sizes.png`),
   then `pixi run quarto render reports/count_summary.qmd` and open
   `reports/count_summary.html`. *Then name it* with
   `fig-quarto-render`: the flow is one line,
   `gene_counts.tsv + count_samples.tsv → 04_count_summary.R →
   library_sizes.tsv + library_sizes.png → count_summary.qmd →
   count_summary.html`. The report **reads** the script's results; it
   does not redo the analysis, so changing `min_count` in one place
   changes both (render after the script). Text is Markdown (Chapter
   3); executable chunks (```` ```{r} ````) are run by knitr in a new R
   process, top to bottom, unlike a plain code fence (```` ```r ````),
   which is only shown. `execute-dir: project` makes chunk paths start
   at the project root, so the report uses the same `results/…` paths
   as the script (the review rendered a test project with a report in
   `reports/` and confirmed this; *to recheck* in the book's
   environment). No `cache` or `freeze` in this report, so every render
   reads the current TSV. `embed-resources: true` puts the table and
   PNG inside the HTML: copy the file elsewhere and it still shows
   both (*to check*). Chunk options `#| echo: false` and `#| label:` in
   one row each. Render in VS Code with the Quarto extension's
   **Preview**, or from the terminal. This is the recurring project's
   "rendered summary" (Conventions); add a line to `NOTEBOOK.md`.
   [`fig-quarto-render`; self-check]

10. **For later: reading base R; long data; R on a cluster; summary.**
    - **Reading base R (recognition).** The chapter used the tidyverse
      for tables and base R for the matrix; much code readers inherit
      (older lab scripts, DESeq2 and other Bioconductor vignettes) is
      base R throughout. One task, two ways: genes with more than 1,000
      counts in `WT_REP2`, largest first. dplyr (`counts |>
      filter(WT_REP2 > 1000) |> arrange(desc(WT_REP2))`) and base R on
      a `read.delim(…, row.names = 1)` data frame (`x <-
      df[df$WT_REP2 > 1000, ]; x[order(-x$WT_REP2), ]`); the same gene
      IDs (`identical()`, *to capture*). The **tidyverse** (readr,
      dplyr, ggplot2, tidyr, tibble, …) is a family of packages with
      one style; base R is what every package, matrix, and
      Bioconductor object understands. Neither is "the right one";
      readers who can read both can work with anyone's code.
      `tbl-base-vs-tidy` (reference). `|>` (base, R ≥ 4.1, used in this
      book) vs `%>%` (magrittr, in older tidyverse code) in one
      sentence: for the book's uses they do the same thing.
    - **Tidy and long data (one paragraph).** `pivot_longer()` (tidyr)
      turns the wide count table into one row per gene and sample, the
      shape ggplot2 wants for per-sample distributions (exercise 5's
      optional plot uses it, supplied); tidy data in depth is Chapter
      14.
    - **R on a cluster (optional).** `jobs/04_count_summary.sbatch`
      is Chapter 10's `01_count_reads.sbatch` with the same
      `--account` line, `--output=logs/%x_%j.out`, and the command
      `pixi run Rscript --vanilla src/04_count_summary.R`; one CPU,
      `--mem=2G --time=00:10:00`; submitted from the project folder
      after `mkdir -p logs`; tested inside an interactive job first.
      The project's new files reach the cluster with Chapter 9's
      `rsync`; the result is compared with `md5sum`.
    - **R and cores (overview).** Ordinary R code runs on one core;
      some packages and native libraries use more (data.table, a
      multi-threaded BLAS, Bioconductor's `BPPARAM`, `mc.cores`), each
      through its own option. On a cluster, the number to give such an
      option comes from the job: `as.integer(Sys.getenv(
      "SLURM_CPUS_PER_TASK", "1"))`. Reading that number configures
      nothing by itself; it must be passed to the option. Do not use
      `parallel::detectCores()`: it counts the machine, not your
      allocation (and can return `NA`), like `free` in Chapter 10 (and
      `nproc` on some sites). The summary script stays at one CPU. Misconception
      `detectcores-is-my-share`.
    - **Summary and exercises.** Summary bullets (one per section); the
      sentence "console to try, script to keep, report to show".
    [`tbl-base-vs-tidy` (reference); misconception
    `detectcores-is-my-share`; self-check]

## Visuals and teaching aids

### Figures (SVG, §7)

Colour roles (STYLE-GUIDE §2): `given` (blue) only for **data**: the
count table, metadata values, the results table's rows, the summary
table, and objects holding them; `good` for checks (the count checks,
the label checks, a fresh `Rscript --vanilla` run that succeeds);
`warn` only for pitfalls and misconceptions (the `NA` rows, the stale
console object, the coercion warning, the personal library filling a
quota); code, structure, and the R machinery (console, script, library
folders, knitr) in neutral `ink`, `line`, and `surface`; dropped rows
and columns `muted`. `ref` is not needed. Outcomes are labelled in text
and shape, never colour alone. Real SVG text throughout.

| Label | Section | Kind | What it shows |
|:------|:-------:|:-----|:--------------|
| `fig-r-run-modes` | 1–2 | static | A VS Code window outline: the editor with `try.R` (script), the R terminal below (console, prompt `>` and a `+` continuation line labelled), and a plain terminal running `pixi run Rscript src/04_count_summary.R`. Arrows: "Ctrl-Enter sends a line" (editor → console); "Rscript: a new R process reads the file top to bottom" (file → new R box → printed values and output files). Under the console "objects pile up here" (`n_reads`, `counts`); under the `Rscript` box "starts without your console's objects; ends when the file ends". |
| `fig-function-call` | 3 | static | `r <- round(2.567, digits = 1)` with brackets: object name, assignment arrow, function name, first argument (by position), named argument, the default `digits = 0` faded from `?round`'s Usage line, and the returned `2.6` going into `r`. A second line without `<-`: value printed, then "gone". |
| `fig-r-coercion` | 3 | static | A four-step ladder: logical (`TRUE`) → integer (`2L`) → double (`3.5`) → character (`"a"`). `c(TRUE, 2L)` lands on integer, `c(2L, 3.5)` on double, `c(3.5, "a")` on character. A dashed arrow down labelled `as.integer("n/a")` → `NA` and `as.integer(2.9)` → `2`, with "warning or silent truncation" in `warn`. Title: "atomic vectors hold one type". |
| `fig-float-gap` | 3 | static | A short number line near 0.3 ("not to scale"): the nearest doubles as ticks, `0.1 + 0.2` landing one tick right of `0.3`'s, labelled `0.30000000000000004`; a bracket "tolerance" covering both. Caption: why is Chapter 36. |
| `fig-r-structures` | 4 | static | Four shapes in a 2 × 2 grid, axes "one type / mixed" × "1-D / 2-D": atomic vector (a row of cells, `lib`), list (boxes of different shapes, `s`), matrix (genes × samples grid with gene IDs as row names, `m`), data frame / tibble (columns of different types: the count table as read, `gene_id` text plus five number columns, and `count_samples.tsv`). An arrow from the tibble to the matrix: `column_to_rownames("gene_id") |> as.matrix()`. Each with its check (`length`, `str`, `dim`). Data cells `given`. Factors not in the grid (an aside in the text). |
| `fig-r-indexing` | 5 | stepped (6 steps) | `counts |> filter(WT_REP2 > 1000) |> select(gene_id, WT_REP1, WT_REP2)` on a 6-gene excerpt. (1) the table; (2) `WT_REP2 > 1000` becomes `TRUE/FALSE`, one per row; (3) `filter()`: `FALSE` rows turn `muted`; (4) `select()`: unnamed columns turn `muted`; (5) the result, a new table (`counts` unchanged, drawn faded behind); (6) the NA trap: a row with `NA` in the column, `filter()` drops it (drawn `muted`, "dropped, no message"), while the base form `res[res$x > 1000, ]` beside it adds an all-`NA` row (`warn`). Labels: Table · Condition · Rows · Columns · Result · NA. |
| `fig-row-col-sums` | 5 | static | The 2 × 2 toy (`g1`, `g2` × `A`, `B`) with `colSums()` drawn as arrows collapsing down each column into a bottom row (5, 14: "one per sample") and `rowSums()` collapsing across into a right column (7, 12: "one per gene"). Beside it, `toy >= 10` as `TRUE/FALSE` cells and `colSums()` of it (0, 1: "genes with at least 10"). |
| `fig-package-routes` | 6 | static | Upstream sources at the top (CRAN, Bioconductor) and the packagers (conda-forge, bioconda). Two routes: the book's (`pixi add r-…`, then `pixi install` → environment + `pixi.lock`, "recorded") and inside R (`install.packages()` / `BiocManager::install()` → "the first writable folder in `.libPaths()`": the environment itself or a personal library such as `~/R/…`, both "not recorded", quota icon in `warn` on the home library). Below, the separate step `library(pkg)` → "short names work this session", and `pkg::fun()` → "one function, no attaching". Check box: `find.package()` shows which copy R found. |
| `fig-r-script-anatomy` | 7 | static | `src/04_count_summary.R` in a code panel with labelled brackets in file order: shebang (line 1); header comment; settings block ("change these"); argument override; checks (`good`: "stop early with a clear message"); work; write to a temporary file in the same folder, checked rename; plot saved with `plot = p`; `message()` per output. Like Chapter 10's `fig-sbatch-anatomy`. |
| `fig-r-error-anatomy` | 8 | static | Two real `Rscript` outputs. Left, case (c) as captured: `Error in` + call ("which call"), the `!` message line ("why"), the `ℹ` hint ("where"), any backtrace or `Calls:` chain as captured ("the chain"), `Execution halted` (`muted`, "how it ends; never the cause"). Right, Chapter 4's file case: `In addition: Warning message:` holding the missing path ("the clue can be below the error"). Heading: "find the first useful line". Mirrors Chapter 4's `fig-error-anatomy`. |
| `fig-clean-session` | 8 | stepped (4 steps) | (1) Explore: lines sent to the console; `counts`, `min_count` appear in the session box. (2) Edit: the `min_count <-` line is deleted from the file; the console still holds `min_count` (`warn`, "stale"). (3) Looks fine: sending the lines again works. (4) Fresh run: `Rscript --vanilla` starts with an empty session box and stops with `object 'min_count' not found`; the fresh run is the check (`good`). |
| `fig-quarto-render` | 9 | static | The one-line flow: `gene_counts.tsv` + `count_samples.tsv` (`given`) → `04_count_summary.R` → `library_sizes.tsv` + `library_sizes.png` (`given`) → `count_summary.qmd` (YAML, Markdown, two R chunks) → knitr ("runs chunks in a new R, from the project root") → Pandoc → `count_summary.html` (table and plot embedded). A note under the script: "change `min_count` here; rerun; re-render". |

### Interactive figure (Observable JS)

- **`fig-na-filter` (§5): "Where did the missing values go?"** A toy
  results table of 10 genes with `padj` values, three of them `NA`
  (simulated, said in the caption). Two inputs in their own cells: a
  threshold slider (0.001–0.2) and a choice of filter form:
  `filter(res, padj < t)`, base `res[res$padj < t, ]`, base
  `res[!is.na(res$padj) & res$padj < t, ]`. Output: the returned rows,
  base's extra `NA` rows drawn as all-`NA` rows in `warn`, a line "3
  genes have no `padj`; `filter()` dropped them" for the dplyr form,
  and "N rows back, of which K are
  NA rows". The lesson is also in the text, with a fixed worked answer
  (threshold 0.05, each form), so it survives without JavaScript and
  if the figure is built later. STYLE-GUIDE §7: `echo: false`,
  hand-built `htl.svg` with `class="diagram"` and theme classes, toy
  data only.
- Considered and not proposed: a floating-point explorer (Chapter 36
  owns the topic; the console lines make the point).

### Tables (§5)

| Label | Section | Columns |
|:------|:-------:|:--------|
| `tbl-r-run-modes` | 1–2 | Way to run · where you type · prints bare values? · starts with your console's objects? · use it for — R console (`pixi run R`), VS Code R terminal (Ctrl-Enter), `Rscript file.R`, `Rscript --vanilla file.R` (also skips startup files), `Rscript -e '…'`, `source("file.R")` inside R (no auto-print; current session's objects), `quarto render`, RStudio / Positron (reference row) |
| `tbl-r-types` | 3 | Type · example · `class()` · `typeof()` · its `NA` · where you meet it in count work — character, double, integer, logical; plus `NULL`, `NaN`, factor (a class on integer codes) |
| `tbl-r-operators` | 3 (reference) | Operator · meaning · example — `<-`, `=` (in a call), `==`, `!=`, `<` `>` `<=` `>=`, `&`, `\|`, `!`, `&&`/`\|\|` (one value, in `if`), `%in%`, `:`, `$`, `[ ]`, `[[ ]]`, `::`, `\|>`, `#`, `?` |
| `tbl-r-structures` | 4 | Structure · dimensions · types inside · make with · check with · example in this chapter — atomic vector, list, matrix, data frame; factor as a last row ("a vector with levels") |
| `tbl-read-functions` | 4 (reference) | Function · package · separator default · returns · column types · reads `.gz` · notes — `readr::read_tsv()` (the book's), `readr::read_csv()`, `read.delim()` / `read.csv()` (base; `row.names = 1`), `data.table::fread()`, `readRDS()` (pointer to Chapter 18); `write_tsv()` vs `write.table()` defaults |
| `tbl-select-filter` | 5 (reference) | Task · dplyr (tables) · base R (matrices, older code) · returns — keep columns (`select()` / `x[, c(…)]`), keep rows by condition (`filter()` / `x[cond, ]`), condition with `NA` (`filter()` drops / `x[!is.na(v) & cond, ]`), one column as a vector (`pull()` / `x[["name"]]`, `x$name`: tibble warns on a miss, data frame partial-matches), sort (`arrange()` / `x[order(), ]`), first rows (`slice_head()` / `head()`), keep a one-column table (`select()` / `drop = FALSE`), largest value (`slice_max()` / `which.max()`); checks `dim`, `nrow`, `colnames`, `%in%`, `setdiff`, `anyDuplicated`, `identical`, `anyNA` |
| `tbl-two-metadata` | 5 | Question · table · one row per · source — "Which runs' reads are in my project?" · `samples.tsv` · run · ENA records (Chapter 3); "What does each count column represent?" · `count_samples.tsv` · fixture label · upstream samplesheet's run-to-label mapping |
| `tbl-r-help` | 6 (reference) | Command · what it shows — `?fun`, `??term`, `args(fun)`, `example(fun)`, `vignette(package = )`, `browseVignettes()`, `packageVersion()`, `find.package()`, `.libPaths()`, `citation()`, `sessionInfo()` |
| `tbl-r-errors` | 8 (reference) | Message (first useful line) · usual cause · first check — `object '…' not found`, `could not find function "…"`, `there is no package called '…'`, `unexpected symbol` / `unexpected ')'`, `cannot open file '…': No such file or directory` (in the warning), `Can't subset columns past the end` (tibble; a base data frame says `undefined columns selected`), `subscript out of bounds`, `non-numeric argument to binary operator`, `arguments imply differing number of rows: 3, 2`, `some values in assay are not integers`, warning `NAs introduced by coercion`, warning `longer object length is not a multiple…`, `$` typo (no message: `NULL`) — all *checked (laptop R 4.5.3)* except `could not find function`, *to capture* |
| `tbl-base-vs-tidy` | 10 (reference) | Task · tidyverse (the book) · base R (what you will also read) — read a TSV, keep rows, keep columns, sort, add a column (`mutate()` / `x$new <-`), summarize per group (`group_by()` + `summarise()` / `aggregate()`), wide to long (`pivot_longer()` / `stack()`), write a TSV, pipe (`\|>` / nested calls), plot (ggplot2 in both) |
| `tbl-ch12-files` | 4 / *Examples* | File · where it goes · source · what it holds · license — `gene_counts.tsv`, `deseq2_results.tsv`, `countFile.tsv`, `count_samples.tsv` |

### Code (§6)

- **First executed chunks in the book** (*Decisions* 5).
  Decided: small R chunks (readr, dplyr, base R, ggplot2) on the precomputed tables
  are **executed** at render; shell lines (`pixi run Rscript …`,
  `quarto render`) are **shown, not run**, with output **precomputed**
  on the laptop in `.console` blocks; the DESeq2 error and the cluster
  job are captured. Build procedure to write down at drafting:
  `freeze: auto` applies to project renders and re-executes a page
  when its **source** changes, not when an input file changes, so a
  deliberate re-render (`quarto render chapters/12-r-essentials.qmd`
  with freezing off for that run) follows any change to the supplied
  tables; `_freeze/` is committed so the GitHub Action can skip R for
  unchanged pages; any page that does execute still needs R and its
  packages. Freezing says nothing about whether data are current.
- **Where commands run:** `filename="Terminal (laptop)"` for shell
  lines; `filename="R console (laptop)"` for lines typed into R (new
  label; *to agree* with STYLE-GUIDE §6, which lists only terminals and
  script files; Chapter 13 has the same question for Python);
  `filename="src/04_count_summary.R"`, `filename="reports/count_summary.qmd"`,
  `filename="_quarto.yml (your project)"` for files; `filename="Terminal
  (compute node)"` and the job script only in §10's cluster route.
- **Annotations** on the first `read_tsv()` call, the matrix line, the
  count checks, the first `filter()` pipeline, the summary block, the settings
  block, and the first ggplot.
- **R/Python tabsets:** none here; see *Parallel with Chapter 13*.
- **Supplied files**, written in the book and saved from the page as in
  Chapter 10 (no `jobs-url`): `src/04_count_summary.R`,
  `reports/count_summary.qmd`, the reader's `_quarto.yml`,
  `data/meta/count_samples.tsv` (downloaded with the tables,
  *Decisions* 6, and shown in full in the chapter, five rows), the
  four broken
  copies and an **incomplete scratch copy** of `count_samples.tsv` for
  exercise 2 (so the exercise repeats without undoing project files),
  the shuffled toy metadata (§5), and the optional
  `jobs/04_count_summary.sbatch`.

### Plots

- `fig-library-sizes` (§6): ggplot2 bar chart, y "Sum of gene counts
  (thousands)", from `results/library_sizes.tsv`; `theme_minimal`, no
  colour encoding; caption on the mixed fixture. Rendered once, light.
  Executed at render (*Decisions* 5).
- `fig-count-distribution` (exercise 5, optional): boxplots of
  `log10(count + 1)` per sample. The reshaping from wide to long is
  supplied (`pivot_longer(-gene_id, names_to = "sample", values_to =
  "count")`, *to test*), named in §10, not taught.

### Animation (manim)

- None. Indexing and the clean-session story are short sequences the
  reader steps through (stepped SVG); the `NA` filter is "change an
  input, see the result" (Observable JS).

### Callouts (§3, at most ~3 per screen)

| Section | Type | Content |
|:-------:|:-----|:--------|
| 1 | Learning goals | the five goals above |
| 1 | Key idea | The script is the analysis; the console is for trying things. If it is not in the script, it did not happen. |
| 3 | Tip | Name every argument after the first. |
| 3 | Misconception | `float-equals` (shared with Chapter 13) |
| 4 | Misconception | `counts-are-just-numbers` |
| 5 | Pitfall | `$` partially matches names and returns `NULL` on a miss; scripts use `[["name"]]` (one column as a vector) or `select()` (a table). |
| 5 | Misconception | `filter-drops-na` |
| 5 | Misconception | `membership-means-matched` |
| 6 | Misconception | `installed-means-loaded` |
| 6 | Pitfall | Installing from inside R on a cluster can fill your home quota and is not recorded; packages come from the environment. |
| 7 | Tip | Change a supplied script only in its settings block; commit before and after. |
| 8 | Key idea | Find the first useful line, not `Execution halted`. |
| 8 | Misconception | `my-session-is-the-script` |
| 10 | Misconception | `detectcores-is-my-share` |

Spread §5 (pitfall after selecting; `filter-drops-na` after
`fig-r-indexing`; `membership-means-matched` after the label checks,
with the summary toy between them) so no screen has more than three.

### Self-checks and exercises (§4)

- **Self-checks** (one per concept section, answer folded):
  - §1: You run `x <- 5` in the console, then `pixi run Rscript -e
    'print(x)'`. What happens, and why? (`object 'x' not found`:
    `Rscript` starts a new R process without your console's objects.)
  - §1: A script holds only `x <- sqrt(16)` and then `x`. What does
    `Rscript` print? (`[1] 4`, once: the assignment is silent, the
    bare `x` is printed.)
  - §2: The VS Code R terminal says `R version 4.5.3` but `pixi run
    Rscript --version` says 4.4.3. What is going on, and what proves
    the fix? (The extension started another R; point `r.rterm` and
    `r.rpath` at the environment's R; `R.home()` shows a path inside
    `.pixi/`.)
  - §3: `round(digits = 2, 3.14159)`: error or `3.14`? (`3.14`.)
  - §3: Which of these is `TRUE`: `0.5 + 0.25 == 0.75`, `0.1 * 3 ==
    0.3`? (The first: halves and quarters are exact in binary; 0.1 is
    not. You cannot tell by eye, so computed decimals get a
    tolerance.)
  - §3: `NA & FALSE`: `NA` or `FALSE`? (`FALSE`: whatever the missing
    value is, the answer is false.)
  - §4: `is.integer(counts$WT_REP1)` is `FALSE`, because readr reads
    every number as double. Will DESeq2's usual constructor reject the
    column? (No: the values are still whole numbers; it rejects
    decimals such as `10.5`.)
  - §4: `as.matrix(df)` returns a matrix of text. Why? (At least one
    column was text, for example a `gene_name` column left in.)
  - §5: `res` has 124 rows, 20 with `padj` `NA`. `nrow(filter(res,
    padj < 0.05))` is 11. A labmate's base-R line `nrow(res[res$padj <
    0.05, ])` gives 31. Who is right, and where are the other 20? (11
    genes pass; base R added one all-`NA` row per missing `padj`, and
    `filter()` silently dropped those 20 genes, so count the `NA`s too.
    *Illustrative numbers; final ones from the real table.*)
  - §5: `all(colnames(m) %in% cs$sample)` is `TRUE`. Can you hand
    `m` and `cs` to a model as they are? (Not yet: check
    duplicates and that the order is the same,
    `identical(colnames(m), cs$sample)`.)
  - §5: Which gives one number per sample, `colSums(m)` or
    `rowSums(m)`? (`colSums`: samples are columns.)
  - §6: `ggplot()` says `could not find function "ggplot"`, but
    `ggplot2::ggplot` prints a function. Why? (Installed but not
    attached: add `library(ggplot2)`, or write `ggplot2::ggplot()`.)
  - §7: You lower `min_count` from 10 to 1. Can `genes_ge_min_count`
    go down? (No: every gene with at least 10 also has at least 1.)
  - §8: A script fails with a syntax error on line 20. Did lines 1–19
    run under `Rscript`? (Yes, every complete expression before it;
    under `source()`, no.)
  - §9: You change `min_count`, re-render the report, and it shows the
    old numbers. What did you skip? (Rerunning the script: the report
    reads `results/library_sizes.tsv`.)
  - §10: A 4-CPU job runs code that starts `parallel::detectCores()`
    workers. Suppose that returns 96 on this node: what happens?
    (96 workers compete for 4 CPUs: slower, and unfair to others. Pass
    `SLURM_CPUS_PER_TASK` to the package's option.)
- **Exercises** (core: run, inspect, adapt supplied code; no blank
  files; no cluster needed except the optional one):
  1. **Explore the table.** Run the three supplied expressions in the
     console (`sum(rowSums(m) == 0)`,
     `counts |> slice_max(WT_REP2, n = 1)`, `anyNA(counts)`),
     then save them with the `read_tsv()` and matrix lines as
     `~/bioinf-computing/ch12/explore.R` and run it with `Rscript`
     from the project root. Then change the last two lines into
     assignments and run again: what stopped printing, and how do you
     make the script say its answers clearly? (`cat()` or `print()`.)
  2. **Fix the labels.** In the settings block of
     `src/04_count_summary.R`, point the metadata path at the supplied
     **incomplete scratch copy** of the count metadata (the script's
     argument replaces only the count-table path, §7), run it, read
     the stop message, find the missing labels with `setdiff()`,
     complete the scratch copy from `tbl-two-metadata`'s source, rerun,
     and confirm `5 of 5, no duplicates: OK`; then set the path back.
  3. **Diagnose four errors.** Run the four broken copies; record the
     first useful line of each, whether any output was written before
     the error, and the fix, in `NOTEBOOK.md`.
  4. **Filter a results table safely.** With `deseq2_results.tsv`,
     count `NA`s in `padj`, then genes with `padj < 0.05` with
     `filter()` and with the base-R line, explain the difference, and
     write the `filter()` result to `~/bioinf-computing/ch12/padj_05.tsv`
     with `write_tsv()` (gene IDs stay a column). No interpretation of the genes.
  5. **Change a setting, prove the report follows.** Change
     `min_count`, rerun the script, re-render, and show that the
     report's `min_count` and `genes_ge_min_count` columns changed;
     run `Rscript --vanilla` to show the script works fresh; commit
     script, report, and `_quarto.yml` (Chapter 8's routine).
     Optional: add the supplied count-distribution plot to the report.
  6. **(Optional, cluster)** Copy the project's new files with
     `rsync`, submit `jobs/04_count_summary.sbatch`, and confirm with
     `sacct` and `md5sum` that the result matches the laptop's.
  7. **(Optional)** Run the supplied base-R version of §10's task on
     a `read.delim(…, row.names = 1)` data frame and check with
     `identical()` that its gene IDs agree with the dplyr version.

## Examples and data

- **Toy examples:** typed-in vectors and lists (§3); the 2 × 2 `toy`
  table (§5); the 4-row `padj` toy (§5, *checked*); the shuffled
  metadata toy (§5); the simulated 10-gene table in `fig-na-filter`;
  the four broken script copies and the incomplete metadata copy (§8,
  exercise 2).
- **Running dataset (three tables and one metadata file):**

  | File | Project path | Source | Holds | Status |
  |:-----|:-------------|:-------|:------|:-------|
  | `gene_counts.tsv` | `data/counts/` | Book-made by `scripts/ch12_count_tables.R` (to write, from `scripts/ch01_file_sizes.R`): featureCounts (Rsubread) on the nf-core/rnaseq STAR BAMs stored with the test data, reverse-stranded; read pairs for 3 labels, single reads for 2 | 124 genes (yeast chromosome I) × 5 fixture labels, whole-number counts, `gene_id` first column | Chapter 1 measured 124 × 5, 2,834 bytes (2026-11-13, from the branch). Regenerate from the **pinned** commit with recorded package versions; if dimensions or bytes differ, update Chapter 1's numbers rather than force a match. Checksums *to do* |
  | `deseq2_results.tsv` | `data/counts/` | Book-made by the same script: DESeq2, WT vs RAP1_UNINDUCED, 2 vs 2 | 124 rows: `gene_id`, `baseMean`, `log2FoldChange`, `lfcSE`, `stat`, `pvalue`, `padj` (with `NA`s) | used as a table for filtering only; number of `NA` in `padj` *to capture* |
  | `countFile.tsv` | practice folder `~/bioinf-computing/ch12/` | nf-core/test-datasets, `testdata/deseq2qc/countFile.tsv`, at the pinned commit (`testdata-url`) | 17 genes; `gene_id`, `gene_name`, then 5 columns of **estimated (decimal)** counts | downloaded 2026-11-24: 18 lines, 1,697 bytes; DESeq2 error *checked* with both annotation columns removed; MD5/SHA-256 *to record* in `data/README.md` |
  | `count_samples.tsv` | `data/meta/` | The upstream samplesheet's run-to-label mapping (`samplesheet/v3.10/samplesheet_test.csv`, already in the project as `samplesheet_upstream.csv`) and Chapter 3's ENA records | 5 rows, one per count column: label, its runs, their GSM IDs, layout as counted, and a note that this is fixture metadata | to write; supplied whole, so the chapter does not depend on Chapter 10's extra runs |

  `samples.tsv` is **not** changed by this chapter. The count table's
  columns are the fixture's labels, a grouping made for testing the
  pipeline (Chapter 3): `WT_REP1` combines two runs that ENA lists as
  different biological samples. The chapter says so once, beside
  `tbl-ch12-files`, and treats the tables as practice data.
  **Licence:** the book-made tables are derived from MIT-licensed
  nf-core files of public GEO/SRA data; `data/README.md` keeps that
  source and its terms beside them, with the book's generating script
  named (MIT), rather than labelling the tables as book-only content
  (*Decisions* 6). Download: the book-made files from a pinned
  URL of this book's repo; `countFile.tsv` from `testdata-url`.
  `data/counts/` is write-protected after download, with
  `checksums.md5` (Chapter 3's routine).
- **Where commands run:** laptop for everything; login node only for
  `sbatch` in §10's optional route; compute node for the job and its
  interactive test.

## Misconceptions

New entries, to add to `misconceptions.yml` when the plan is agreed:

- `counts-are-just-numbers`: "Any table of numbers can go into a
  count-based tool." Reality: DESeq2's usual constructor needs
  non-negative whole counts; output from a quantifier comes in through
  its documented import route, from the original files; rounding
  estimated or normalized values by hand is not a fix. Other tools
  have other rules: read the vignette's input section. Probe: `str()`
  shows `num 0 3.02 2.16 56.55`; what will
  `DESeqDataSetFromMatrix()` say, and what is the right next step?
  [§4 callout]
- `float-equals` (**shared with Chapter 13**, which proposed this id;
  add once, list both chapters): "Two decimals that print the same are
  equal, so `==` is fine." Reality: computed decimals are stored
  inexactly, so `0.1 + 0.2 == 0.3` is `FALSE`; compare them with a
  tolerance (R: `isTRUE(all.equal(x, y))`; Python: `math.isclose()`).
  `==` is right for IDs, logicals, and whole counts. Probe: is `0.1 *
  3 == 0.3`? [§3 callout]
- `filter-drops-na`: "Filtering on a condition just keeps the rows
  where it is true; missing values take care of themselves." Reality:
  it depends on the tool. dplyr's `filter()` drops rows whose
  condition is `NA` without a message, so count the `NA`s to know
  what went; base R's `res[res$padj < 0.05, ]` adds one all-`NA` row
  per `NA` (write `!is.na(res$padj) &` into the condition); pandas
  behaves differently again (Chapter 13). Probe: `filter()` returns
  11 rows and the base-R line 31 on the same table with 20 `NA`s in
  `padj`; how many genes pass, and what did each form do with the
  20? [§5 callout, `fig-na-filter`]
- `membership-means-matched`: "If every count column is in the sample
  table, the two tables match." Reality: `%in%` checks membership
  only; duplicates, missing IDs, and order must be checked too, and
  model inputs need the same order. Probe: a shuffled sample table
  passes `all(colnames(m) %in% cs$sample)`; what else do you
  check? [§5 callout; Chapter 14]
- `installed-means-loaded`: "Once a package is installed, I can call
  its functions by name." Reality: installing puts it in a library;
  `library()` attaches it for short names in this session;
  `pkg::fun()` works without attaching. Probe: `could not find
  function "ggplot"` after a successful install: what is missing? [§6
  callout]
- `my-session-is-the-script`: "It ran in my R session, so the script
  works." Reality: objects and packages left in the session can hide
  missing lines; run the script in a new R process (`Rscript
  --vanilla`) before trusting it. Probe: you deleted the line that
  defines `min_count` and the script still runs in your console; will
  it run for a labmate? [§8 callout, `fig-clean-session`]
- `detectcores-is-my-share`: "`parallel::detectCores()` tells me how
  many cores I can use." Reality: it counts the machine (and can return
  `NA`); on a cluster your share is the job's allocation
  (`SLURM_CPUS_PER_TASK`), passed to the package's own option. Probe:
  a 4-CPU job starts `detectCores()` workers and it returns 96: what
  happens? [§10 callout]

Existing entries revisited (add `12-r-essentials` where missing):
`no-error-means-correct` (§3 coercion warning and truncation, §5 `NA`
rows), `last-line-is-the-error` (§8 `Execution halted`),
`relative-to-script` (§4), `typo-variable-errors` (§5 `$`),
`installed-everywhere` (§1 which R), `docs-match-my-version` (§6
vignettes), `ai-code-is-tested` (§8), `csv-is-csv` (§4),
`script-needs-bash` (§7 `#!/usr/bin/env Rscript`), `cpus-sets-threads`
(§10).

## Parallel with Chapter 13

Chapter 13's plan (`chapter_13.md`, written first) teaches Python on
its own files (run metadata, GTF feature counts, FASTQ quality
summaries, `src/05_read_quality.py`), not on this chapter's count
tables. This plan does **not** promise a mirror. Points to keep aligned:

- **Shared misconception `float-equals`**, under Chapter 13's id.
- **Script numbers:** `src/04_count_summary.R` here,
  `src/05_read_quality.py` there (Chapter 13's open question 1
  proposes the same).
- **Missing values compared, not copied:** pandas' boolean filtering
  with `NaN` does not add all-`NA` rows; Chapter 13 can contrast the
  two languages' missing-value rules (its `nan-equals-nan`) instead of
  repeating `filter-drops-na`.
- **`tbl-r-python-basics`** (Chapter 13 §4, "only if Chapter 12
  agrees"): agreed in principle; it belongs in Chapter 13, after
  readers may have done this chapter, and can draw its R column from
  §3 here (assign, named argument, help, first element 1 vs 0,
  missing value, load a package).
- **Tabs:** this chapter has no R/Python tabsets; Chapter 13's open
  question 2 (tabs or a comparison table) is decided there.
- **Console label** `filename="R console (laptop)"` and Chapter 13's
  Python equivalent: one decision for both with STYLE-GUIDE §6.
- **Section order:** both open with running the language, then
  objects and types, then tables, plot, supplied script and errors.
  Packages differ: §6 here, but §3 in Chapter 13, because every later
  Python section imports something. This chapter adds the report at
  the end.

## Links to other chapters and books

- Builds on: Chapters 1–10 (see *What this chapter builds on*),
  especially Chapter 2 (pixi, VS Code), 3 (project, metadata), 4
  (errors, help), 8 (supplied scripts, git routine), 10 (jobs).
- Leads to: Chapter 13 (Python; *Parallel with Chapter 13*); Chapter 14
  (column types, joins, lining up tables, missing vs zero, in depth);
  Chapter 18 (`.rds`); Chapter 19 (DuckDB from R, optional); Chapter
  21 (git in depth); Chapter 23 (renv/rv, pixi in depth, R package
  locations on clusters); Chapter 34 (writing functions, `optparse`,
  `browser()`, testthat); Chapter 35 (parallel R, vectorization,
  profiling); Chapter 36 (floating point, `integer.max`).
- Other books: Transcriptomics (DESeq2, tximport, factors in designs;
  links here for R basics), Statistics for Omics (R throughout),
  Genomics (R for plots of QC tables).

## Official links to include

- [R project](https://www.r-project.org) and [CRAN](https://cran.r-project.org);
  [An Introduction to R](https://cran.r-project.org/doc/manuals/r-release/R-intro.html);
  [R FAQ 7.31](https://cran.r-project.org/doc/FAQ/R-FAQ.html#Why-doesn_0027t-R-think-these-numbers-are-equal_003f)
  (anchor *to check*).
- R reference pages (stat.ethz.ch R-devel manual or the installed help):
  [`Rscript`](https://stat.ethz.ch/R-manual/R-devel/library/utils/html/Rscript.html),
  [`source`](https://stat.ethz.ch/R-manual/R-devel/library/base/html/source.html),
  [`Startup`](https://stat.ethz.ch/R-manual/R-devel/library/base/html/Startup.html),
  [data-frame extraction](https://stat.ethz.ch/R-manual/R-devel/library/base/html/Extract.data.frame.html),
  [`install.packages`](https://stat.ethz.ch/R-manual/R-devel/library/utils/html/install.packages.html),
  [`.libPaths`](https://stat.ethz.ch/R-manual/R-devel/library/base/html/libPaths.html),
  [`detectCores`](https://stat.ethz.ch/R-manual/R-devel/library/parallel/html/detectCores.html).
  (*To decide at drafting:* link these or the CRAN-hosted manuals; both
  are R Core's.)
- [Bioconductor](https://bioconductor.org) and its [install
  page](https://bioconductor.org/install/); [DESeq2 landing
  page](https://bioconductor.org/packages/DESeq2/) and vignette (input
  section); edgeR reference manual (fractional counts, one sentence).
- [tidyverse](https://www.tidyverse.org), [ggplot2](https://ggplot2.tidyverse.org)
  (incl. the [`ggsave` reference](https://ggplot2.tidyverse.org/reference/ggsave.html)),
  [dplyr](https://dplyr.tidyverse.org), [readr](https://readr.tidyverse.org),
  [reprex](https://reprex.tidyverse.org).
- Quarto: [computations with R](https://quarto.org/docs/computations/r.html),
  [project execution and working directory](https://quarto.org/docs/projects/code-execution.html),
  [Quarto in VS Code](https://quarto.org/docs/tools/vscode.html).
- VS Code R extension: the maintained documentation site (the old
  Getting Started wiki now points there; *update the link at
  drafting*), [vscode-R on GitHub](https://github.com/REditorSupport/vscode-R),
  [languageserver](https://github.com/REditorSupport/languageserver).
- conda-forge and bioconda pages for `r-base`, `r-ggplot2`,
  `bioconductor-deseq2` (*to check* URLs).
- [nf-core/test-datasets](https://github.com/nf-core/test-datasets)
  (`countFile.tsv` at the pinned commit, via `testdata-page`).

## Further reading (candidates)

To verify with scite and fetch BibTeX from the DOI before adding:

- Wickham, Çetinkaya-Rundel, and Grolemund (2023), *R for Data Science*,
  2nd ed. (O'Reilly; free at r4ds.hadley.nz): the tidyverse route, for
  depth on data frames and ggplot2.
- R Core Team, *An Introduction to R*: the official manual; base R
  types, indexing, and functions.
- Software Carpentry, *R for Reproducible Scientific Analysis*
  (swcarpentry.github.io/r-novice-gapminder): a hands-on lesson on the
  same ground; official Carpentries.
- Huber et al. (2015), "Orchestrating high-throughput genomic analysis
  with Bioconductor", *Nature Methods* 12: 115–121
  (doi:10.1038/nmeth.3252): what Bioconductor is and why it exists.
- Love, Huber, and Anders (2014), "Moderated estimation of fold change
  and dispersion for RNA-seq data with DESeq2", *Genome Biology* 15: 550
  (doi:10.1186/s13059-014-0550-8; series key `love2014moderated`):
  only as the citation for DESeq2's count input; the method is
  Transcriptomics.
- Buffalo (2015), *Bioinformatics Data Skills*, chapter on R
  (`buffalo2015bioinformatics`, already in `references.bib`; chapter
  number *to check*).

## Austin's notes

-

## Decisions (Austin, 2026-11-24)

Taken through an interactive selection the same day; six followed the
proposal, two did not (1 and 3).

1. **R packages: core set plus `r-httpgd` and `r-reprex`** (Austin added
   the two extras). To add to `setup/pixi.toml`: `r-ggplot2`, `r-dplyr`,
   `r-readr`, `r-tibble`, `r-tidyr` (for §10's `pivot_longer()`;
   *to check* whether dplyr already pulls it in), `r-rmarkdown`,
   `r-knitr`, `r-languageserver`, `r-httpgd`, `r-reprex`, `quarto`, and
   `r-later` (added 2026-12-03: the VS Code R extension's `sess`
   package needs it, and without it R tries to compile it; see Open
   questions). Each
   is published for the three platforms (*checked* 2026-11-24 on
   anaconda.org), which does not prove the combined R-4.4 manifest
   solves. Before release: solve on all three platforms, smoke-test
   (`library()` each, render a toy report), measure download size, `du
   -sh .pixi`, and file count (Chapter 2's rule), then publish and re-tag
   `setup-url`. §2 now uses httpgd for the plot pane and §8 demonstrates
   `reprex`. Readers are shown `pixi add` but not asked to run it, so
   their lock stays the book's.
2. **DESeq2 and Rsubread are author-only** (as proposed): used by
   `scripts/ch12_count_tables.R` to make the supplied tables and to
   capture the error; not in the reader's environment.
3. **Tidyverse first** (Austin; the plan proposed base R first). With
   the follow-up choice **"tidy tables, base for the matrix"**: readr
   and dplyr for reading, selecting, filtering, and writing tables
   (`read_tsv()`, `select()`, `filter()`, `arrange()`, `write_tsv()`;
   gene IDs stay a column); base R where count matrices need it
   (`column_to_rownames() |> as.matrix()`, the count checks,
   `colSums()`/`rowSums()`, `m[ , ]`), because that is what DESeq2 and
   other Bioconductor code expect. §10 becomes "reading base R" for
   recognition. What changed in the plan: §4 (`read_tsv()`, column
   specification, tibble, the matrix step), §5 (dplyr verbs first;
   `filter()` drops `NA` rows silently, base `[` adds `NA` rows; a
   tibble's `$` warns instead of partial-matching; `write_tsv()`), §6
   plot reads with `read_tsv()`, §10, `fig-r-indexing` (now a dplyr
   pipeline, last step contrasting the two `NA` behaviours),
   `fig-r-structures`, `fig-na-filter`, `tbl-select-filter` (replaces
   `tbl-indexing`), `tbl-read-functions`, `tbl-base-vs-tidy`, the
   `filter-drops-na` misconception, two self-checks, and exercises 1,
   4, 5, and 7. New behaviour checked on the laptop (readr 2.2.0, dplyr
   1.2.1): `filter()` returned 2 of 4 toy rows with one `NA` dropped;
   base `[` on the same tibble returned 3 rows; `cf$WT` warned
   ``Unknown or uninitialised column: `WT`.``; `select()` of a missing
   column stopped with ``Can't select columns that don't exist.``
4. **Report paths: the reader's `_quarto.yml` with `execute-dir:
   project`** (as proposed).
5. **Executed R in the book from this chapter on, with `freeze`** (as
   proposed); the build procedure in *Code* goes into the book's README
   when the chapter is drafted. The book build therefore needs R with
   readr, dplyr, tibble, and ggplot2 whenever a frozen page changes.
6. **Book-made tables through a new pinned `bookdata-url`** (as
   proposed): `data/derived/` in this book's repo, a release tag like
   `setup-url`, with `count_samples.tsv` alongside; `data/README.md`
   keeps the upstream MIT/GEO terms and credit (exact wording *to
   confirm* with series `PLAN.md` §7a).
7. **`src/04_count_summary.R`** (as proposed; matches Chapter 13's
   `05_read_quality.py`). Chapter 13's open question 1 can be closed to
   match.

## Decisions (Austin, 2026-12-09): catch-up script

Taken through an interactive selection; Austin followed the proposal
on 1 and 2 and chose differently on 3.

1. **The catch-up script copies the book-made tables from the
   snapshot.** `gene_counts.tsv`, `deseq2_results.tsv`, and their
   `checksums.md5` go in `setup/snapshots/ch12/data/counts/` and are
   copied like every snapshot file, from the same pinned setup URL.
   The chapter text still has readers download them from
   `bookdata-url` (*Decisions* 6). The repo then holds two copies;
   the `md5` rows in `snapshots/index.tsv`, checked by
   `tests/check-setup.R` against the checksums the chapter prints,
   keep them identical. No manifest rows and no new source in the
   script.
2. **The script does not make `results/library_sizes.*`.** No later
   chapter reads them so far. If a later chapter's plan needs them,
   add a run step then, beside the `run_all.sh` step.
3. **The script replaces an older book version of `pixi.toml` and
   `pixi.lock`, with a backup.** It already does this for snapshot
   files (`older_book_version()`), without a backup, and Chapter 2
   already promises it ("a file you never touched … is brought up to
   date"). For the environment pair:
   - The script keeps the MD5s of every pair the book has published
     (a small `setup/env-versions.tsv`: tag or date, MD5 of
     `pixi.toml`, MD5 of `pixi.lock`), added to whenever the pair
     changes.
   - **Both** files match one older row: copy them to `pixi.toml.bak`
     and `pixi.lock.bak` (overwriting an earlier `.bak`), put the
     book's pair in place, and report `+ pixi.toml, pixi.lock updated
     to the book's (yours matched an older book version; saved as
     pixi.toml.bak, pixi.lock.bak)`. Then `pixi install --locked` as
     now.
   - Anything else (edited by hand, `pixi add` by the reader, a mixed
     pair): kept, with today's `!` line and hint.
   - The `.bak` files are in the book folder, so `.gitignore` gains
     `*.bak` (the snapshot `.gitignore` changes, and the script's
     `.gitignore` check then asks older readers to add the line).
   - `tests/catchup/states.sh` gains a case for each branch: older
     pair replaced with backups; edited pair kept; mixed pair kept.
   - Chapter 2's *What it never does* paragraph adds one clause on
     the backups; `setup/README.md` documents `env-versions.tsv` in
     *Adding a chapter*.

## Draft (2026-12-09)

First draft written: `chapters/12-r-essentials.qmd`, twelve SVGs (two
stepped: `r-indexing`, `clean-session`), the `fig-na-filter` Observable
JS figure, and the executed plot `fig-library-sizes`. What was done, and
where the draft differs from this plan:

- **Environment.** The R packages of *Decisions* 1 are in
  `setup/pixi.toml` as a feature `r` used only by the default
  environment (`[environments] default = ["r"]`). Adding them to the
  default feature directly made the `tools` environment re-solve and
  drop bcftools to 1.24 and fastp to 1.3.6 (Appendix B's versions);
  with the separate feature, `tools` is unchanged. Locked: R 4.4.3,
  ggplot2 4.0.5 (4.0.4 at the checks), dplyr 1.2.1, readr 2.2.0, tidyr
  1.3.2, knitr 1.52, rmarkdown 2.32, reprex 2.1.1, languageserver
  0.3.22, httpgd 2.1.4, later 1.4.8, Quarto 1.11.9. The final lock
  (with Quarto) installed on the Intel Mac takes 1.7 GB, 24,312 files
  (the checks measured 23,639 before Quarto was added); Chapter 2 and Appendix A now quote
  the Linux measurement from the checks (1.9 GB, ~24,600 files).
  `setup-url` still points at `main`; re-tag when the environment is
  released.
- **Tables.** `scripts/ch12_count_tables.R` (pinned commit) regenerated
  both tables in a scratch author environment (Rsubread 2.20.0, DESeq2
  1.46.0, R 4.4.3). `gene_counts.tsv` is byte-identical in size to
  Chapter 1's measurement (2,834 bytes), and `deseq2_results.tsv` is
  12,655 bytes (Chapter 1 says 12.7 kB: unchanged). 124 × 5; 17 genes
  with no counts; 18 `padj` `NA` (all also `pvalue` `NA`); 4 genes with
  `padj < 0.05`, so `filter()` 4 rows and the bare bracket form 22.
  The illustrative 11/31/20 numbers stay in one self-check, which is
  hypothetical.
- **`count_samples.tsv`** columns: `sample`, `runs`, `geo_samples`,
  `layout` (`paired`/`single`, as counted), `source` (`nf-core test
  fixture`); merged labels list both runs and both GSM IDs, separated by
  commas. Closes the open question below.
- **VS Code (§2):** `.vscode/settings.json` (after the draft review:
  `r.consolePath`, `r.executablePath`, `r.plot.backend`; the old
  `r.rterm.*`/`r.rpath.*`/`r.plot.useHttpgd` only for an extension
  older than 3.0) **and** a project `.Renviron`
  with `R_LIBS_USER=NULL`, as the open question recommended. Neither is
  in the catch-up snapshot (editor setup, and §2 is optional); *to
  decide* whether Chapter 13 should add them.
- **Executed chunks** need two chapter-level settings: `message: true`
  and `warning: true` (the book default hides them, which would hide
  `read_tsv()`'s column specification) and `df-print: default` (the
  theme prints data frames as kable tables, which would hide the tibble
  output the text describes). A hidden setup chunk copies
  `data/derived/` and Chapter 10's `samples.tsv` into a temporary
  project and sets knitr's `root.dir`, so chunks run as printed.
  Render procedure in the book's `README.md`; `_freeze/` committed.
- **`countFile.tsv` and the DESeq2 error** are shown as captured
  output (not executed), so the build does not download. The DESeq2
  error was recaptured with DESeq2 1.46.0: same message and `Calls:`
  line.
- **Script:** as planned, about 70 lines. The incomplete-metadata,
  decimal-table, and four broken-copy messages are captured in the
  chapter. Broken copy (a) misspells a *use* of `counts` (`nrow(countz)`)
  so the message names `countz`.
- **Report:** the image uses a Markdown path (`../results/…`), relative
  to the `.qmd`, while chunks run from the project folder; the chapter
  says so. `.gitignore` gains `.quarto/`, `reports/*.html`, and `*.bak`.
- **Catch-up script:** `LAST_KNOWN` 13; snapshot `ch12/`; data/counts made
  read-only by a step; `reports` and `_quarto.yml` in the first commit;
  the environment pair replaced with backups when it matches an older
  row of the new `setup/env-versions.tsv` (every published pair, from
  git history; `check-setup.R` checks that the last row is the current
  pair). Because the reader's project now has its own `_quarto.yml`,
  the script's "this is a clone of the book" refusal now looks for
  `type: book`. `states.sh` has three new cases (older pair replaced,
  edited pair kept, mixed pair kept).
- **Not done here:** the cluster job (§10, exercise 6) was not run with
  the real script; its MD5 (`0e792342…`) is from the laptop. The VS Code
  steps are as checked by hand on 2026-12-03/05, not rechecked with the
  final settings file. `fig-na-filter` was checked only in the rendered
  page's source, not clicked through in a browser.

## Draft review response (2026-12-09)

`reviews/chapter_12_codex_review.md` (Codex, on `cb1e4d1`). All five
findings accepted, and every teaching point:

1. **Report listings ran as chunks.** Both listings now use Quarto's
   `{{r}}` escape; `_freeze/` rebuilt (the stray `count-distribution`
   plot is gone). The listing copied from the rendered HTML equals the
   catch-up snapshot and, rendered after runs with `min_count` 10 and 1,
   shows 69/60/66/69/79 and 95/87/94/90/98. `check-setup.R` reads
   `{{r}}` as `{r}` when comparing blocks.
2. **Four snapshot files were never committed** (the snapshot's own
   `.gitignore` ignores `data/`): committed with `git add -f` in
   `c9dc82d`; `check-setup.R` now fails for any ignored, untracked
   snapshot file. CI's Chapter 13 job had failed on exactly this.
3. **Cluster route:** five numbered steps; `pixi install --locked` and
   `mkdir -p results logs` in the interactive job before the test;
   Exercise 6 names them; the matching MD5 is a check to perform.
   Still not run on a cluster.
4. **Script contract:** check order stated (two checks on `counts`, one
   on `m`); what the label checks establish, and that order is separate
   (DESeq2 1.46.0 checked: it stops on a shuffled `colData`); each
   output protected on its own, render after both `wrote` lines; the
   argument changes only the input. Script uses `meta[["sample"]]`
   (same output, same MD5).
5. **VS Code:** extension 3.0.0 (2026-09-27) renamed the settings
   (`r.consolePath`, `r.executablePath`, `r.plot.backend`; old names
   deprecated, new ones win when both are set, per its CHANGELOG and
   settings wiki). The chapter now uses the new names, with a full
   file that adds the old ones for 2.8.5 (Ceres's code-server 4.17;
   Appendix A now says how to install it). Two files named; save
   `try.R`; three separate checks (terminal path, completion, plot);
   Quarto Preview qualified. **The new names are not yet checked by
   hand** in VS Code.

Teaching points: the minimum route lists what the check needs; a
`ch12/setup.R` reset recipe opens the Exercises; Exercise 5 says there
is nothing to commit after setting `min_count` back; the decimal check
runs on `cf_m` (captured: `TRUE`, `FALSE`; 80 of 85 values
fractional); `install.packages()` goes to `.libPaths()[1]` (text,
caption, and `package-routes.svg`); a which-R check comes before
blaming an old manifest; `slice_max()` ties qualified; reprex output
fenced with four backticks; *license*, *labeled*, `summarize()`; the
DESeq2 direction stated as RAP1_UNINDUCED relative to WT.

## Open questions

- VS Code R extension: the exact workspace settings for macOS,
  Linux/WSL, and Remote-SSH that make both the R terminal and the
  language server use the pixi R; which plot backend the default
  route uses.
- Whether Open OnDemand's RStudio on Ceres, Atlas, and Nova can use the
  project's pixi R; if not, Appendix A says so and the chapter keeps
  RStudio to the comparison row. **Checked 2026-12-01–03: no.** All
  three offer only site R builds (Nova 4.5.1/4.4.1/4.2.2; Ceres
  4.5.3/4.4.2/4.3.1; Atlas 4.4.3/4.5.1), with a personal library in
  home; pixi works only from RStudio's Terminal.
- `count_samples.tsv` columns: how to show the two merged labels
  (`WT_REP1`: SRR6357070 + 071; `RAP1_UNINDUCED_REP2`: SRR6357074 +
  075) and the counted layout (paired for three labels, single-end for
  two) without inventing biology.
- **An old user R library breaks the pixi R (found 2026-11-30 on the
  Intel Mac).** If a reader once used a CRAN R of the same minor
  version (4.4), `~/Library/R/x86_64/4.4/library` (Linux:
  `~/R/x86_64-…-library/4.4`) exists, R's default `R_LIBS_USER` puts
  it **first** in `.libPaths()` inside `pixi run`, and packages load
  from there: on Austin's Mac its old `rlang` made the pixi R segfault
  (`quarto check knitr`, the first tidyverse load), and ggplot2 came
  out as 4.0.0, not the environment's 4.0.4. With `R_LIBS_USER=NULL`
  everything works. Options: (a) set `R_LIBS_USER` in the book's
  `pixi.toml` (`[activation.env]`, e.g. to a value that disables it),
  so the environment ignores user libraries; (b) teach it in §6 as the
  pitfall's real form, with the `.libPaths()` check and the fix.
  Recommendation: (a) plus a short §6 note. Details in
  `chapter_12_checks.md` §1.1 result.
  **Done for (a), 2026-12-01:** `setup/pixi.toml` now has
  `[activation.env] R_LIBS_USER = "NULL"`; on the Intel Mac
  `.libPaths()` then shows only the environment's library and ggplot2
  loads as 4.0.4. The lock file is unchanged. Still to write: the
  short §6 note (why `.libPaths()` shows one folder, and that
  `install.packages()` goes into the environment).
- **`pixi add` does not install at once in the book environment (found
  2026-12-01 on WSL, confirmed on the Intel Mac, pixi 0.84.2).** With
  two environments in `pixi.toml` (default + Appendix B's `tools`),
  `pixi add` only updates `pixi.toml` and `pixi.lock`; the packages
  arrive with the next `pixi run` or `pixi install`. With one
  environment it installs at once. §6's route ("`pixi add r-<name>`,
  restart R") works if R is restarted with `pixi run`; probably not
  in an already-open `pixi shell` (not tested). Options: say "`pixi add`, then
  `pixi install`" wherever readers add a package (also Chapters 2 and
  13), or note that the first `pixi run` installs.
  *Decided (2026-12-09, with Chapter 13):* "`pixi add`, then `pixi
  install`" wherever readers add a package. Done in Chapter 2's
  `tbl-pixi-commands`.
- **One MD5 across chips (found 2026-12-01).** §3.3's table MD5
  `8608647f…` matches on the Intel Mac, Nova, Ceres, and WSL, but the
  M1's Block D sums differ in the last digit (`…602` vs `…601`), so
  arm64 would not match. Do not promise one MD5 for every machine, or
  round the written values (or compare values, not MD5s).
- **VS Code R extension now needs `sess` and `later` (found 2026-12-03
  on Atlas).** The current REditorSupport release asks to install a
  bundled `sess` package to attach its session watcher. sess imports
  `later`, which the book environment lacks; R then tries to build
  `later`/`Rcpp` from CRAN source and fails with
  `x86_64-conda-linux-gnu-c++: command not found`. The environment
  does have that compiler (Chapter 11 says so; `pixi.lock` lists
  `gxx_linux-64` for the default environment), so the R terminal
  probably ran without the environment's `PATH` (cause *to recheck*
  on Atlas). The extension then refuses to send code. Adding
  `r-later` (conda-forge) and installing sess by hand still left the R
  terminal hanging at startup on Atlas; only `"r.sessionWatcher":
  false` made Cmd-Enter work, at the cost of the plot viewer (plots go
  to `Rplots.pdf`). Nova on 2026-12-01 did not ask for sess.
  **Decided 2026-12-03:** `r-later` joins Decision 1's list. Still to
  do: retest on a laptop
  (Remote-SSH or local), where the session watcher may work once
  `later` is there; and whether §2's settings need
  `r.sessionWatcher`. Ceres's code-server is too old for any current
  R extension (only 2.8.5 by hand). Details: `chapter_12_checks.md`
  4.2.1 and 4.3.1.
  **Laptop retest 2026-12-03 (Intel Mac, VS Code 1.143.1, extension
  3.4.0):** with `r-later` present, sess installs with no compiler and
  connects, and the session watcher works (plots in an "R Plot" tab).
  So `r.sessionWatcher` is not needed locally. But first R
  **segfaulted**: VS Code starts the `.pixi` R directly, without
  pixi's activation, so `R_LIBS_USER = "NULL"` from `pixi.toml` never
  applies, the old CRAN user library (`~/Library/R/x86_64/4.4/library`)
  comes first, and its `systemfonts` crashes conda's R (both sess's
  `requireNamespace("httpgd")` and the language server). A project
  `.Renviron` containing `R_LIBS_USER=NULL` fixed both.
- **Project `.Renviron` for VS Code (found 2026-12-03).** Should
  Chapter 2 (or §2 here) add a one-line `.Renviron`
  (`R_LIBS_USER=NULL`) to the project beside `.vscode/settings.json`?
  It covers every R started in the folder, with or without `pixi run`.
  Costs: one more file to explain, and R then skips the reader's own
  `~/.Renviron` in that folder. Alternatives: run R through `pixi run`
  from a terminal profile (the language server would still start R
  directly), or tell readers with an old CRAN library to rename it.
  Does the same happen on Linux/WSL with `~/R/…-library/4.4`? Check
  on WSL (§2.2) and on Nova OnDemand (Nova's VS Code worked, but its
  user library may have been empty).
  **WSL checked 2026-12-05** (`chapter_12_checks.md` Result 2.2.1):
  no user library there, so no problem; VS Code worked with only
  `.vscode/settings.json`. The crash needs an old library from a
  non-pixi R, which Ubuntu readers have only if they once installed
  R and packages with `apt`/CRAN. Nova still unchecked.
- **▷ in VS Code runs `source()` without echo (found 2026-12-05,
  WSL).** The R extension's ▷ button types `source("…/try.R")`, so a
  ggplot at the end of a script is never drawn (no error).
  **Ctrl + Shift + Enter** (Run Source with Echo) draws it. Say this
  in §2 where readers first run a script in VS Code, and/or wrap
  plots in `print()` in the chapter's scripts. (Check whether the
  same holds on the Mac; very likely, same extension.)
  *Done in Chapter 2 (2026-12-09):* its *Keys and buttons* tip gives
  {{< kbd Cmd-Shift-Enter >}} (Run Source with Echo) for R and ▷ for
  Python; §2 repeats it where readers first run a script. Check the
  Mac key at drafting.
- **The R extension runs in every WSL folder.** Opening a folder with
  no R settings (e.g. a Python-only folder) gives "R Language Server
  client: couldn't create connection to server". Not a problem
  inside the book's one project; mention only if readers ask, or in
  troubleshooting.

## Checks to capture

Run once Decision 1 is in, on the laptop with `pixi run` (macOS) and in
WSL; the cluster lines on Nova and one SCINet site. **End to end in a
clean project copy first:** download and verify inputs, run the
summary, inspect TSV and PNG, change `min_count`, rerun, re-render, and
show that the report reflects the change.

1. Write `scripts/ch12_count_tables.R` from the Chapter 1 script, using
   the **pinned** commit; regenerate `gene_counts.tsv` and
   `deseq2_results.tsv`; record package versions, size, MD5, SHA-256,
   dimensions, column totals, all-zero genes, `NA`s in `padj`, rows
   with `padj < 0.05`; reconcile Chapter 1's numbers if they differ.
2. `countFile.tsv` checksums; `str()`; the DESeq2 error with the full
   `Calls:` line (annotation columns removed, five-row sample table).
3. Every console block in §1–§9 recaptured with the book's R 4.4,
   including `Rscript` auto-printing, the syntax-error-after-output
   case, `$` partial matching, recycling with and without warning, and
   `NA & FALSE`.
4. `src/04_count_summary.R`: runs with `Rscript --vanilla`; each check's
   stop message (incomplete metadata copy, a text column, a decimal, a
   negative value); output files and checksums; the `min_count` change
   (does `genes_ge_min_count` rise?); the path argument from the
   project root; rerun replaces outputs; `file.rename()` failure path;
   `chmod +x` route inside `pixi shell`.
5. The four §8 breakages, exact messages (including `could not find
   function "ggplot"`), and whether any output was written before
   each error.
6. VS Code: `r.rterm.*` and `r.rpath.*` set per workspace; `R.home()`,
   `find.package("languageserver")`; Ctrl/Cmd-Enter; default
   `--no-save --no-restore`; plot pane; Esc vs Ctrl-C to cancel a `+`
   line; on WSL and Remote-SSH, and an OnDemand VS Code session.
7. The reader's `_quarto.yml` with `execute-dir: project`; `quarto
   render reports/count_summary.qmd`; HTML self-contained when copied
   away; renders in a new R process.
8. `.libPaths()` and `find.package("ggplot2")` inside and outside `pixi
   run`; what `install.packages()` would target inside the pixi R
   (read the first `.libPaths()` entry and whether it is writable; do
   not actually install); `sessionInfo()`.
9. `read_tsv()` on a `.gz` copy; the `pivot_longer()` reshaping for the
   optional distribution plot.
10. Cluster: `jobs/04_count_summary.sbatch` on Nova (and Ceres with
    `--account`), after `rsync` of the new files: `sacct`, log,
    `md5sum` against the laptop result; inside a 2-CPU job print
    `parallel::detectCores()` and `SLURM_CPUS_PER_TASK`.

## Review response (2026-11-24)

Response to `chapter_12_codex_review.md`. Every factual claim in the
review was re-run here before changing the plan (`Rscript`
auto-printing, a syntax error after earlier output, `$` partial
matching, `NA & FALSE`, `NA | TRUE`, recycling without a warning; all
reproduced with R 4.5.3), and Chapter 13's plan was read to confirm its
files and script number. All five corrections and the additions were
accepted:

1. **`Rscript` behaviour:** it prints visible top-level values;
   `source()` does not; a syntax error stops `Rscript` only after
   earlier expressions have run. §1, §8, exercise 1, `tbl-r-run-modes`,
   and the figures changed; "nothing remembered" became "does not
   inherit your console's objects"; the fresh-run check is `Rscript
   --vanilla`; "first `Error in` line" became "first useful line".
2. **Metadata:** `samples.tsv` stays the project's run table; a new
   `data/meta/count_samples.tsv` describes the count columns as fixture
   metadata (`tbl-two-metadata`). The label checks add duplicates and
   missing IDs, a shuffled toy shows that membership is not order, and
   a new misconception `membership-means-matched` names it. Exercise 2
   uses an incomplete scratch copy, so it repeats; the chapter no
   longer depends on Chapter 10's extra runs.
3. **Counts:** the requirement is now DESeq2's usual constructor, not
   "count-based tools"; edgeR's different rules get one sentence;
   tximport is described as working from the original quantifier
   files; the DESeq2 story moved from the types section to after
   readers have read a numeric table (§4); the example removes both
   annotation columns; the count checks cover empty, non-numeric,
   missing, infinite, negative, and non-whole values.
4. **Summary step:** a worked `colSums()`/`rowSums()` section on a 2 × 2
   toy, then the real table (`fig-row-col-sums`); `write.table()`
   arguments explained; the column is `genes_ge_min_count` with
   `min_count` in the file; "can only stay the same or rise"; the plot
   axis is "Sum of gene counts" with a caption on the mixed fixture;
   the `awk` check names its column.
5. **Report:** it reads the script's TSV and PNG instead of redoing the
   analysis; the reader's `_quarto.yml` with `project: execute-dir:
   project` is supplied; no cache or freeze in the report; exercise 5
   proves the report follows a changed setting.
6. **Indexing details:** R counts from 1; `[` vs `[[`; `drop = FALSE`;
   `$` partial matching; `read.delim()` returns a data frame; row
   names are labels; `as.matrix()` only after checking types;
   recycling without a warning; "atomic vector"; factors as an aside.
7. **Packages and conventions:** `::` and what `library()` does;
   `install.packages()` targets the first writable `.libPaths()` entry
   (possibly the pixi environment itself), with `find.package()` as the
   check; Bioconductor releases "made for a matching R version"; the
   `>`, `[1]`, and `+` prompts in §1; tolerance wording for floats
   ("computed decimals often need a tolerance"; `all.equal()` is not a
   row filter); "many operations pass `NA` on"; `&`/`|` vs `&&`/`||`;
   one canonical safe filter (`!is.na() &`).
8. **Order:** reorganised into one path to one product (§1–§9), with
   base R vs tidyverse, the cluster route, and cores moved to §10;
   reference tables marked as such; `fig-r-indexing` corrected to six
   steps; a fixed worked answer for the `NA` filter.
9. **Practical details:** VS Code's `r.rterm` vs `r.rpath` and the
   `R.home()`/`find.package()` checks; httpgd optional; shebang first
   in the script; `mkdir -p results`; the argument run from the
   project root with a full path; temporary file in the same folder
   and a checked `file.rename()`; `ggsave(plot = p)`; the optional
   distribution plot gets supplied reshaping; R and cores reworded,
   the self-check says "suppose it returns 96"; the cluster job reuses
   Chapter 10's pattern and needs `rsync` first; `reprex` described
   correctly (file input, no clipboard needed); the `freeze`
   procedure written out; licence wording keeps the upstream terms;
   regeneration from the pinned commit, reconciling Chapter 1 if
   needed; the mirror promise to Chapter 13 removed (*Parallel with
   Chapter 13*), and `decimals-compare-exactly` replaced by Chapter
   13's `float-equals`.

**Where this plan differs from the review (minor):**

- **"Install a package" is not an assessed step.** The review suggests
  that readers actually add a package with pixi if installing stays a
  goal. The plan instead rewords the goal to "load and look up a
  package" and *shows* the `pixi add` route: a reader's own `pixi add`
  changes their `pixi.toml` and lock away from the book's, which every
  later chapter assumes. Chapter 23 is where readers change an
  environment on purpose.
- **Floating point keeps a small figure** (`fig-float-gap`) in the
  first pass, as a short aside; the review suggests moving such
  details out of the main narrative. Integer-range details and
  ties-to-even rounding were dropped from the narrative as the review
  suggests.
