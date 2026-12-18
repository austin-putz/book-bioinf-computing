---
title: "Alternatives boxes: plan"
subtitle: "Temporary plan, one step per session. Delete it (and its CLAUDE.md line) when every row of the status table is committed."
date: 2026-12-17
---

## Why this exists

Readers learn one tool for each job (readr, pandas, seqkit, STAR, …),
but their lab's code may use another (`fread()`, Polars, seqtk,
HISAT2). An **alternatives box** lets them read that code and tells
them what to check if they switch tools.

Demo page (layout A, approved 2026-12-17, after a Codex review of the
mock-up): `../book-bioinf-theme/example/alternatives.qmd`.

## Decisions (Austin, 2026-12-17)

1. **Layout A.** A callout that is always open. Under its title: one
   sentence naming the book's tool, then a table, then one **If you
   swap:** line. Add a short code box only where the syntax looks
   foreign (data.table's `[ ]` join). No language tabs and no collapsed
   box.
2. **One full box per job**, in the chapter that teaches the job in
   depth. Any other chapter or Part that meets the job gets one
   sentence naming the best-known alternatives and a link to the box.
   No box is repeated.
3. **A data.table box in Chapter 12**, beside `tbl-base-vs-tidy`.
4. **Alternatives are read-only.** They stay out of the book
   environment (`setup/pixi.toml`), so the catch-up script and its
   tests are unaffected. Every output or number shown is reproduced by
   a script in its own environment (see *Checking*, below).
5. **Start with Chapter 14 (reading) and Chapter 16 (STAR)**; Austin
   reviews both before the rest.

## The box: rules (go into STYLE-GUIDE §3 in step 1)

- Markup: `::: {.callout-note .alternatives icon=false}`, title
  `## Alternatives: <the job>` (e.g. "reading a table"). The theme
  draws a double edge and a ⇄ before the title.
- Place it after the book's own tool has been run and explained,
  never before. It counts toward the ~3 callouts per screen.
- Open with one sentence: "This book uses X. In other people's code
  you will also meet:"
- The table has a caption and a `tbl-alt-…` label, like every table.
  Columns:
  - **Same job in other code:** *In their code* (the actual call),
    *From* (language and package, linked to official docs), *What is
    different*. A terminal tool uses *Job*, *this book's command*,
    *In their code*.
  - **Choosing a tool:** *Tool*, *In place of X?*, *What is
    different*. Say plainly when a tool does a different job (Salmon
    does not replace STAR if you need a genome BAM).
  - At most ~5 rows. Longer tool lists: link to Appendix B.
- End with **If you swap:** one or two sentences giving a check
  readers can run on their own data, tied to something the chapter
  showed. State tool behavior only as tested on the stated file and
  versions (the Polars mistake: it does read `00123` as 123 when every
  ID looks like a number).
- Code inside a box follows STYLE-GUIDE §6 (transcripts, comments,
  package named in the comment).
- Official links only (CLAUDE.md, *Writing and visuals*).

## Checking

- One environment for all alternatives:
  `scripts/alternatives/pixi.toml` + `pixi.lock` (not the book's).
  It holds r-base 4.4, r-data.table, r-readr, r-dplyr, python 3.12,
  pandas, polars, seqtk, samtools 1.24, hisat2 (add more as needed).
  Not on readers' machines; MIT like all scripts.
- One script per chapter that shows any alternative:
  `scripts/chNN_alternatives.{R,py,sh}`. Run with
  `pixi run --manifest-path scripts/alternatives/pixi.toml …`, from
  the reader's project folder (`~/bioinf-computing`) as the chapter's
  other value scripts are. It prints every value or output the box
  shows and stops if one differs (same pattern as `scripts/ch16_values.sh`).
- Mac note: set `R_LIBS_USER=NULL` (old user library; see memory).
  Put it in that `pixi.toml`'s `[activation.env]`, as the book's does.
- Outputs verified on 2026-12-17 (Intel Mac, data.table 1.18.6.1,
  readr 2.2.0, R 4.4.3, pandas 3.1.2, Polars 2.2.0, seqkit 2.14.0,
  seqtk 1.5, samtools 1.24, HISAT2 2.2.3). Rerun them; do not copy
  them unchecked:
  - all-numeric IDs (`00123`): readr keeps text; base R, `fread()`,
    pandas, and Polars read integers. `ch14/ids.csv` (with `NA`, a
    space) reads as text in Polars, as integers in `fread()`;
  - `conditions[runs, on = "sample"]` gives the 5 rows of the
    left join; base `merge(..., all.x = TRUE)` sorts by `sample`;
  - seqkit, samtools, seqtk give `ACCCTCCATT` for `I:121-130`; seqkit
    writes `.fai` (`.seqkit.fai` only with `-f`);
  - `seqtk seq -r` reverse-complements; `seqkit seq -r` only reverses
    (`-p` complements);
  - HISAT2 on SRR6357070 (default settings, own index of `genome.fa`):
    80.33 % overall; read `SRR6357070.25017281` MAPQ 60 at 164478
    (STAR: 255). `samtools view -c -q 255`: STAR BAM 81,790, HISAT2
    0; `-q 60` on HISAT2: 79,498.

## Steps

One step per session. Each step starts after a `/compact` or in a new
session, with this prompt:

> Do step N of `plans/add_alternatives_claude.md`. Read only that file,
> STYLE-GUIDE §3 and §6, and the chapter sections the step names
> (find them with grep; do not read whole chapters). Draft, render,
> check in the browser, run the step's checks, and stop for my review
> before committing.

After Austin approves: commit (theme first, then the book), and
update the status table here.

### Step 1: the theme and the rules

- `../book-bioinf-theme`: move the mock-up's CSS into
  `_extensions/bioinf/bioinf-rules.scss` (callout section, after
  `.misconception`); check light and dark.
- STYLE-GUIDE §3: add the row to the callout table and the rules
  above. §5: note that `tbl-alt-` tables live in alternatives boxes.
- `example/alternatives.qmd`: turn the mock-up into the demo page
  (layout A only, one box of each kind: same job, choosing a tool,
  with code). Remove layouts B and C and the Part 3 list.
- Commit in the theme repo (local only, no remote). Copy into this
  book the way the last updates were made (`_extensions/bioinf/`,
  commit "Theme: alternatives callout from book-bioinf-theme <hash>").
- `../CLAUDE.md`, *Writing and visuals* → Callouts: add "alternatives"
  to the fixed vocabulary. This book's `CLAUDE.md`, *Files*: one line
  for this plan.
- Make `scripts/alternatives/pixi.toml` and its lock.
- Checks: theme example renders; `quarto render` of one chapter of
  this book shows no change.

Checklist (2026-12-17):

- [x] CSS in `bioinf-rules.scss`; light and dark checked
- [x] STYLE-GUIDE §3 row and rules; §5 note
- [x] `example/alternatives.qmd` reduced to the demo page (four
  boxes: same job, terminal tool, with code, choosing a tool)
- [x] `../CLAUDE.md` callout vocabulary; this book's `CLAUDE.md` line
- [x] `scripts/alternatives/pixi.toml` + `pixi.lock` (linux-64,
  osx-64; versions match *Checking*; sambamba, pyfaidx left out
  until a box needs them)
- [x] example renders; Chapter 14 HTML identical before and after
  the theme copy (apart from the stylesheet's file name)
- [x] Austin's review (approved 2026-12-17; Codex's review deleted)
- [x] commits: theme `c4ba585`, theme copy `0141c6d`, book files,
  series `CLAUDE.md`

### Step 2: Chapter 14, reading and joining (review gate)

- Box *Alternatives: reading a table* next to `tbl-reader-defaults`
  (§ *Identifiers, column types, and missing tokens*). Rows: base
  R, `fread()`, `pd.read_table()`, Polars. If you swap: declare the
  ID column as text (`colClasses`, `dtype`, `schema_overrides`), then
  check its type, values, and column names before a join.
- Box *Alternatives: joining two tables* after *Inner and left
  joins*. Rows: base `merge()`, data.table, Polars (with
  `maintain_order="left"`). One transcript:
  `conditions[runs, on = "sample"]` only. If you swap: unmatched keys,
  extra rows, row order; line up with a count matrix by name.
- `tbl-read-write-tables` *Reference* paragraph: point to the box
  instead of naming `fread()` and Polars again.
- `scripts/ch14_alternatives.R` and `.py`.
- Checks: `quarto render chapters/14-tabular-data.qmd`; browser (both
  boxes, light and dark, no table overflow, ≤3 callouts per screen);
  the scripts pass; `make check`.
- **Stop. Austin reviews before step 3.**

Checklist (2026-12-17):

- [x] *Alternatives: reading a table* (`tbl-alt-read`), after the
  import-schema tabset (it follows the schema, so *If you swap* can
  point back to it); rows base R, `fread()`, `pd.read_table()`, Polars
- [x] *Alternatives: joining two tables* (`tbl-alt-join`), after
  `tbl-join-types`; rows `merge()`, data.table, Polars; one
  data.table transcript; *If you swap* links the order section (new
  id `sec-tabular-data-order`)
- [x] *Reference* paragraph points to `tbl-alt-read`
- [x] `scripts/ch14_alternatives.R` and `.py` pass. They write the
  toy files to a temporary folder themselves, so they need no
  project folder (simpler than the *Checking* section's plan)
- [x] Chapter 14 renders without warnings; browser: both boxes in
  light and dark, tables fit (678 px in 693), one other callout
  within a screen of each, refs resolve
- [x] `make check` passes
- [x] Austin's review (approved 2026-12-17)
- [x] commit
- [x] Rule learned (Austin: yes): STYLE-GUIDE §3 now says to show only
  the recognizable part of a command in a cell and to set cramped
  column widths with the separator row's dashes (theme repo).

### Step 3: Chapter 16, STAR (review gate)

- Box *Alternatives: aligning RNA-seq reads* after the alignment
  script has run (§ *Make a BAM to study*). Rows: HISAT2, minimap2
  `-ax splice`, Salmon and kallisto, BWA and Bowtie2 (no). If you
  swap: that tool's own index, and look up its MAPQ scale before
  filtering (link to the MAPQ section).
- In the MAPQ section (near the misconception "MAPQ 255, or MAPQ ≥
  30, …"): the HISAT2 example as text, with the numbers.
- Optional, Austin to say: after *Sorting and indexing*, a short
  box comparing `samtools sort` with Picard `SortSam` and `sambamba
  sort` (check: output coordinate-sorted, index built from that BAM).
- `scripts/ch16_alternatives.sh`: builds the HISAT2 index in a
  temporary folder, aligns, and checks the numbers above.
- Checks as in step 2.
- **Stop. Austin reviews; adjust the rules in STYLE-GUIDE if the two
  boxes taught us something, before step 4.**

Checklist (2026-12-17):

- [x] *Alternatives: aligning RNA-seq reads* (`tbl-alt-align`), at the
  end of *Make a BAM to study* (after its check). Kind: *choosing a
  tool*. Rows HISAT2, minimap2 (`-ax splice:sr`: minimap2 2.31 has a
  preset for short RNA-seq reads; `-ax splice` is for long reads),
  Salmon/kallisto (a different job), BWA/Bowtie2 (no). The Tool
  column shows only the start of each call; full calls wrapped badly
- [x] Tested, not remembered: BWA and Bowtie2 run on the chapter's
  spliced pair `SRR6357070.42692509`. BWA clips one mate (`78M23S`)
  and splits the other (`49S52M` + supplementary `50M51H`); Bowtie2
  leaves both unmapped. minimap2 gives `SRR6357070.25017281` MAPQ 60,
  range 0–60
- [x] MAPQ section: paragraph *One read, two aligners* before the
  misconception (HISAT2 MAPQ 60 vs 255; `-q 255` keeps 81,790 vs 0;
  `-q 60` keeps 79,498)
- [x] `scripts/ch16_alternatives.sh` passes (about 10 s; run from
  `~/bioinf-computing` after `src/08_align.sh`). minimap2, BWA,
  Bowtie2 added to `scripts/alternatives/pixi.toml`
- [x] Chapter 16 renders without warnings; browser: box in light and
  dark, table fits (678 px in 699), refs resolve. Chapter 16's later
  tables shift by one; no chapter types their numbers
- [x] `make check` passes; the six links return 200
- [x] Austin: yes to the optional sort box. *Alternatives: sorting
  and indexing a BAM* (`tbl-alt-sort`), at the end of §8 (after its
  check); terminal layout (Job / samtools / In their code). Tested:
  same 103,232 records and 13,267 in `I:164000-165000` from all three;
  tie order differs. Picard indexes only with `-CREATE_INDEX true`,
  as `out.bai`; sambamba indexes itself, as `out.bam.bai`. Name sort:
  `samtools sort -n` is natural order, Picard and sambamba `-n` plain
  text, like `samtools sort -N`
- [x] sambamba 1.0.1 segfaults on the Intel Mac and cannot share an
  environment with pyarrow 26 on linux-64: it has its own environment
  (`-e sambamba`) in `scripts/alternatives/pixi.toml`, and was checked
  on Linux in the official pixi container (command in the script's
  header; the script skips it where it does not run). Picard 3.5.0
  added to the default environment
- [x] Whole script passes on the Mac (sambamba skipped) and on Linux
  in Docker (all); render, browser (light and dark), `make check`
- [x] Austin's review (approved 2026-12-17)
- [x] commit

### Step 4: Chapter 12 (data.table) and Chapter 13 (Polars)

- Chapter 12: box *Alternatives: data.table code* after
  `tbl-base-vs-tidy` (§ *Reading base R*). Rows: keep rows, keep
  columns, add a column (`:=`), count per group. If you swap: `:=`
  changes the table itself. In `tbl-base-vs-tidy`, add `read.csv()`
  beside `read.delim()`; in `tbl-read-functions`, link to Chapter
  14's box.
- Chapter 13: the *Extension: Polars* paragraph links to Chapter 14's
  box.
- Script: extend `scripts/ch14_alternatives.R` or add
  `scripts/ch12_alternatives.R`.

Checklist (2026-12-17):

- [x] *Alternatives: data.table code* (`tbl-alt-datatable`, Table
  12.12) after `tbl-base-vs-tidy`. Layout: Task / Tidyverse (the book)
  / data.table (in their code). Rows keep rows, keep columns, sort,
  add a column (`:=`), count per group (`by =` keeps first-appearance
  order, dplyr sorts; `keyby =` sorts). A short transcript (the
  syntax looks foreign): the chapter's four genes, then `y <- x` and
  `:=` changing `x`. If you swap: `copy()`, check `names(x)`.
- [x] `tbl-base-vs-tidy`: `read_csv()` and `read.csv()` beside the TSV
  readers; the sentence before `tbl-read-functions` links to
  `@tbl-alt-read` (`read.csv()` was already in that table).
- [x] Chapter 13 *Extension: Polars* links to `@tbl-alt-read` and
  `@tbl-alt-join`.
- [x] New `scripts/ch12_alternatives.R` (run from `~/bioinf-computing`;
  needs the project's count table, so not folded into the Chapter 14
  script) passes. Found while testing: `:=` prints nothing only at the
  top level (inside `capture.output()` it prints).
- [x] Chapters 12 and 13 render without warnings; 0 unresolved
  references; box checked in light and dark; `make check` passes.
- [x] Austin's review (approved 2026-12-17)
- [x] commit

### Step 5: Chapter 15, seqkit and record readers

- Box *Alternatives: working with FASTA and FASTQ files* after the
  `.fai` example (§ *The `.fai` index*), plain FASTA in both region
  rows. Rows as in the mock-up. If you swap: `-r`.
- One sentence (not a box) after the Biostrings/Biopython tabs:
  ShortRead, pysam's `FastxFile`, pyfaidx, linked.
- `scripts/ch15_alternatives.sh`.

Checklist (2026-12-17):

- [x] *Alternatives: working with FASTA and FASTQ files*
  (`tbl-alt-seqkit`, Table 15.3) after the *Other tools, same index*
  paragraph, before *Index the shared reference, once*. The mock-up's
  five rows; the caption says each pair gave the same output on
  `genome.fa`, `toy.fa`, and SRR6357070's read 1. Job column narrowed
  with the separator dashes so every command fits on one line. If you
  swap: `-r`, checked on `toy.fa` (`s2` → `CC`, not `GG`).
- [x] One sentence after the tabs' header paragraph: ShortRead,
  pysam's `FastxFile` (splits the header into `.name` and `.comment`,
  as Biopython does; tested), pyfaidx. Links return 200.
- [x] New `scripts/ch15_alternatives.sh` passes. Found while testing:
  `seqkit seq -p` prints a `[WARN]` recommending `-t`, and `-t dna`
  swaps it for an `[INFO]`; output unchanged, so the box keeps the
  plain command. `seqkit fq2fa` and `seqtk seq -A` give the same bytes
  (101-base reads, one line each).
- [x] Chapter 15 renders without warnings; 0 unresolved references;
  box checked in light and dark; `make check` passes.
- [x] Austin's review (approved 2026-12-17)
- [x] commit (pushed)

### Step 6: Appendix B (FastQC) and the later chapters

- Appendix B: box *Alternatives: checking read quality* after the
  FastQC card (fastp, `seqkit stats -a`, NanoPlot, MultiQC). If you
  swap: raw or filtered reads, and how the number is calculated
  (link to Chapter 15's two averages).
- Chapter 26 stub: add "MultiQC and its alternatives (link to
  Appendix B)" to the planned topics, and the same in
  `PLAN_CHAPTERS.md`.
- Chapter 17: one sentence at the first overlap example linking to
  its bedtools / GenomicRanges / PyRanges summary row.
- Chapter 18: one sentence linking the Parquet examples to Polars
  `scan_parquet()` and Chapter 19's DuckDB.
- Chapter 20: a note after `tbl-ch20-read-routes`: `fastq-dump` in
  older scripts, and nf-core/fetchngs for many accessions (Chapter
  26).
- Check every statement against the tool's docs; no new outputs
  unless a script shows them.

Checklist (2026-12-18):

- [x] *Alternatives: checking read quality* (`tbl-alt-read-qc`, Table
  B.16) after the FastQC card's misconception, before the fastp card.
  Choosing-a-tool columns; rows fastp (yes, if you trim with it),
  `seqkit stats -a` (numbers only), NanoPlot (long reads; skips its
  length-against-quality plots on 101-base reads), MultiQC (a
  different job). If you swap: which reads (fastp's read 1 Q30 91.7 %
  before, 93.9 % after) and which average (NanoPlot 26.9 = seqkit
  `AvgQual` 26.89, probabilities; FastQC's per-read table peaks at 36,
  scores), linked to `@sec-fasta-fastq-averages`. The separator
  dashes did not set widths here, so the caption has
  `tbl-colwidths="[32,17,51]"`.
- [x] Chapter 26 stub: "MultiQC and its alternatives
  (@tbl-alt-read-qc)"; `PLAN_CHAPTERS.md` the same in words.
- [x] Chapter 17 (§5, after the first `intersect`): R and Python
  (end of the section, *overlaps* row of `tbl-ch17-commands`),
  pybedtools, BEDOPS (wants `sort-bed` first, from its docs).
- [x] Chapter 18 (after the two-column read): Polars
  `pl.scan_parquet()` reads only the columns a query uses, at
  `.collect()` (tested on a toy file: `PROJECT 2/3 COLUMNS`), and
  `@sec-databases-parquet`.
- [x] Chapter 20 (after `tbl-ch20-read-routes`): `fastq-dump`, replaced
  by `fasterq-dump` (NCBI wiki); without `--split-3`/`--split-files`
  it joins the mates (tested, SRA Toolkit 3.4.1: SRR3198504's first
  read 152 bases, 76 + 76). fetchngs was already linked at the end of
  the section, so the note points there.
- [x] New `scripts/appB_alternatives.sh` passes (NanoPlot 1.48.0 added
  to `scripts/alternatives/pixi.toml`). All new links return 200.
- [x] The five pages render without warnings; 0 unresolved references;
  box checked in light and dark; `make check` passes.
- [x] Austin's review (approved 2026-12-18)
- [x] commit

### Step 7: wrap-up

- Reread every box together: same voice, same columns, no box
  repeated, links work (`curl` each).
- `index.qmd` needs no change. `make check`; render the whole book.
- Delete this plan and its CLAUDE.md line; keep the rules in
  STYLE-GUIDE. Delete the scratch environment in the session's
  scratchpad if it is still there.

## Status

| Step | What | Status |
|:-----|:-----|:-------|
| 1 | theme, STYLE-GUIDE, CLAUDE.md, alternatives env | done 2026-12-17 |
| 2 | Chapter 14 (review gate) | done 2026-12-17 |
| 3 | Chapter 16 (review gate) | done 2026-12-17 |
| 4 | Chapters 12 and 13 | done 2026-12-17 |
| 5 | Chapter 15 | done 2026-12-17 |
| 6 | Appendix B; Chapters 17, 18, 20, 26 | done 2026-12-18 |
| 7 | wrap-up | to do |
