---
title: "Chapter 15 — Sequence formats: FASTA and FASTQ"
subtitle: "Chapter plan · core · agreed · drafted"
date: 2026-12-09
---

**Part:** IV — Data, formats, and references · **Label:** core ·
**Status:** drafted 2026-12-10 (`chapters/15-fasta-fastq.qmd`; *Drafting
notes* at the end). Agreed 2026-12-10 (final review the same day; topics
updated in `PLAN_CHAPTERS.md` and the chapter stub, misconceptions added
to `misconceptions.yml`). Plan drafted 2026-12-09. Cluster checks on Nova and Ceres
2026-12-10 (`chapter_15_checks.md`). Numbers marked
*checked* were run on the Intel Mac on 2026-12-09 with the reader's
book environment in `~/bioinf-computing` (seqkit 2.14.0, Python
3.12.16), on the pinned test files (`data/raw/SRR6357070_1/_2.fastq.gz`,
`data/ref/genome.fa.gz`; MD5s as in `data/README.md`), with practice
copies in a scratch folder, not in the reader's folder. Anything not
checked is marked *to check* and listed under *Checks to capture*.
Built on the Chapter 14 plan of the same day; checked against Chapter
14's draft (`chapters/14-tabular-data.qmd`, 2026-12-10; *Chapter 14
pass* at the end). All open questions decided by Austin on 2026-12-10 (*Decisions* near
the end); the plan text follows them. Revised 2026-12-09 after
`chapter_15_codex_review.md` (what changed
and why: *Review response* at the end; every testable claim re-run
first). Revised earlier the same day (Austin): every step with R or
Python code is an R | Python tabset, as Chapter 14's plan has it
(*Either language* below); the R and Python blocks were checked with
the repository's environment (`setup/pixi.toml`: R 4.4.3, dplyr,
readr; Python 3.12.16, pandas).

## From `PLAN_CHAPTERS.md`

- Which reference? Genome assemblies and versions; mixing builds by
  accident; chromosome naming (`chr1` vs `1`)
- FASTA structure; `.fai` index
- FASTQ structure
- Quality scores and Phred encoding (ASCII basics here only): every
  character is stored as a number; quality = character code − 33, so `B`
  is 33 and `F` is 37 (the characters in Chapter 1's file)
- Paired-end files
- Candidate template chapter (series `PLAN.md` §8)

**Proposed additions** (all inside existing topics; each one is a
promise made by a drafted chapter, listed under *What this chapter
builds on*):

- **Files that break the four-line pattern** (§5): wrapped FASTQ and a
  quality line that starts with `@`, read correctly by seqkit and
  wrongly by line arithmetic (Chapters 1, 6, 8, 11).
- **Two right answers for "average quality"** (§7): the mean of the
  scores vs the score of the mean error probability; why Chapter 13's
  35.21 and Chapter 4's `AvgQual` 26.89 describe the same file (Chapters
  4, 13).
- **Checking that mates match, format-aware** (§8): Chapter 6's `awk` +
  `cmp` check redone with seqkit; re-pairing a broken pair (Chapters 1,
  6).
- **A tool that exits 0 on a broken file** (§9): `seqkit stats` prints
  an error, writes only a header, and still exits 0 (*checked*), so the
  check script uses a command that fails properly (Chapters 4, 8).
- **A supplied check script** (§9): `src/07_check_fastq.sh` checks every
  run in `data/meta/reads.tsv` (complete gzip, records parse, mates
  match, quality encoding) and writes `results/fastq_checks.tsv`.
- **An indexed reference for later chapters** (§3): the shared
  reference gains an uncompressed `genome.fa` and its `genome.fa.fai`,
  which Chapter 16 (CRAM, `samtools faidx`, region queries) needs
  (*Decisions* 1).

**Dropped from the topic list:** "Candidate template chapter". Thirteen
chapters are drafted; the template role went to `_chapter_template.md`
and Chapters 1–13. Series `PLAN.md` §8 item 3 is marked superseded
(*Decisions* 6, done 2026-12-10). Its suggested misconception, "Phred 30 means 30%
error", is kept (§6).

`PLAN_CHAPTERS.md` updated to match on 2026-12-10, when this plan was
agreed.

## What this chapter builds on

Promises made by drafted chapters (each becomes a forward link kept
here; all are `@sec-fasta-fastq` links in the chapter text):

- **Chapter 1** (`01-orientation.qmd`): `fig-fastq-record`'s caption,
  "The full format, including files that break the four-line pattern,
  is in @sec-fasta-fastq"; exercise 1's answer, "Equal counts do not by
  themselves prove that the pairs line up; @sec-fasta-fastq shows how
  to check"; the plan's note that the header's `kraken:taxid|4932` is
  "left for Chapter 15". Kept in §5 and §8.
- **Chapter 3** (`03-organizing-projects.qmd`): raw data read-only;
  the shared reference folder `~/bioinf-computing-shared/references/
  yeast_R64-1-1_test/` linked as `data/ref`, read-only, with
  `checksums.md5` and `README.md`; "Which genome release to use, and
  why chromosome names differ between sources, is @sec-reference-data".
  That sentence splits the topic with Chapter 20; the split is decided
  (*Boundaries*; *Decisions* 4), with a one-link change to Chapter 3
  applied when this chapter is drafted. Kept in §3 and §4.
- **Chapter 4** (`04-getting-help.qmd`): `samtools --help` lists
  `faidx` ("create the FASTA index file and extract subsequences");
  the input-check table row "Do the inputs exist and look right? …
  @sec-fasta-fastq"; exercise answer "`AvgQual` 26.89 [R1] and 23.28
  [R2] … Read 2 being a little worse is common in Illumina data
  (@sec-fasta-fastq)". Kept in §3, §7, §9.
- **Chapter 5** (`05-shell-basics.qmd`): "One read, four lines
  (@sec-fasta-fastq explains them)"; misconception `open-to-look`
  (lists `15-fasta-fastq`). Kept in §2 and §5.
- **Chapter 6** (`06-text-tools.qmd`): `awk 'NR % 4 == 2'` works
  "because this file has exactly four lines per read … FASTQ in general
  does not promise that (@sec-fasta-fastq)"; the quality-character
  count (six characters, `@` not among them) and "`@` **is** a valid
  quality character (a base quality of 31, @sec-fasta-fastq)", with
  `ch06/at_quality.fastq`; the GTF's `not_in_genome` line and "Real
  annotations and genomes do not always match either
  (@sec-fasta-fastq)"; the `chr1` → `1` `sed` fix on a toy BED
  ("Chromosome names differ between sources … (@sec-fasta-fastq)");
  exercise 3 (mate IDs with `awk` and `cmp`): "@sec-fasta-fastq does
  it with format-aware tools". Misconception `grep-at-counts-reads`
  (lists `15-fasta-fastq`). Kept in §4, §5, §6, §8.
- **Chapter 8** (`08-shell-scripts.qmd`): "Dividing lines by 4 is right
  only for these plain four-line toy records … Tools that read the
  format properly come in @sec-fasta-fastq"; `set -euo pipefail`,
  `.tmp` outputs, logs, the numbered scripts and `src/run_all.sh`.
  Also Chapter 6's exercise 2: the fixed `stats.tsv` "holds only the
  header, because the file is broken; the reason is in `stats.log`".
  Kept in §9.
- **Chapter 11** (`11-language-landscape.qmd`): the pitfall "these are
  not FASTQ readers … `seqkit stats`, read with care as in
  @sec-shell-scripts-strict and @sec-fasta-fastq"; self-check "Check it
  with `seqkit stats` (and @sec-fasta-fastq) before trusting any count
  from it". Kept in §5 and §9.
- **Chapter 13** (`13-python-essentials.qmd`): Biopython gave
  `[33, 33, 33, 33, 33, 37, …]` for `BBBBBFFFFF`, "@sec-fasta-fastq
  explains the rule"; seqkit's `fx2tab -q` gives 36.39 for the first
  read against 36.60 from the mean of the scores, "@sec-fasta-fastq
  explains this one"; `tbl-python-bio-packages` rows Biopython and
  pyfaidx ("@sec-fasta-fastq"); misconception `parse-it-myself` (lists
  `15-fasta-fastq`). Kept in §3, §6, §7.
- **Chapter 14** (drafted): in @sec-tabular-data-joins, "chromosome
  names `chr1` in one annotation file and `1` in another are a key
  spelled two ways (@sec-fasta-fastq)"; its anti-join (`anti_join()` in
  R; an outer merge with `indicator=True`, keeping `left_only`, in
  pandas) is the optional tabset in §4. `tests/catchup/ch15.sh` (written
  with Chapter 14) ends with "Chapter 15's first command", exactly this
  plan's §1 command (*checked*).

**Either language (Chapter 14's tabsets).** The required path is the
shell with seqkit, which every reader has. Wherever R or Python code
appears, it is an **R | Python tabset**, exactly as Chapter 14's draft
does it: `::: {.panel-tabset group="language"}` (STYLE-GUIDE §6:
allowed in this book only; Chapter 11 already uses it), **R first, then
Python**, both tabs doing the same thing with the same output. The
group makes a reader's choice stick for the page (and, with Chapter
14's tabsets, across the chapters that use the group). The text between
tabsets is about the formats, not about either language; shell-only
steps are not in tabsets. A reader who did only Chapter 12 or only
Chapter 13 can follow every tabset in their tab; a reader who did
neither can skip them, since no required step depends on them.

**Records as objects** (Austin, 2026-12-10, *Decisions* 3): both tabs
read FASTA and FASTQ records with a parser: **Biostrings** in R (added
to the book environment in this chapter) and **Biopython** in Python
(already there since Chapter 13). The tabsets:

| Section | What both tabs do | R | Python |
|:-------:|:------------------|:--|:-------|
| §2 | read `toy.fa` and `genome.fa.gz`: names, lengths | `Biostrings::readDNAStringSet()`, `names()`, `width()` | `SeqIO.parse(…, "fasta")`, `.id`, `.description`, `len()` |
| §3 | the same ten bases as `seqkit faidx … I:121-130` | `subseq(g[["I"]], 121, 130)` (1-based, inclusive) | `g[0].seq[120:130]` (0-based, end excluded) |
| §4 | anti-join: GTF sequence names missing from the `.fai` | `readr::read_tsv()` + `dplyr::distinct()` + `anti_join()` | `pd.read_csv(sep="\t")` + `drop_duplicates()` + `merge(how="outer", indicator=True)`, keep `left_only` (Chapter 14's form) |
| §5 | read the wrapped toy `multi.fastq`: 2 records, lengths 6 and 4 | `readQualityScaledDNAStringSet()`, `length()`, `width()` | `SeqIO.parse(…, "fastq")` |
| §6 | decode quality characters | `utf8ToInt("BF") - 33` | `[ord(c) - 33 for c in "BF"]` |
| §7 | both averages over every base of R1, from records | `quality()` → `as(…, "IntegerList")` | `.letter_annotations["phred_quality"]` |
| Exercise 2, 6 | the same blocks on other reads / R2 | as above | as above |

*Checked* (2026-12-09/10): Python, every row (Biopython 1.88 from the
repository's environment: `['I'] [230218]`, `ACCCTCCATT`, toy ids and
lengths 12 and 2, `multi.fastq` 2 records of 6 and 4, R1 averages
35.21 and 26.89 from records); R, the §4, §6 rows and the averages
from quality lines (35.21, 26.89). The **Biostrings** rows are *to
check*: Biostrings 2.74.0 (Bioconductor 3.20, built for R 4.4) solves
with the book's R 4.4.3 on all three platforms (*checked* in a scratch
copy of `setup/pixi.toml`), but `library(Biostrings)` fails until
GenomeInfoDbData is installed, which needs pixi's post-link scripts
(*checked*; §2 and *Before you start*). The §3 row is a deliberate
one-line preview of Chapter 17: two tabs, same bases, different
counting (R from 1, end included; Python from 0, end excluded).

**Input state.**

| Input | Required baseline (from) | Extra state |
|:------|:-------------------------|:------------|
| FASTQ | `data/raw/SRR6357070_1/_2.fastq.gz` (Chapter 3) | six more after Chapter 10's local data step, or the catch-up script |
| `data/meta/reads.tsv` | 1 run (Chapter 3) | 4 runs (Chapter 10, or the catch-up script) |
| `results/read_counts.tsv` | 2 rows (Chapters 3/8) | 8 rows if `src/01_count_reads.sh` was rerun after Chapter 10's downloads (the catch-up script does) |
| `data/meta/samplesheet_upstream.csv` | 7 rows (Chapter 3) | — |
| `data/ref/genome.fa.gz`, `genes.gtf.gz` | the linked shared reference (Chapter 3) | — |
| `ch06/at_quality.fastq` | not needed: §5 makes its own copy in `ch15/` | — |
| Chapter 12–14 files | not needed | — |

Every required step works with the baseline column; where a number
depends on the state, the text gives both, as Chapters 13–14 do (one
run: 2 files, 100,000 reads; four runs: 8 files, 400,000 reads,
*checked* by Codex). The mixed state Chapter 14 names (4-run `reads.tsv`, 2-row
`read_counts.tsv`) matters only for the check script's comparison with
`read_counts.tsv`: the script reports the runs that have no count yet
and the command to rerun, instead of failing (§9).

**Boundaries.**

- **Chapter 6** owns shell text tools; here they appear to show where
  they stop (line arithmetic on wrapped FASTQ).
- **Chapter 13** owns Biopython's `SeqIO` as a Python skill; here the
  Python tabs reuse it (§2, §3, §5, §7) beside Biostrings in the R tabs,
  which this chapter introduces only as far as those four blocks need.
- **Chapter 14** owns joins; §4's name check is an anti-join, shown in
  the shell (`comm`) and in an optional R | Python tabset.
- **Chapter 16** owns SAM/BAM/CRAM and `samtools` (here `samtools faidx`
  is named as the common equivalent of `seqkit faidx`, one line); the
  BAM header's `@SQ` lines are where §4's "lengths are the fingerprint"
  pays off.
- **Chapter 17** owns BED/GTF coordinates (0- vs 1-based); here regions
  are written `I:1-60` (1-based, inclusive, as seqkit and samtools take
  them), with one sentence that BED counts differently.
- **Chapter 20** owns *getting* references: Ensembl, NCBI, UCSC sites,
  choosing a release, downloading and recording it. Here: recognizing
  which build and naming style a file uses, and catching a mismatch
  between files you already have (*Decisions* 4).
- **Chapter 31** owns why aligner indexes are large; here only "an
  index is a lookup table beside the file", with `.fai` as the
  smallest example.
- **Genomics book** owns read QC as an analysis (FastQC plots,
  adapters, trimming, why read 2 degrades); here quality is a number in
  a file and the averages are arithmetic, not a QC verdict.
- **Chapter 36** owns text encodings beyond ASCII; here ASCII codes
  only as far as Phred needs.

## Outcome and check

- **Outcome:** readers can describe and recognize FASTA and FASTQ
  records (including wrapped files), index a FASTA file and pull out a
  region, say which genome build and naming style a reference uses and
  catch a name mismatch between two files, turn quality characters into
  Phred scores and error probabilities, explain why two tools report
  different average qualities, and check a set of paired FASTQ files
  (complete, parseable, mates in the same order) with a supplied script
  whose checks, and their limits, they can name, before trusting them.
- **Check (laptop, no cluster):** from the project folder, run the
  supplied script and read its table:

  ```bash
  pixi run bash src/07_check_fastq.sh
  cat results/fastq_checks.tsv
  ```

  Expected (*to check* with the written script; each value inside it is
  *checked* below): the script prints `fastq checks: 1 run (2 files):
  all passed` (four-run state: `4 runs (8 files): all passed`) and
  writes `results/fastq_checks.tsv` with columns `run`, `structure`,
  `mates`, `reads_1`, `reads_2`, `encoding`, `qual_min`, `qual_max`,
  `counts`; for SRR6357070: `ok`, `ok`, `50000`, `50000`, `phred+33
  (declared)`, `#`, `F`, `match`. **Same answer two ways:** `reads_1`
  and `reads_2` equal Chapter 8's `results/read_counts.tsv` (the
  `counts` column says so), and `mates` gives the same verdict as
  Chapter 6's exercise 3. A reader with Chapter 10's runs but old
  counts sees `counts pending for 3 runs` and the two steps to fix it
  (§9); that is the script working, not failing.

  **Second check, by hand:** decode the first five quality characters
  of the first read (`BBBBB`) and of any `#`, and confirm the error
  probability of `F` (Phred 37: about 1 in 5,000) without a computer
  beyond `printf`.

## Learning goals (draft of the opening callout)

By the end of this chapter you should be able to:

1. Read a FASTA record and a FASTQ record part by part, and explain why
   counting lines or `@` signs is not a safe way to count reads.
2. Index a FASTA file, explain what each column of the `.fai` index
   means, and extract a region by name and coordinates.
3. Say which genome build and naming style a reference uses, check
   that a reference and an annotation use the same sequence names, and
   say what names, lengths, and digests can and cannot prove.
4. Convert a quality character to a Phred score and an error
   probability, and explain why two tools' average qualities can both
   be right and still differ.
5. Check that a pair of FASTQ files is complete and in step, with a
   supplied script that fails when a file is broken, and name what that
   script does not check.

## Before you start (callout) and the catch-up script

Same form as Chapters 11–14 (`plans/book_folder_setup.md`; checklist in
`setup/README.md`, *Adding a chapter*):

- **Know:** reading compressed files (`@sec-text-tools-compression`) ·
  format-aware tools (`@sec-text-tools-format-aware`) · read-only raw
  data, checksums, and the linked shared reference
  (`@sec-organizing-projects-raw`, `@sec-organizing-projects-shared`) ·
  strict mode and exit statuses (`@sec-shell-scripts-strict`) · Chapter
  8's numbered scripts and git routine (`@sec-shell-scripts-pipeline`,
  `@sec-shell-scripts-git`). Chapters 12–14 are **not** needed: "The
  optional R and Python blocks use @sec-r-essentials or
  @sec-python-essentials, and §4's optional join uses
  @sec-tabular-data." Every section id here exists in the drafted
  chapters (*checked* 2026-12-10, after Chapter 14's draft).
- **Have:** on the laptop, the book folder as Chapter 14 leaves it:
  the book environment (seqkit; the optional tabsets use Biopython,
  pandas, dplyr, and readr, already in the tagged environment, and
  Biostrings, which joins the book environment at this chapter's
  tagged release; a reader who installs the finished book in Chapter 2
  already has it, and saw pixi's post-link warning there; every reader
  turns on one pixi setting in §2, or the catch-up script does), `data/raw/` with
  `SRR6357070_1/_2.fastq.gz` (and Chapter 10's six more if you did its
  local data step or used the catch-up script), `data/meta/reads.tsv`
  and `samplesheet_upstream.csv`, the `data/ref` link to the shared
  reference (`genome.fa.gz`, `genes.gtf.gz`), and
  `results/read_counts.tsv` from Chapter 8's script. One-run or
  four-run, both work; the text gives both numbers. Chapter 12–14 files
  may be there; this chapter does not use them. "This chapter adds
  `src/07_check_fastq.sh`, its results, and an indexed copy of the
  reference genome in the shared folder." The callout ends "Skipped
  ahead? On the laptop: `bash ~/bioinf-computing-setup.sh 15`
  (@sec-book-setup-skipping)".
- **Adds to the project:** `src/07_check_fastq.sh` (output
  `results/fastq_checks.tsv`, git-ignored with `results/`), and in the
  shared reference folder three related files: `genome.fa`,
  `genome.fa.fai`, and a `checksums.md5` with four entries (Chapter 3's
  two plus these two; *Decisions* 1). Practice files (`toy.fa`,
  `stale.fa`, `multi.fastq`, `at_quality.fastq`, the toy pairs,
  `same_length.fa`, the broken copies, `toy_chr.bed`) go in
  `~/bioinf-computing/ch15/`; the broken-input runs write to
  `ch15/checks/`, never to `results/`. So drafting includes:
  - **Snapshot** `setup/snapshots/ch15/`: `src/07_check_fastq.sh` only
    (`block` row; only one chapter block may carry
    `filename="src/07_check_fastq.sh"`; the annotated copy and the
    broken-input runs use other labels, as in Chapter 13). The shared
    folder's three files are **not** snapshots (revised after the
    Codex review): the snapshot loop runs before any `STATE` step and
    would copy a book `.fai` or checksum file beside a FASTA it has not
    checked. They are derived by the step below.
  - **Script:** `LAST_KNOWN` raised to 16. One `[ "$STATE" -ge 16 ]`
    step that treats `genome.fa`, `genome.fa.fai`, and `checksums.md5`
    as one unit, with the MD5s it expects written in the script
    (`genome.fa` `e050100d0a9a7d06a8accf8424ad0d98`, `genome.fa.fai`
    `2cd76d936cbfa386b14154506c2041b2`, both *checked* twice: Codex
    and this revision):
    - **All three correct** (both MD5s match, four entries, `md5sum -c`
      passes): nothing to do; a second run is a no-op.
    - **Missing pieces:** build in a staging folder beside the shared
      folder (same file system): decompress `genome.fa.gz` after
      `md5sum -c` of Chapter 3's entries; `seqkit faidx`; check both
      MD5s; write the four-entry `checksums.md5`; `md5sum -c` there.
      Only then make the shared folder writable, move the staged files
      in (a `genome.fa` already present with the right MD5 stays; only
      the missing or stale `.fai` and the manifest are replaced), and
      make the folder and files read-only again.
    - **A reader's own conflicting file** (a `genome.fa` or `.fai` with
      another MD5, or a `checksums.md5` with other entries): kept,
      nothing moved, a `!` line naming the file and the expected MD5,
      as the script does for edited `pixi.toml` files.
    - No download, so no manifest row. `data/README.md` gets the two
      derived files and their MD5s (a "derived from" line under the
      reference row; *to decide at drafting* the exact form).
    - Chapter 16's readiness (its catch-up test) requires the verified
      pair, not just the files' presence.
    `results/fastq_checks.tsv` is not made by the script unless Chapter
    16's plan reads it.
  - **Environment:** `bioconductor-biostrings` joins `[feature.r.dependencies]`
    in `setup/pixi.toml` (resolves to 2.74.0 for R 4.4, *checked*; the
    lock diff of the default environment *to check* at drafting: only
    Biostrings and its Bioconductor dependencies should be new); a
    new pair row at the end of `setup/env-versions.tsv`. `samtools`
    stays in the `tools` environment until Chapter 16 (*Decisions* 2).
  - **Post-link setting** (moved here from Chapter 16's plan,
    *Decisions* 3): the catch-up script runs `pixi config set --local
    run-post-link-scripts insecure` in the book folder at `STATE` ≥ 15,
    before `pixi install --locked`, and reinstalls
    `bioconductor-genomeinfodbdata` when `library(Biostrings)` fails
    (a reader who installed without the setting). Its report line says
    what it set and why. This is a `STATE` ≥ 15 step, not 16, because
    the reader needs it at the start of this chapter; `tests/catchup/
    ch15.sh` gains `library(Biostrings)`. Chapter 16's plan refers
    back to this chapter and adds no setting of its own (updated
    2026-12-10: Rsamtools needs the same Bioconductor 3.20 set, and
    `GenomeInfoDbData` is the only package in it with a post-link
    script, *checked*).
  - **Chapter 2 sentence** (decided in Chapter 16's plan, *Open
    questions* 10, 2026-12-10; now this chapter's, since Biostrings is
    what brings the warning): beside Chapter 2's `pixi install
    --locked`, one sentence saying the `Skipped running the post-link
    scripts` warning is expected and @sec-fasta-fastq deals with it.
    Applied with the tagged release that adds Biostrings.
  - **Test:** `tests/catchup/ch16.sh`: `pixi run bash
    src/07_check_fastq.sh` prints the four-run summary line and
    `results/fastq_checks.tsv` has five lines; the shared folder's two
    MD5s match, `checksums.md5` has four entries and `md5sum -c`
    passes; `seqkit faidx` on the shared `genome.fa` gives
    `ACCCTCCATT` for `I:121-130` (*checked*); then Chapter 16's first
    command. Add 16 to CI's chapter list in
    `.github/workflows/catchup.yml`. `tests/catchup/states.sh` gains:
    fresh setup; repeat setup (no change); correct `genome.fa` with the
    `.fai` missing; correct `genome.fa` with a stale `.fai`; a
    reader-owned conflicting `genome.fa` (kept, message).
  - **`tests/catchup/ch15.sh`** (written with Chapter 14) ends with
    "Chapter 15's first command": §1's `seqkit stats` line.
  - **Chapter 2:** a row in `tbl-setup-by-chapter`: "| 16 |
    @sec-fasta-fastq's check script `src/07_check_fastq.sh` and the
    indexed reference genome |".
  - **Done when** `make check` and `HOME=$(mktemp -d) bash
    tests/catchup/run.sh 16` pass.

## Sections

Same pattern as Chapters 1–14: each section opens with something
readers run or work out, then names the idea. **Working directory:**
every command runs from the project folder (`cd ~/bioinf-computing`);
practice files live in `~/bioinf-computing/ch15/` (made with `mkdir -p`
in §2) and are named by path. Everything runs on the **laptop** and
takes seconds; a login node would do too, and §9 says the check script
on real-sized files belongs in a job (one sentence, Chapter 10).

**Two sittings.** Sitting A (§1–§4): FASTA, the index, and reference
names; ends with the indexed shared reference. Sitting B (§5–§9):
FASTQ, quality, pairs, and the check script; ends with
`results/fastq_checks.tsv`. Required: all of §1–§9 except blocks marked
*optional* or *reference*.

Visual items in brackets are specified under *Visuals and teaching
aids*.

1. **What this chapter does.** Learning-goals callout. One paragraph:
   readers have read FASTQ since Chapter 1 and counted it with line
   arithmetic, seqkit, R, and Python; this chapter says what the two
   sequence formats promise and what they do not, so the files can be
   checked before anything is built on them. *Start hands-on (laptop,
   project folder):*

   ```bash
   pixi run seqkit stats -T data/raw/SRR6357070_1.fastq.gz data/ref/genome.fa.gz
   ```

   Two rows (*checked*): the FASTQ is `FASTQ DNA 50000` sequences of
   101 bases; the genome is `FASTA DNA 1` sequence of 230,218 bases.
   One tool, two formats; seqkit tells them apart from the first
   character. Key idea: "FASTA holds sequences; FASTQ holds reads with
   a quality for every base. Read both with tools that know the format,
   and check them before you trust them." [key idea]

2. **FASTA: names and sequences.** *Start hands-on:* `mkdir -p
   ~/bioinf-computing/ch15`; readers make a three-line toy with
   `printf` (no download):

   ```bash
   printf '>s1 some description\nACGTNNacgt\nAC\n>s2\nGG\n' > ~/bioinf-computing/ch15/toy.fa
   pixi run seqkit fx2tab -n -l -g ~/bioinf-computing/ch15/toy.fa
   pixi run seqkit seq -i ~/bioinf-computing/ch15/toy.fa
   ```

   Output (*checked*): `s1 some description  12  50.00` and `s2  2
   100.00`; then the records with headers cut to `>s1`, `>s2` and
   `s1`'s two lines joined into one, `ACGTNNacgtAC`. Readers predict
   first: how long is `s1`? (12: the sequence continues on the next
   line until the next `>`.) *Then name it:* a record is a **header**
   line starting with `>` and one or more **sequence** lines; the
   header is an **ID** (up to the first space) and an optional
   **description**; most tools, seqkit's `-i` included, use only the ID.
   Line breaks inside the sequence carry no meaning (wrapping, usually
   at 60 or 80); `N` is an unknown base; lowercase usually marks
   **soft-masked** repeats (same bases, flagged), and seqkit's GC
   leaves `N` out (`s1`: 5 of 10 counted bases). The same layout holds
   protein (`seqkit stats` says `Protein`), one line on IUPAC codes
   with a link. *Then the real file:* `gzip -dc data/ref/genome.fa.gz |
   head -2` (header `>I`, 60 bases of telomere repeat `CCACACCACACC…`),
   `gzip -dc … | wc -l` → 3,838 lines (*checked*: 1 header, 3,836 full
   lines of 60, a last line of 58; 3,836 × 60 + 58 = 230,218). No `N`
   and no lowercase in this file (*checked*); a full Ensembl download
   has both choices as separate files (`dna`, `dna_sm`, `dna_rm`, *to
   check* on Ensembl's FTP README; named only, Chapter 20 downloads).
   Revisit `open-to-look`: a genome does not belong in an editor; `head`,
   `seqkit stats`, and the index (§3) show what you need. *Records in
   R and Python* (R | Python tabset): read `toy.fa` and the genome into
   a record set and print names and lengths (`s1` 12, `s2` 2; `I`
   230,218); Biopython splits the header into `.id` and
   `.description`, Biostrings keeps the whole header as the name (*to
   check*: `names()` on `toy.fa`). *First, every reader (one setup
   step, Background callout before the tabset):* Biostrings needs a
   data package, GenomeInfoDbData, that installs through a post-link
   script, which pixi skips by default. Readers run, once, from the
   project folder: `pixi config set --local run-post-link-scripts
   insecure`, then `pixi reinstall bioconductor-genomeinfodbdata`, and
   check with `pixi run Rscript -e 'library(Biostrings)'` (*checked*
   while planning Chapter 16, osx-64: `pixi install --locked` does not repair it and
   reinstalling that one package does). One plain sentence on scope:
   the setting lets **any** package in
   this workspace run its install script, which is why pixi keeps it
   off by default; it applies to this project only (`--local`). Python
   readers do it too (revised 2026-12-10): it costs two commands, it
   keeps every reader's environment the same (the catch-up script
   makes the setting for everyone at `STATE` ≥ 15), and Chapter 16's
   Rsamtools relies on the same package. The callout also closes the
   loop with Chapter 2: the `Skipped running the post-link scripts`
   warning readers saw at their first install is what this step
   fixes. [`fig-fasta-anatomy`; misconception
   `open-to-look` revisited; Background callout (post-link setting);
   self-check]

3. **The `.fai` index: jump to a region.** Revised after the Codex
   review: the index is learned on a practice copy (offsets, wrap
   width, a stale index), and the one-time install into the shared
   folder comes last. *Start hands-on:* readers first try to index the
   compressed shared file:

   ```bash
   pixi run seqkit faidx data/ref/genome.fa.gz I:1-60
   ```

   → `[ERRO] gzipped file not supported` (*checked*). `file
   data/ref/genome.fa.gz` says `gzip compressed data, was "genome.fa"`
   (*checked*): plain gzip, which cannot be entered in the middle. So,
   in the practice folder: `gzip -dc data/ref/genome.fa.gz >
   ch15/genome.fa` (234,058 bytes, 3,838 lines, *checked*), then `pixi
   run seqkit faidx ch15/genome.fa I:1-60` → `>I:1-60` and the 60
   bases (*checked*), and `cat ch15/genome.fa.fai` → `I	230218	3	60
   61` (*checked*; Samtools writes the same line, *checked* by Codex
   with Samtools 1.24 from the `tools` environment). *Work it out
   before naming it* (`tbl-fai-columns`): name `I`; length 230,218;
   **offset** 3, the byte where the sequence starts (`>I` plus its
   newline); 60 bases per line; 61 bytes per line (with the newline).
   Where is base 121? First base of sequence line 3, so byte 3 + 2 × 61
   = 125, counting from 0. `pixi run seqkit faidx ch15/genome.fa
   I:121-130` → `ACCCTCCATT` (*checked*), and the byte arithmetic gives
   the same ten bases (exercise 1; the command reads from a file, not
   from `gzip -dc | …`, so no 141 status, *to check* exact `tail -c` /
   `head -c` form). *Optional R | Python tabset:* the same ten bases
   from the records read in §2 (`subseq(…, 121, 130)` /
   `seq[120:130]`; Python *checked* `ACCCTCCATT`), and one sentence: the
   two languages count positions differently, as Chapter 17 explains.
   *Then name it:* an **index** is a small lookup
   table kept beside a file so a tool can jump to a part without
   reading everything before it. `.fai` works because, **within each
   record**, every sequence line has the same width except the last,
   which may be shorter (htslib's `faidx` page). seqkit refuses a
   record with an uneven middle line (`different line length in
   sequence … Please format the file with 'seqkit seq'`, *checked*) but
   leaves an **empty** `.fai` behind (*checked*): delete it before
   retrying. A CRLF file indexes as 4 bases in 6 bytes per line
   (*checked*): CR counts as a byte (Chapter 7). *Then a stale index,*
   with a two-line toy:

   ```bash
   printf '>a\nAAAA\nTTTT\n' > ~/bioinf-computing/ch15/stale.fa
   pixi run seqkit faidx ~/bioinf-computing/ch15/stale.fa
   printf '>a changed header\nAAAA\nTTTT\n' > ~/bioinf-computing/ch15/stale.fa
   pixi run seqkit faidx ~/bioinf-computing/ch15/stale.fa a:5-8
   pixi run seqkit faidx -U ~/bioinf-computing/ch15/stale.fa a:5-8
   ```

   The first query prints `ed he`, bytes from the new header, with
   status 0; `-U` rebuilds the index and gives `TTTT` (*checked*).
   seqkit reused the old index without noticing the file had changed.
   Rules in a short list: the index describes one exact file; rebuild
   it whenever the FASTA changes (`-U` in seqkit; samtools likewise
   needs a fresh `faidx`, *to check* whether samtools compares
   timestamps); keep it beside the file with the same name plus
   `.fai`; it holds no bases. **An index's presence proves less than a
   region query that returns the expected bases from a checked
   FASTA.** seqkit's optional full-header mode writes a separate
   `.seqkit.fai` (one line, reference). **Compressed references
   (reference):** a reference compressed with `bgzip` (blocked gzip,
   Chapter 17) can be indexed, with a second `.gzi` file, by `samtools
   faidx`; plain gzip cannot. `samtools faidx` is what most pipelines
   use (Chapter 4's help output named it; Chapter 16 runs it). pyfaidx
   (Python) and Bioconductor's Rsamtools read the same index (one line
   each, Chapter 13's table). *Then the project step,* as a verified
   install: the shared reference is read-only (Chapter 3), and that is
   the point: indexes are built once, by whoever looks after the
   reference, and every project uses them. Readers build in
   `ch15/stage/`, check, and only then install:

   ```bash
   SHARED=~/bioinf-computing-shared/references/yeast_R64-1-1_test
   mkdir -p ch15/stage
   gzip -dc data/ref/genome.fa.gz > ch15/stage/genome.fa
   pixi run seqkit faidx ch15/stage/genome.fa
   (cd ch15/stage && md5sum genome.fa genome.fa.fai) > ch15/stage/new.md5
   cat ch15/stage/new.md5
   ```

   Readers compare the two MD5s with the ones printed in the book
   (`e050100d…`, `2cd76d93…`), then install:

   ```bash
   if [[ -e "$SHARED/genome.fa" ]]; then
     echo "already installed: nothing to do"
   else
     chmod u+w "$SHARED" "$SHARED/checksums.md5"
     cp ch15/stage/genome.fa ch15/stage/genome.fa.fai "$SHARED"/
     cat ch15/stage/new.md5 >> "$SHARED/checksums.md5"
     chmod a-w "$SHARED" "$SHARED"/*
   fi
   (cd "$SHARED" && md5sum -c checksums.md5)
   ```

   The last command prints four `OK` lines. Splitting the block in two
   puts the reader's MD5 comparison between building and installing,
   and the `if` makes a second paste harmless (revised 2026-12-10: the
   earlier one-line `[[ … ]] && echo` guard only printed a message and
   let the rest run, so a second paste appended the checksum lines
   again; found on the clusters, `chapter_15_checks.md` §2). The block runs from the
   project folder, so `pixi run` finds the environment (Codex: `pixi
   run --manifest-path` from the shared folder also works; not needed
   now). Why `checksums.md5` needs its own `chmod u+w`: Chapter 3 made
   the file read-only, and appending to it fails with `Permission
   denied`, while the later `md5sum -c` still passes on the two old
   entries (*checked*). The pitfall in one line: a check that passes
   can be a check of the wrong list. `ls data/ref/` now shows the two
   new files through the link. On a cluster the lab's real references
   usually come indexed already; look for the `.fai`, and test one
   region, before building one. On Nova and Ceres the same block works
   unchanged in group project storage: the shared folders there are
   setgid, `chmod` keeps that bit, and the new files take the project's
   group (*checked* 2026-12-10 on copies, `chapter_15_checks.md` §2). [`fig-fai-offsets`, `tbl-fai-columns`; pitfall "an index
   belongs to one exact file"; self-check]

4. **Which reference? Names, lengths, and identity.** *Start hands-on:*
   compare the names the genome has with the names the annotation uses:

   ```bash
   cut -f1 data/ref/genome.fa.fai | LC_ALL=C sort -u > ch15/fa_names.txt
   gzip -dc data/ref/genes.gtf.gz | grep -v '^#' | cut -f1 | LC_ALL=C sort -u > ch15/gtf_names.txt
   LC_ALL=C comm -13 ch15/fa_names.txt ch15/gtf_names.txt
   ```

   → `not_in_genome` (*checked*). Comment lines are filtered and both
   sorts and `comm` use the same locale (`LC_ALL=C`), because `comm`
   needs both inputs sorted the same way (Chapter 6). Chapter 6 found
   this line by counting; nf-core added it on purpose. *Optional R |
   Python tabset* (`group="language"`; Chapter 14's join): the same
   check as an anti-join in Chapter 14's forms (`anti_join()`; pandas'
   outer merge with `indicator=True`); both tabs print `not_in_genome`
   (*checked* again in these forms, 2026-12-10). Readers who skipped Chapter 14 use the `comm` line.
   One sentence on the fixture: its FASTA holds **only chromosome I**,
   a deliberately reduced reference, so real annotations for the other
   15 chromosomes would all fail this check; a cut-down reference
   excludes on purpose what it leaves out. *Then the naming styles,*
   in `tbl-chrom-names` (*checked* in UCSC's `sacCer3.chromAlias.txt`:
   `chrI  I  BK006935.2  NC_001133.9`; length 230,218 in UCSC's
   `sacCer3.chrom.sizes` and Ensembl's REST assembly record): the same
   chromosome is `chrI` at UCSC (`sacCer3`), `I` in Ensembl (assembly
   `R64-1-1`, accession `GCA_000146045.2`, *checked* in Ensembl's REST
   API), `BK006935.2` in GenBank, `NC_001133.9` in RefSeq. UCSC's alias
   file is the official lookup table, and readers look `chrI` up in
   it. For contrast, one row of names readers will meet in papers
   (human `GRCh37`/`hg19`, `GRCh38`/`hg38`; `chr1` vs `1`), names only,
   no data (series rule). *Then name it:* a **genome assembly** (build)
   is one version of the sequence, with a name and an accession; an
   **annotation** is made for one assembly and has its own release,
   recorded separately (`data/README.md` already does). (The plan's
   earlier reading of `-1-1` as an Ensembl/SGD release number is
   dropped: no source found.) **What each check can establish**
   (`tbl-reference-checks`, new):

   | Check | Catches | Cannot catch |
   |:------|:--------|:-------------|
   | names exist in the `.fai` (`comm`, anti-join) | aliases (`chrI` vs `I`), missing sequences | a different build that uses the same names |
   | feature intervals within the `.fai` length (GTF, BED) | many build mismatches (a feature past the end) | builds with equal lengths |
   | declared lengths match (SAM/BAM `@SQ` lines, an assembly report, Chapter 16) | most build mismatches | equal-length changes |
   | accession and version, source and release recorded | which sequence was meant | — (provenance, not content) |
   | sequence digest (MD5 of the sequence, as in `@SQ M5`) | any change to the bases | — |

   GTF and BED records name a sequence and give coordinates; they do
   not declare the sequence's total length, so for them the check is
   names plus intervals in bounds. *Then the equal-length toy:* two
   one-record FASTA files, the second with one base changed
   (`same_length.fa`): `seqkit fx2tab -n -l` gives the same name and
   length for both, and only an MD5 of the sequence tells them apart
   (`seqkit sum` prints a different digest for each, *checked*; the
   text explains only that the digest is of the sequence, not the
   file). Names and lengths
   can **rule out** a match; only a digest or a recorded accession
   **confirms** one. **Two failure modes:** different *names* for the
   same sequence: tools stop with "sequence not found", or report zero
   reads or features and exit 0; and the same names for *different
   builds*: everything runs and results are quietly wrong. *Fix with
   care:* Chapter 6's `sed 's/^chr//'` on a BED fixes an alias only;
   the alias table is safer than a pattern, and after renaming every
   name must exist in the `.fai` and every interval be in bounds
   (exercise 3: a two-row BED toy passes both after mapping `chrI` to
   `I`, *checked* by Codex). Where to download a reference and how to
   choose a release: Chapter 20. [`fig-same-chromosome-names`,
   `tbl-chrom-names`, `tbl-reference-checks`; misconceptions
   `chr-names-interchangeable`, `same-name-same-build`; self-check]

5. **FASTQ: four parts, not always four lines.** *Start hands-on:*
   `gzip -dc data/raw/SRR6357070_1.fastq.gz | head -4` (Chapter 1's
   record, *checked*). Under `pipefail` this pipeline's status is 141
   (`gzip` hit the closed pipe, *checked*), harmless in the terminal
   (Chapter 8); the chapter's capture script takes previews another
   way (*Code*). *Then name each part* with `fig-fastq-record`
   (reused from Chapter 1, plus one new label for the header's
   fields): `@` and the read **header** (ID up to the first space,
   then a description); the **sequence**; a `+` separator line, which
   may repeat the header; the **quality** line, one character per base,
   always the same length as the sequence. This file's header:
   `SRR6357070.25017281` is the run plus a read number (spot),
   `25017281/1` the spot again with `/1` for read 1, and
   `kraken:taxid|4932` an extra tag: 4932 is NCBI's taxon ID for
   *S. cerevisiae*. Who added the tag cannot be told from the file;
   the text says only that it was added during preparation of the test
   data, unless nf-core/test-datasets' history shows who (*Checks to
   capture* 7; Chapter 1's plan left this here). A header straight from
   an Illumina instrument looks different (`tbl-fastq-headers`:
   instrument, run, flow cell, lane, tile, x, y; then read number,
   filtered flag, control bits, index; Illumina's BaseSpace FASTQ page,
   linked by Codex, *to check* before quoting), and SRA can rewrite
   headers on download (Chapter 20). The lesson: the ID before the
   first space is what tools compare; do not parse the rest unless you
   know who wrote it. *Then the files that break the four-line habit:*
   readers make two toys:

   ```bash
   printf '@r1\nACGT\nAC\n+\nIIII\nII\n@r2\nTTGA\n+\nIIII\n' > ~/bioinf-computing/ch15/multi.fastq
   printf '@r1\nACGT\n+\n@III\n@r2\nTTGA\n+\nIIII\n' > ~/bioinf-computing/ch15/at_quality.fastq
   ```

   Predict, then run: `wc -l` gives 10 and 8 lines, so line ÷ 4 says
   2.5 and 2 reads; `grep -c '^@'` gives 2 and 3; `seqkit stats -T`
   gives 2 and 2 (*checked*). *R | Python tabset:* both parsers read
   `multi.fastq` as 2 records of 6 and 4 bases (Biopython *checked*;
   Biostrings *to check*). `pixi run seqkit fx2tab -i
   ch15/multi.fastq` shows the record joined up: ID, `ACGTAC`, and the
   actual quality string `IIIIII` in column 3 (*checked*); that is how
   to look at quality characters record by record (`-q` would replace
   them with one averaged number, §7). *Then name it:* FASTQ grew as a
   de facto format; Cock et al. (2010) specify it and compare the
   widely used variants, and they document wrapped records; almost
   every file today is unwrapped, but a parser must not assume it.
   `@` and `+` are both legal quality characters, so a line's first
   character does not say what the line is. A parser reads a record by
   structure: header, sequence lines up to `+`, then exactly as many
   quality characters as bases. From here on, the chapter's R and
   Python code reads records with parsers, never by line position.
   Revisit `grep-at-counts-reads` and `parse-it-myself`.
   [`fig-fastq-record` (reused), `tbl-fastq-headers`; misconceptions
   `grep-at-counts-reads`, `parse-it-myself` revisited; self-check]

6. **Quality scores: characters, numbers, probabilities.** *Start by
   hand:* Chapter 1's first read starts `BBBBBFFFFF`; Chapter 13's
   Biopython said 33 and 37. In bash, `printf '%d\n' "'B" "'F"` → `66`
   and `70` (*checked* by Codex in bash 3.2 and 5.3); 66 − 33 = 33,
   70 − 33 = 37. *Optional R | Python tabset:* `utf8ToInt("BF") - 33`
   in R, `[ord(c) - 33 for c in "BF"]` in Python; both give 33 and 37
   (*checked*). *Then the file's whole alphabet:* Chapter 6's character
   count found six characters; readers fill in `tbl-quality-alphabet`
   before opening the answer:

   | Character | Code | Phred Q | Error probability | Count in R1 | Count in R2 |
   |:---------:|-----:|--------:|------------------:|------------:|------------:|
   | `#` | 35 | 2 | 0.63 | 280 | 18,842 |
   | `/` | 47 | 14 | 0.040 | 216,720 | 258,697 |
   | `7` | 55 | 22 | 0.0063 | 11,539 | 13,410 |
   | `<` | 60 | 27 | 0.0020 | 191,521 | 200,374 |
   | `B` | 66 | 33 | 0.00050 | 486,514 | 469,912 |
   | `F` | 70 | 37 | 0.00020 | 4,143,426 | 4,088,765 |

   (*checked*: codes, scores, and counts, also by Codex; probabilities
   from the formula.) *Then name it:* the **Phred score** Q = −10
   log₁₀ p, where p is the estimated probability that the base call is
   wrong; so Q10 = 1 in 10, Q20 = 1 in 100, Q30 = 1 in 1,000, Q40 = 1
   in 10,000 (`tbl-phred-scale`, with the characters `+`, `5`, `?`,
   `I`, *checked*). Stored as one character: score + 33 (**Phred+33**,
   "Sanger"; Ewing & Green 1998 for the score, Cock et al. 2010 for the
   encodings). Two things the table shows: **only six values occur**,
   which is **consistent with** binned qualities (a few fixed levels
   instead of every score; Illumina's quality-score page, *to check*).
   The character counts cannot say who binned them (instrument
   software or later processing), so the text does not say; the run's
   instrument model is *to check* at ENA. And **every `N` has quality
   `#`** (Q2): the 280 `#` in R1 are the 280 `N` bases seqkit counted in
   Chapter 4, and the 18,842 in R2 the same (*checked*: no `N` without
   `#`, no `#` without `N`, in both files). **Encoding comes from
   provenance; the alphabet can only rule things out (revised after
   the Codex review, ranges from Cock et al. 2010):**

   | Characters seen (ASCII) | Phred+33 | Phred+64 | Solexa+64 |
   |:------------------------|:--------:|:--------:|:---------:|
   | any of 33–58 (`!` … `:`) | possible | ruled out | ruled out |
   | lowest is 59–63 (`;` … `?`) | possible | ruled out | possible |
   | all 64 or above (`@` …) | possible | possible | possible |

   This file has `#`, `/`, `7` (35–55), so only Phred+33 fits, which is
   also what the fixture's provenance says (modern Illumina, SRA). A
   high-quality toy made only of `I` cannot be classified from its
   alphabet at all. seqkit's encoding guess (`seqkit convert -d`)
   fails on this binned file ("quality encoding not consistent",
   *checked*), so the check script (§9) does not guess: it takes
   Phred+33 as declared and verifies that every quality byte is in
   ASCII 33–126. Phred+64 and Solexa as history, one paragraph.
   Misconception `phred-is-percent`. [`fig-phred-scale`,
   `tbl-quality-alphabet`, `tbl-phred-scale`, `tbl-encoding-ranges`;
   misconception callout; self-check]

7. **Average quality: two right answers.** *Start by hand* with a
   five-base toy read, `ACGTN` with qualities `FF7F#` (37, 37, 22, 37,
   2): the mean of the scores is 27.0; readers then average the error
   probabilities (0.0002, 0.0002, 0.0063, 0.0002, 0.63 → about 0.127)
   and convert back: Q ≈ 8.9. `pixi run seqkit fx2tab -q -n
   ch15/toyq.fastq` → `8.94`, and `seqkit stats -a -T` gives `AvgQual
   8.94` and `Q30(%) 60` (*checked*). *Name the weighting difference
   here, before the full data:* the score average weights every base
   equally on the log scale; the probability average lets one bad base
   dominate, because 0.63 is thousands of times 0.0002. *Then the real
   file:* Chapter 13's script: mean of per-read mean qualities 35.21;
   Chapter 4's `seqkit stats -a`: `AvgQual` 26.89 for R1, 23.28 for R2.
   *Optional R | Python tabset, same answer two ways:* read R1's
   records with the parser (Biostrings / Biopython), take each read's
   scores, and compute both averages. Both tabs print `35.21` and
   `26.89` (Python from records *checked*; R from records *to check*,
   R from quality lines *checked*; on R2, `34.88` and `23.28`,
   *checked* by Codex). One sentence: here the
   mean of per-read means equals the mean over all bases because every
   read is 101 bases; with reads of different lengths they differ.
   *Then name it:* the **mean of the scores** and the **score of the
   mean error probability** are different statistics. seqkit documents
   the second (convert to probabilities, average, convert back), over
   the whole file for `stats` and per read for `fx2tab -q` (seqkit
   usage page, *checked* by Codex). FastQC's per-sequence quality plot
   is a distribution of per-read arithmetic means in whole-number bins
   (FastQC source, *checked* by Codex). Both are correct; a report must
   say which it gives. Chapter 13's 36.60 vs 36.39 for one read is the
   same effect on a single read. **Read 2 is worse** in these files
   (more `#`, lower `AvgQual`): a finding about this fixture, stated
   here; what causes it and what to do about it belong to the Genomics
   book (one sentence, link). `Q30(%)`, the share of bases at Q30 or
   above: seqkit prints `92` for R1 (rounded); the unrounded share is
   91.682% (*checked*, direct count); the text labels which number came
   from which. A third summary that avoids averaging altogether.
   Misconception `quality-average-is-one-number` (merge with
   `no-error-means-right` at drafting if it reads as a repeat).
   [`fig-quality-averages`; key idea "say which average"; self-check]

8. **Paired-end files: two files in step.** *Start hands-on:* the IDs
   of both files, compared without line arithmetic:

   ```bash
   pixi run seqkit seq -n -i data/raw/SRR6357070_1.fastq.gz | md5sum
   pixi run seqkit seq -n -i data/raw/SRR6357070_2.fastq.gz | md5sum
   ```

   Two identical MD5s, `57c7e17ed7c4148593c781c37188cf1d` (*checked*,
   also by Codex; first IDs `SRR6357070.25017281` and
   `SRR6357070.6710070` in both): the same 50,000 IDs in the same
   order. Same answer as Chapter 6's `awk` + `cmp`, now from a parser
   that would also handle wrapped records and `@` qualities. (On the
   four-run state, all four pairs match, 400,000 reads in all,
   *checked* by Codex.) *Then name it:* in a **paired-end** run each
   DNA fragment is read from both ends; read 1 of every pair goes to
   one file (`_1`, `_R1`, `_R1_001`), read 2 to the other, **in the
   same order**; aligners and quantifiers pair them by position (*to
   check* one aligner's documentation that says so; STAR or Salmon).
   An **interleaved** file holds both mates alternately in one file; a
   **single-end** run has one file. **IDs with the mate number in
   them** (reference, small example): in this file the mate number sits
   in the second field, so the IDs are equal; many files put it on the
   ID itself (`@read7/1`, `@read7/2`). A two-record toy shows it:
   compare after removing exactly a trailing `/1` or `/2` (documented
   suffix only), and only after checking that every R1 ID ends in `/1`
   and every R2 ID in `/2`. **Equal IDs can also mean the same file
   twice**: the check script compares the two paths (and their MD5s)
   before the IDs. The fixture uses three of its runs single-end
   although ENA lists all seven as paired-end: `SRR6357073`,
   `SRR6357074`, `SRR6357075`, the rows with an empty `fastq_2` in
   `samplesheet_upstream.csv` (*checked*: `awk -F, 'NR > 1 && $3 ==
   ""'`, a shortcut that is safe only for this known simple file,
   consistent with Chapter 14; a CSV reader is the general way).
   *Broken pairs (optional):* two four-line toys with the mates in a
   different order; `seqkit pair -1 ch15/p_1.fastq -2 ch15/p_2.fastq
   -O ch15/paired` keeps 2 pairs and puts them in step, in R2's input
   order (`@r2` first in both, *checked*). Readers then check the
   repaired files the full way (both ID lists identical; retained
   count 2, unmatched 0), not just the first ID. seqkit's own warning
   that shuffled input costs memory goes in the margin. Rules: never
   sort, filter, or subsample one mate file alone; tools that drop reads
   (trimming, Genomics book) take both files together. Equal counts
   are necessary, not sufficient (Chapter 1's promise kept).
   [`fig-paired-files`; misconception `equal-counts-means-paired`;
   pitfall "process mates together"; self-check]

9. **Check before you trust: the supplied script.** *Start with broken
   files, in the order of what each shows* (revised after the Codex
   review): gzip integrity, FASTQ structure, mate order, stale counts.
   (a) **A download cut short:** `head -c 150000
   data/raw/SRR6357070_1.fastq.gz > ch15/cut.fastq.gz`, then:

   ```bash
   if pixi run seqkit stats -T ch15/cut.fastq.gz; then echo "status 0"; else echo "status $?"; fi
   if gzip -t ch15/cut.fastq.gz; then echo "status 0"; else echo "status $?"; fi
   if pixi run seqkit seq -n -i ch15/cut.fastq.gz | wc -l; then echo "pipeline status 0"; else echo "pipeline status $?"; fi
   ```

   (*checked*: `seqkit stats` prints `[ERRO] … unexpected EOF`, a table
   with only the header, and **status 0**; `gzip -t` reports
   `unexpected end of file`, status 1; `seqkit seq` prints **3,315 IDs
   before failing** with status 255, *checked*). Two lessons: a tool that prints an error and exits 0
   defeats `set -e`; and a command that fails can still have written
   partial output, so a script trusts output only after the command
   succeeded. The deliberate failures sit inside `if` so they can be
   shown under strict mode. (b) **A well-formed gzip that is not good
   FASTQ:** `seqkit seq -n -i` exits 0 on an empty gzip, a gzipped
   FASTA, a quality string with a space, a file ending in a dangling
   header (it even prints a second ID), and a mismatched `+` caption
   (*all checked*). So "seqkit read it" is not "it is valid FASTQ"
   either. What catches each, with seqkit alone (*checked*): `seqkit
   stats` columns `format` (`FASTA`, or empty for the empty file),
   `num_seqs` (0), and `min_len` (0 for the dangling header); quality
   bytes outside ASCII 33–126 (the space, control characters) by
   `seqkit fx2tab` column 3 and `LC_ALL=C grep $'[^!-~]'`. What seqkit
   cannot catch: a `+` caption that differs from the header. Biopython's
   `FastqGeneralIterator` rejects that one (and the FASTA, the short
   quality line, the dangling header; *checked*), but accepts an empty
   file and out-of-range quality bytes (*checked*), so no single tool
   checks everything (*Decisions* 8). The lesson: **know what your
   check promises.** `no-error-means-correct` revisited from Chapter 4;
   `checksum-proves-correct` too (`gzip -t` and an MD5 say the bytes
   are whole and expected, not that they are good FASTQ). Chapter 6's
   exercise 2 met the header-only table. *Then the script:* readers
   save the supplied `src/07_check_fastq.sh` (embedded in the chapter,
   Chapter 10's convention; about 90 lines, annotated), read it top to
   bottom (Chapter 8's habit), and run it. It is scoped to the book's
   paired-run table, `data/meta/reads.tsv` (columns `sample`, `run`,
   `fastq_1`, `fastq_2`), so it checks the runs the project says it
   has, not whatever files are in the folder. **Before scanning:** the
   header is exactly those four columns; at least one data row; every
   `run` unique; both paths given, different from each other, and
   existing; the two files' MD5s differ (the same file twice would
   pass the ID check). **Per run, four separate results** (columns in
   `results/fastq_checks.tsv`):
   1. **`structure`:** `gzip -t` passes for both files; `seqkit seq
      -n -i` succeeds (its exit status checked on its own, not through
      a pipe); `seqkit stats` says `FASTQ`, `num_seqs` > 0, `min_len` >
      0; every quality byte in ASCII 33–126. Reported as `ok` or the
      first failure and its file. Documented limit, in the script's
      header comment and the text: it does not check `+` captions.
   2. **`mates`:** `cmp` of the two ID lists (exact; the book's files
      need no suffix handling, and the script says it does none);
      counts `reads_1`, `reads_2`.
   3. **`encoding`:** `phred+33 (declared)`, with the observed lowest
      and highest characters (`#`, `F`). The script does not infer the
      encoding (§6): a byte outside 33–126 is already a `structure`
      failure, and an alphabet with nothing below `;` is reported as
      `phred+33 (declared; alphabet alone would be ambiguous)`, a note,
      not a failure.
   4. **`counts`:** if `results/read_counts.tsv` exists, look up each
      exact path in its `file` column: `match`; `mismatch` (present but
      different: a failure); `pending` (no row, e.g. Chapter 10's runs
      added but counts not rerun); `duplicate rows` (a failure). An
      absent table is supported: every run is `pending`. Pending is
      not a failure of the files: the summary says so separately and
      names what to do: update `src/01_count_reads.sh` to Chapter 10's
      version (Chapter 8's version stops when there are more than two
      files) and run `pixi run bash src/01_count_reads.sh`.
   It writes the table through a `.tmp` name and moves it into place
   only after every run was checked (Chapter 8), with a log in `logs/`,
   and prints one summary line: `fastq checks: 1 run (2 files): all
   passed` / `4 runs (8 files): all passed`, or `… structure and mates
   passed; counts pending for 3 runs (see above)`, or the failing run
   and check, with exit status 1 on any failure (pending alone: status
   0, *Decisions* 9). An optional second argument sets the
   output folder, so the breakage runs write to `ch15/checks/` and
   never replace a good `results/fastq_checks.tsv` (*to decide at
   drafting*: arguments `reads_table output_dir`, defaults
   `data/meta/reads.tsv results`). *Then break it:* readers copy
   `reads.tsv` to `ch15/`, point rows at the truncated file, a short
   quality line, a shuffled mate, and the same file twice, and see each
   failure named. Commit the script (Chapter 8's git routine). Cluster
   note (one sentence): on real-sized files (tens of GB) this belongs in
   a job, with Chapter 10's array pattern, one run per task.
   [`fig-check-script-flow` (stepped); `tbl-check-promises` (new: check
   · catches · misses, the rows from (a) and (b)); pitfall "exit 0 is
   not a check"; self-check]

10. **Summary and exercises.** Summary bullets, one per section, and a
    reference table of the commands used (`tbl-ch15-commands`: task ·
    seqkit · samtools or other · R · Python · chapter that goes
    further).

## Visuals and teaching aids

### Figures (SVG, §7)

Color roles (STYLE-GUIDE §2): `given` for file content (headers,
sequences, quality lines); the accent for the part being named (an ID,
a byte offset, the matching mate); `good` only for checks that pass;
`warn` only for problems (a name the genome lacks, a broken pair, a
`#` base); everything else neutral `ink`, `line`, `surface`. Outcomes
labeled in text, never color alone.

| Label | Section | Kind | What it shows |
|:------|:-------:|:-----|:--------------|
| `fig-fasta-anatomy` | 2 | static | `toy.fa` with brackets: `>`, ID, description, sequence lines (wrapped), `N`, lowercase; beside it the one-line form seqkit prints. |
| `fig-fai-offsets` | 3 | static | The first bytes of `genome.fa` as a strip of cells (`>`, `I`, `\n`, then 60 bases and `\n` per line), offset 3 and line width 61 marked, and the arrow for "base 121 → byte 125"; the `.fai` line above with each column linked to its part. |
| `fig-same-chromosome-names` | 4 | static | One bar for chromosome I (230,218 bp) with four name tags (`I`, `chrI`, `NC_001133.9`, `BK006935.2`; *checked* in UCSC's alias file) from four sources; below, a GTF line with `not_in_genome` pointing at nothing (`warn`); beside it, two equal-length sequences differing at one base, same name and length, different digest. |
| `fig-fastq-record` | 5 | static (reused) | Chapter 1's figure; one added callout for the header's three fields (ID, `25017281/1`, `kraken:taxid|4932`). Change Chapter 1's SVG only if the addition does not clutter it; otherwise a variant `fastq-header.svg`. |
| `fig-phred-scale` | 6 | static | A horizontal ASCII strip from `!` (33) to `J` (74) with Phred 0–41 below and error probability on a log axis below that; the six characters of this file marked, `#` in `warn`; Q20, Q30, Q40 ticks. |
| `fig-quality-averages` | 7 | stepped (4 steps) | The toy read `FF7F#`: (1) the five scores; (2) their mean, 27.0; (3) the five error probabilities as bars, `#`'s bar towering; (4) their mean, converted back, 8.9. One sentence per step. |
| `fig-paired-files` | 8 | static | Two files side by side, records 1–4 joined by lines (in step, `good`); below, the same with records 2 and 3 swapped in R2 (crossed lines, `warn`). A fragment drawn once with read 1 and read 2 arrows from either end. |
| `fig-check-script-flow` | 9 | stepped (5 steps) | One run through the script: table checks (header, unique runs, distinct paths) → structure (gzip, parse, format, counts > 0, quality bytes) → mates (IDs) → encoding (declared, alphabet consistent) → counts (match / pending / mismatch); at each step what failure looks like and the message; the last step shows that `pending` is reported apart from failures. |

### Interactive figure (Observable JS)

- **Quality calculator** (§7, after `fig-quality-averages`; included,
  *Decisions* 5): one text input, a quality string (default `FF7F#`;
  printable ASCII 33–126 only, anything else flagged); a small table of
  each character's code, Phred score, and error probability, and the
  two averages side by side, with a bar per base on a log axis.
  Phred+33 only (stated under the input). Lesson in words beside it:
  "one bad base moves the probability average far more than the score
  average." Values checked against seqkit for the toy (8.94) and a
  first-read string from the real file (36.60 vs 36.39, Chapter 13);
  works in light and dark, text not color alone (STYLE-GUIDE §7,
  *Interactive figures*).

### Tables (§5)

| Label | Section | Columns |
|:------|:-------:|:--------|
| `tbl-fasta-fastq` | 1 | Property · FASTA · FASTQ — first character, what a record holds, quality, wrapped lines, typical extensions (`.fa`, `.fasta`, `.fna`, `.faa`; `.fq`, `.fastq`, `.gz`), index, where you meet it |
| `tbl-fai-columns` | 3 | Column · name · value for `genome.fa` · meaning |
| `tbl-chrom-names` | 4 | Source · assembly name or accession · name for chromosome I · name style for other genomes (e.g. `chr1` vs `1`) — UCSC `sacCer3` `chrI`; Ensembl `R64-1-1` (`GCA_000146045.2`) `I`; GenBank `BK006935.2`; RefSeq `NC_001133.9` (*checked*: UCSC alias file, Ensembl REST) |
| `tbl-reference-checks` | 4 | Check · catches · cannot catch (in §4: names, intervals in bounds, declared lengths, accession and release, sequence digest) |
| `tbl-fastq-headers` | 5 | Header style · example · fields · where you meet it — SRA download, this file (SRA + tag), Illumina (CASAVA 1.8+), older `/1` `/2` |
| `tbl-quality-alphabet` | 6 | Character · code · Phred Q · error probability · count in R1 · count in R2 (above; all *checked*) |
| `tbl-phred-scale` | 6 | Phred Q · error probability · "1 in …" · character (+33) — Q10, 20, 30, 40 |
| `tbl-encoding-ranges` | 6 | Characters seen · Phred+33 · Phred+64 · Solexa+64 (in §6; ranges from Cock et al. 2010) |
| `tbl-check-promises` | 9 | Check · catches · misses — `gzip -t`, `seqkit stats` (exit status), `seqkit seq -n -i`, `stats` columns, quality-byte check, ID `cmp`, Biopython's parser (for comparison) |
| `tbl-ch15-commands` | 10 | Task · seqkit · samtools / other · R · Python · goes further in (R and Python cells only for the tasks the tabsets do: read FASTA, take a region, name anti-join, read FASTQ, decode qualities, both averages; "—" elsewhere, as Chapter 14's closing table) |

### Code (§6)

- **Where commands run:** laptop throughout, `filename="Terminal
  (laptop)"`, all from the project folder; §3's install block says in
  its label that it writes to the shared reference folder (`Terminal
  (laptop, writes the shared reference)`). `filename="src/07_check_fastq.sh"`
  for the snapshot block only.
- **Tier:** *captured* output (shell commands, as Chapters 5–11): a
  `scripts/ch15_values.sh` builds a scratch project from the pinned test
  data, makes every toy file, and prints every value the text shows
  (counts, `.fai`, MD5s, exit statuses, the quality table, both
  averages), so recapturing is one command. The quality table's counts
  come from it, not from typing. It runs under `set -euo pipefail`, so
  (Codex review): previews come from a scratch file or an `awk`
  selector that reads the whole stream, never `gzip -dc … | head`
  (status 141); deliberate failures are captured inside `if … then …
  else echo "status $?"; fi`, as the reader-facing block in §9 shows.
- **Supplied files:** embedded in the chapter (`printf` toys, the
  script). No new download.
- **Annotations** on the `.fai` line (`tbl-fai-columns` stands beside
  it), the install block, the three-exit-status block, and the
  script's table checks and four result columns.
- **Tabsets (seven, listed under *Either language*):** every step with R or Python code is a
  `group="language"` tabset, R first, then Python (Chapter 14's and
  Chapter 11's order). Labels follow Chapter 14's draft: two practice
  files, `filename="ch15/explore.R"` and `filename="ch15/explore.py"`,
  for every tab, §7's longer block included, with Chapter 14's *Where
  code runs* paragraph in short (R lines in the R console of
  @sec-r-essentials-vscode; Python with `pixi run python
  ch15/explore.py` or cell by cell; each value in `print()`). Shell-only steps
  are not in tabsets. Nothing required depends on them.
- **Tier for the tabsets:** captured, as Chapter 14 decided for both
  languages: `scripts/ch15_values.R` and `scripts/ch15_values.py` print
  every value the tabsets show (beside `scripts/ch15_values.sh` for the
  shell values), so the two tabs cannot drift apart.

### Plots

- None required. The quality distribution was Chapter 13's plot; this
  chapter's numbers are in tables. (A per-position quality plot is
  FastQC's, Genomics book.)

### Animation (manim)

- None. Byte offsets and averages are stepped SVGs.

### Callouts (§3, at most ~3 per screen)

| Section | Type | Content |
|:-------:|:-----|:--------|
| 1 | Learning goals | the five goals above |
| 1 | Key idea | Read sequence files with tools that know the format; check them before you trust them. |
| 2 | Misconception | `open-to-look` (revisited: a genome in an editor) |
| 3 | Pitfall | An index belongs to one exact file: rebuild it when the file changes (`seqkit faidx` reused a stale one, with status 0); trust a region query on a checked FASTA, not the index's presence. |
| 4 | Misconception | `chr-names-interchangeable` |
| 4 | Misconception | `same-name-same-build` |
| 5 | Misconception | `grep-at-counts-reads` (revisited, with the wrapped toy) |
| 6 | Misconception | `phred-is-percent` |
| 7 | Key idea | Two averages, both right: say which one you report. |
| 8 | Misconception | `equal-counts-means-paired` |
| 8 | Pitfall | Sort, filter, or subsample mate files together, never one alone. |
| 9 | Pitfall | Exit status 0 is not a check: `seqkit stats` exits 0 on a broken file, and `seqkit seq` exits 0 on an empty file or a FASTA. Know what each check promises. |

### Self-checks and exercises (§4)

- **Self-checks** (one per concept section, answer folded):
  - §2: A FASTA header reads `>chrI Saccharomyces cerevisiae chromosome
    I`. What ID will most tools use? (`chrI`: up to the first space.)
  - §3: `genome.fa.fai` says 60 bases and 61 bytes per line. Why the
    difference, and what would it be for a file saved on Windows with
    CRLF line endings? (The newline; 62, because CR is a byte too,
    Chapter 7; a 4-base toy indexes as 4 bases in 6 bytes, *checked*.)
  - §3: You download a newer release of the genome and keep the old
    `.fai`. What can go wrong? (Lengths and offsets no longer match; a
    region query returns wrong bases or fails.)
  - §4: A BED file uses `chrI`, the reference `I`. Is `sed 's/^chr//'`
    safe? (It fixes an alias only. Look the name up in the alias table,
    then check that every renamed name exists in the `.fai` and every
    interval is within its length; that rules out some mismatched
    builds, and the recorded assembly confirms the right one.)
  - §4: Two FASTA files have the same names and lengths. Same
    sequence? (Not proven: compare a digest, `seqkit sum`, or the
    recorded accession.)
  - §5: A FASTQ file has 10 lines. How many reads? (Cannot tell from
    the line count: wrapped records are allowed; ask a parser.)
  - §6: What is the error probability of `?` and of `5`? (`?` = 63 − 33
    = Q30, 1 in 1,000; `5` = 53 − 33 = Q20, 1 in 100.)
  - §6: Is "Phred 30" a 30% chance of error? (No: 0.1%.)
  - §7: Tool A reports average quality 35, tool B 27, for the same
    file. Which is wrong? (Possibly neither: mean of scores vs score of
    mean probability; check the documentation.)
  - §8: Both mate files have 50,000 reads. Are they paired correctly?
    (Not proven: compare the IDs in order.)
  - §9: The check script's log shows `seqkit stats` printed an error,
    but the script carried on. Why? (`stats` exits 0; the script must
    use a command that fails, or check the output.)
  - §9: `seqkit seq -n -i` exits 0 on a file. Is it good FASTQ? (Not
    proven: it exits 0 on an empty gzip and a gzipped FASTA too; check
    the format, a positive count, and the quality bytes.)
- **Exercises** (core: run, inspect, adapt supplied code; laptop):
  1. **A region by hand and by index.** Extract `I:121-130` with
     `seqkit faidx` from the shared `genome.fa`; then get the same 10
     bases with `tail -c` and `head -c` using the byte offset you
     compute from the `.fai` line. Same answer two ways: `ACCCTCCATT`
     (*checked* with seqkit, Samtools, and the byte offset; the
     `tail -c` form *to check*).
  2. **Decode a quality line.** Take the second read of
     `SRR6357070_1.fastq.gz`; decode its first ten quality characters
     with `tbl-quality-alphabet` (see them with `seqkit fx2tab -i`,
     column 3), and check in the shell with §6's `printf '%d\n' "'B"`
     conversion (required route); §6's R | Python tabset is an optional
     second check. (`seqkit fx2tab -q` is not a check here: it gives
     one averaged number per read, §7.) How many bases have a
     1-in-1,000 or worse chance of being wrong? (*Checked*: the
     characters are `BBBBBFFFFF`, five 33s and five 37s; none.)
  3. **Names that do not match.** A supplied toy BED with `chrI` lines
     (`printf`): find the names missing from `genome.fa.fai` with
     `comm`, rename with Chapter 6's `sed`, and confirm every name now
     exists and every end coordinate is within the chromosome's length
     (`awk` against `.fai` column 2).
  4. **Every run, every mate** (four-run state; optional otherwise):
     run `src/07_check_fastq.sh` after Chapter 10's downloads (or the
     catch-up script) and read `results/fastq_checks.tsv`: do all four
     runs pass? Which run has the most `N` bases, summed over its two
     mate files (`seqkit stats -a`, column `sum_n`)? (*Checked*:
     SRR6357072, 20,785; SRR6357070 has 19,122.)
  5. **Break it and catch it.** Make four broken practice inputs (a
     truncated file, a quality line one character short, a shuffled
     mate, the same file given as both mates) in a copy of `reads.tsv`
     in `ch15/`, run the script with `ch15/checks/` as its output
     folder, and in `NOTEBOOK.md` record which check caught each and
     its message. Then name one problem the script would miss (a
     mismatched `+` caption).
  6. **(Optional) Two averages on real data.** Change §7's R | Python
     tabset to read `SRR6357070_2.fastq.gz`, compute both averages, and
     compare with `seqkit stats -a` (`AvgQual` 23.28) and Chapter 13's
     script on `_2` (34.88); explain the gap in two sentences.
     (*Checked* by Codex in R and Python: 34.88 and 23.28.)

## Examples and data

- **Toy examples** (made with `printf`, in `ch15/`): `toy.fa` (two
  records, description, wrapped, `N`, lowercase); `multi.fastq` (a
  wrapped record); `at_quality.fastq` (Chapter 6's `@` quality, copied
  here); `toyq.fastq` (`ACGTN` / `FF7F#`); `p_1.fastq`, `p_2.fastq`
  (mates out of order); `short.fastq` (quality one character short);
  `stale.fa` (§3, header changed after indexing); `same_length.fa`
  (§4, two records of one name, one base apart, in two files);
  `slash_1.fastq`, `slash_2.fastq` (§8, `/1` `/2` on the ID);
  `toy_chr.bed` (exercise 3); §9's bad inputs (empty gzip, gzipped
  FASTA, a space in a quality line, a dangling header, a mismatched
  `+` caption). All *checked* except `slash_*` and `toy_chr.bed`
  (Codex checked a two-row BED of this kind).
- **Running dataset:** `data/raw/SRR6357070_1/_2.fastq.gz` (50,000
  reads each, 101 bases; R1 280 `N`, R2 18,842 `N`; *checked*);
  `data/ref/genome.fa.gz` (one sequence `I`, 230,218 bp, 3,838 lines,
  width 60, plain gzip, MD5 `4222a07b…`; *checked*);
  `data/ref/genes.gtf.gz` (599 lines on `I`, 1 on `not_in_genome`;
  *checked*). Four-run state: Chapter 10's six more FASTQs (manifest
  rows from chapter 11). Source and license: nf-core/test-datasets
  (MIT), already in `data/README.md`.
- **Derived files:** `genome.fa` (decompressed, 234,058 bytes, 3,838
  lines, MD5 `e050100d0a9a7d06a8accf8424ad0d98`) and `genome.fa.fai`
  (MD5 `2cd76d936cbfa386b14154506c2041b2`) in the shared folder (all
  *checked* twice, by Codex and on the Mac); a `data/README.md` line for
  derived files (*to decide at drafting*).
- **Where commands run:** laptop throughout; the same commands work on
  a login node (small files), and the check script on real data is a
  job (§9).

## Misconceptions

New entries for `misconceptions.yml` (id, claim, reality, probe), and
revisits of existing ones.

- `phred-is-percent`: "Phred 30 means a 30% chance the base is wrong."
  Reality: Q = −10 log₁₀ p, so Q30 is 1 in 1,000 (0.1%); every 10
  points is ten times fewer errors. Probe: "What error rate does `?`
  stand for?" (Q30, 0.1%). [§6 callout, `tbl-phred-scale`, self-check]
- `chr-names-interchangeable`: "`chr1` and `1` are the same
  chromosome, so tools will match them." Reality: tools compare names
  as exact text; a mismatch gives an error at best and zero
  reads/features with exit 0 at worst. Rename only after checking the
  assembly. Probe: "Your BED uses `chrI` and the genome `I`; the tool
  reports 0 overlaps and no error. Why?" [§4 callout, exercise 3]
- `same-name-same-build`: "If the chromosome names match, the files
  belong together." Reality: two builds can share names and differ in
  sequence and coordinates. Names and lengths can rule a match out;
  only a recorded accession and release, or a sequence digest, confirm
  one. Probe: "A GTF and a genome both use `1`, `2`, …; how do you
  check they belong together?" (Every feature within the `.fai`
  lengths rules out some mismatches; the recorded assembly accession
  and release confirm it; for exact identity, a digest.) [§4 callout,
  `tbl-reference-checks`, the equal-length toy, self-check]
- `equal-counts-means-paired`: "Both mate files have the same number of
  reads, so they are paired correctly." Reality: equal counts are
  necessary, not sufficient; mates must be in the same order. Compare
  the IDs. Probe: Chapter 1's question, now with `seqkit seq -n -i`. [§8
  callout, `fig-paired-files`, self-check]
- `quality-average-is-one-number`: "A file has one average quality;
  tools that disagree are wrong." Reality: the mean of scores and the
  score of the mean error probability differ, a lot when a few bases
  are bad. Probe: the 35.21 vs 26.89 question. [§7 key idea,
  `fig-quality-averages`] Kept as its own entry (final review): its
  claim is about two numbers that are both right, not about an error
  going unnoticed (`no-error-means-right`).
- `index-stays-valid`: "Once a file is indexed, the index stays good."
  Reality: the index describes one exact file; seqkit reused a stale
  `.fai` after the header changed and returned wrong bases with status
  0 (*checked*). Rebuild after any change (`seqkit faidx -U`). Probe:
  "You edit a FASTA header; a region query still works. Is it right?"
  [§3 pitfall, `stale.fa`] (Promoted from candidate: the stale-index
  demo now gives it a probe.)

Revisited (add `15-fasta-fastq` where missing): `open-to-look` (§2),
`grep-at-counts-reads` (§5), `parse-it-myself` (§5),
`no-error-means-correct` (§9, add the chapter), `checksum-proves-correct`
(§9: a checksum says the file is the one you meant, not that it is
valid FASTQ; one sentence, add the chapter if the text uses it).

## Links to other chapters and books

- **Builds on:** Chapter 1 (the first record, mate counts), Chapter 3
  (read-only data, the shared reference, checksums), Chapter 4
  (`AvgQual`, `samtools faidx` in help), Chapter 5 (`head`, `zless`),
  Chapter 6 (line arithmetic and its limits, the quality alphabet,
  `not_in_genome`, `chr` renaming, the mate-ID check), Chapter 7 (line
  endings in §3's self-check), Chapter 8 (strict mode, logs, `.tmp`,
  numbered scripts, git), Chapter 10 (four runs; arrays for checks on
  real data), Chapter 13 (Biopython's numbers, the two averages for one
  read), Chapter 14 (anti-join, optional).
- **Leads to:** Chapter 16 (BAM header `@SQ` lengths against the `.fai`;
  `samtools faidx`; CRAM needs the indexed reference), Chapter 17
  (`bgzip`, BED's 0-based coordinates, GTF names), Chapter 20 (choosing
  and downloading references; SRA headers; assembly reports), Chapter
  26 (nf-core's sample sheet with `fastq_1`/`fastq_2` and single-end
  rows), Chapter 29 (why an index makes a lookup fast), Chapter 31
  (genome indexes for aligners), Chapter 36 (ASCII and beyond); Genomics
  book (read QC, FastQC, trimming paired files); Transcriptomics book
  (strandedness, paired-end quantification).

## Official links to include

- seqkit: documentation and usage page (bioinf.shenwei.me/seqkit), for
  `stats`, `faidx`, `seq`, `pair`, `fx2tab`, `convert`.
- samtools `faidx` manual page (htslib.org/doc/samtools-faidx.html),
  for the `.fai` columns and bgzip support.
- NCBI: FASTA format help page; taxonomy entry 4932; the assembly
  record for R64 only if verified directly before citing (Codex).
- UCSC: `sacCer3.chromAlias.txt` and `sacCer3.chrom.sizes`
  (hgdownload.soe.ucsc.edu/goldenPath/sacCer3/bigZips/), the official
  alias lookup for `tbl-chrom-names` (*checked*).
- htslib `faidx` page (htslib.org/doc/faidx.html): the index format
  and the line-width rule.
- HTS format specifications (samtools.github.io/hts-specs): `@SQ`
  `LN` and `M5` (named in §4, used in Chapter 16).
- Ensembl: *S. cerevisiae* annotation page (assembly R64-1-1,
  `GCA_000146045.2`) and FTP README (`dna`, `dna_sm`, `dna_rm`).
- Illumina: BaseSpace help pages on FASTQ files (header fields) and
  quality scores (binning), as linked in the Codex review (*to check*
  before quoting).
- FastQC source (`PerSequenceQualityScores.java` on GitHub) only if
  the text states how FastQC averages; otherwise its documentation.
- NCBI SRA: FASTQ format notes for downloads (`fasterq-dump` headers;
  detail in Chapter 20).
- Cock et al. 2010 by DOI (open access).
- Biopython `SeqIO` (biopython.org), pyfaidx (GitHub), Bioconductor
  Rsamtools / Biostrings pages (one line each).

## Further reading (candidates)

Final list: 3–6 annotated picks, scite-verified, BibTeX from the DOI
(STYLE-GUIDE §9). Candidates, to verify:

- Cock, Fields, Goto, Heuer & Rice (2010), "The Sanger FASTQ file
  format for sequences with quality scores, and the Solexa/Illumina
  FASTQ variants", *Nucleic Acids Research*: a specification and
  comparison of the widely used FASTQ variants of a de facto format,
  including wrapped records and the encoding ranges. (Strong pick.)
- Ewing & Green (1998), "Base-calling of automated sequencer traces
  using Phred. II. Error probabilities", *Genome Research*: where the
  Phred scale comes from. (Strong pick; check open access.)
- Li et al. (2009), "The Sequence Alignment/Map format and SAMtools",
  *Bioinformatics*: for `faidx`; better kept for Chapter 16's reading
  list, cited here in the text only.
- Shen, Le, Li & Hu (2016), "SeqKit: a cross-platform and ultrafast
  toolkit for FASTA/Q file manipulation", *PLOS ONE*: the tool used
  throughout. (Check whether Appendix B already cites it; reuse the key.)
- Pearson & Lipman (1988), "Improved tools for biological sequence
  comparison", *PNAS*: origin of FASTA (the program that named the
  format). History pick, optional.
- Shotts, *The Linux Command Line* (recurring anchor), only if a
  chapter on `od`/bytes is relevant; probably not.

## Checks to capture

Before drafting (laptop unless said):

Done since the first draft (2026-12-09, re-run after the Codex
review): `printf` decoding (Codex: bash 3.2 and 5.3); the uneven-line,
CRLF, and stale-index `faidx` cases; the read-only `checksums.md5`
append failure; `genome.fa` and `.fai` MD5s and `I:121-130`; the `comm`
line under `LC_ALL=C`; chromosome I's four names and length (UCSC alias
and sizes files, Ensembl REST); the mate-ID MD5; the three single-end
rows; seqkit's false passes and Biopython's parser on the bad inputs;
`seqkit pair`'s output order; 3,315 partial IDs; N per run; R2's two
averages. Still to capture:

1. Exercise 1's `tail -c` / `head -c` command and output.
2. §3's install block, run as printed (now two blocks with an `if`) on
   a fresh catch-up state on the laptop: four `OK` lines, and a second
   paste prints `already installed` and still four `OK` lines. (Nova
   and Ceres *checked* 2026-12-10 on copies of the shared folder:
   four `OK`, setgid and group kept, `ACCCTCCATT`;
   `chapter_15_checks.md` §2. The seqkit behaviors in §3, §8, §9 also
   match on linux-64, §3 there.)
3. Whether `samtools faidx` notices a stale `.fai` (for §3's one
   sentence; `tools` environment).
4. `slash_1/2.fastq`: the suffix check and the stripped comparison.
5. The anti-join tabsets on the reader-facing code once written (the
   logic is *checked*).
6. Ensembl's FTP README wording for `dna`, `dna_sm`, `dna_rm`.
7. Every Biostrings tabset after the post-link setting (fresh book
   folder and an existing one, Mac, WSL, and one cluster): names and
   widths in §2 (does `names()` keep the description?), §3's ten bases,
   §5's two records, §7's averages from records (the cluster run: Nova,
   `chapter_15_checks.md` §4); `library(Biostrings)`
   startup messages (suppress or show); time to read R1; that
   Chapter 2's `pixi install --locked` of the tagged environment prints
   the post-link warning on each platform (the sentence there quotes
   it). *Nova and Ceres done (2026-12-10, `chapter_16_checks.md` §2):*
   the warning appears with the same text; the cold download of
   `GenomeInfoDbData` works from a login node and lands in
   `~/.conda/pkgs/bioc_data_cache` in home (13 MB, worth one clause in
   §2's callout); `pixi reinstall bioconductor-genomeinfodbdata` repairs
   the environment, and Biostrings 2.74.0 loads.
8. The quality calculator against seqkit on the toy and on a real
   read.
9. Who added `kraken:taxid|4932` to the test FASTQ headers
   (nf-core/test-datasets history for `GSE110004`).
10. The run's instrument model (ENA filereport for SRR6357070; the API
   timed out on 2026-12-09) and Illumina's binning levels, before the
   text names either; the Illumina header fields from Illumina's own
   page.
11. seqkit's usage page wording for `AvgQual` (stats) and `fx2tab -q`
   (Codex read it; quote it from the page at drafting).
12. `src/07_check_fastq.sh` once written: summary line in the one-run,
    four-run, stale-count, and absent-count states; the table checks
    (bad header, duplicate run, same path twice); every bad input from
    §9 and its message; exit statuses; runtime on the four-run state.
13. `tests/catchup/ch16.sh` and the `STATE` ≥ 16 step: fresh home,
    repeat run (no change), correct `genome.fa` with a missing or stale
    `.fai`, a reader-owned conflicting `genome.fa`.

## Chapter 14 pass (2026-12-10)

Chapter 14 is drafted (commit `0e426d9`), so the plan was checked
against what it actually leaves behind. Matches, no change: the
catch-up script's `LAST_KNOWN=15`; snapshots `src/06_run_table.R` and
`.py` (so this chapter's script stays `src/07_check_fastq.sh`, and
Chapter 16's `08`); `tests/catchup/ch15.sh` ends with §1's `seqkit
stats -T` line, byte for byte; Chapter 14 adds no packages, so
Biostrings's `env-versions.tsv` row follows Chapter 13's
(`2026-12-09-ch13`); Chapter 14 already links forward to
@sec-fasta-fastq for `chr1` vs `1`; every section id in *Before you
start* exists. Changed: the plan's references to Chapter 14 now cite the
draft, not its plan; §4's Python tab uses Chapter 14's anti-join (outer
merge with `indicator=True`), not `~isin()`, which Chapter 14 shows only
as a membership test (both tabs re-run: `not_in_genome`); tab labels
are the practice files `ch15/explore.R` / `ch15/explore.py`, as in
Chapter 14, not console labels. No new checks on the clusters needed.

## Drafting notes (2026-12-10)

Drafted from this plan. Every value in the chapter comes from
`scripts/ch15_values.sh` (shell; it builds a four-run stand-in project
from the pinned data and runs `scripts/ch15_values.R` and
`scripts/ch15_values.py` for the tabs), or from the commands run
exactly as printed. **Changed from the plan, and why:**

- **Biostrings refuses wrapped FASTQ** (*checked*: `"+" expected at
  beginning of line 3`). §5's tabset now reads `at_quality.fastq` in
  both tabs (2 records) and `multi.fastq` in both: Biopython reads 2
  records, Biostrings stops with that error (`try()`). The text makes
  it the lesson: a format-aware reader reads it right or refuses;
  neither says 2.5. `names()` keeps the whole header (*checked*).
- **The Biostrings rows are checked** on osx-64 with the post-link
  setting: `I` 230,218; `ACCCTCCATT`; R1 35.21 / 26.89 from records,
  5,050,000 scores; R2 34.88 / 23.28; R1 reads in 0.3 s.
  `library(Biostrings)` prints a page of masking messages, so the tab
  uses `suppressPackageStartupMessages()`.
- **The check script uses no shell functions.** shellcheck 0.11.0 (the
  book's) reports SC2218 ("defined later") for any function called
  inside a pipeline, including `{ … } | tee`, a false positive; Chapter
  8 teaches shellcheck, so the script must pass clean. 114 lines with
  comments, against the plan's ~90.
- **Check script, details settled at drafting:** arguments `[table]
  [outdir]`, defaults `data/meta/reads.tsv results` (*to decide* in
  §9). The same file twice is a table check (MD5s compared), stopping
  before any FASTQ is read. The table is written even when a run
  fails (it records the failure) and exit status is 1; only pending
  counts give 0. The capture found three bugs, all fixed: `[[ a < b ]]`
  compares in locale order, not ASCII (the encoding check now uses
  `printf '%d' "'c"`, as §6 teaches); `cmp` inside `$( … | awk)` killed
  the script under `pipefail` on a shuffled mate; a lost plural.
- **Exercise 1** uses `head -c 135 | tail -c 10`, not `tail -c +126 |
  head -c 10`, which gives status 141 under `pipefail` (*checked*).
- **§9's breakages** are one-run tables in `ch15/breaks/`, as Chapter
  14's sets; exercise 5 became three more breakages (`space`, `empty`,
  `dangling`: *checked* messages), since the text already runs the four
  in the plan.
- **`tests/catchup/ch16.sh` ends without Chapter 16's first command**
  (`pixi run samtools --version`): samtools joins the default
  environment in Chapter 16, so Chapter 16's drafting appends it. A
  comment in the file says so.
- **Catch-up script:** the snapshot loop accepts the four-entry
  `checksums.md5` at `STATE` ≥ 16 (Chapter 3's two lines plus the
  derived two) instead of reporting it as the reader's; the repair for
  an environment installed before the setting tests for
  `lib/R/library/GenomeInfoDbData` (no R start on every run).
- **`fig-fastq-record` is referenced, not repeated** (a label can exist
  once per book); the header's fields are the new `fig-fastq-header`.
- **Figures use the `ref` role** (STYLE-GUIDE §2) for genome and index
  bytes, which the plan's color list left out.
- **Chapter 2** shows the full post-link warning under its install
  (captured from a fresh install) with the sentence, and the
  `tbl-setup-by-chapter` row for 16. **Chapter 3**'s sentence is
  changed as *Decisions* 4 says. **`data/README.md`** lists the two
  derived files and their MD5s, under the reference rows.
- **New citations**, scite-verified, BibTeX from the DOI:
  `cock2010sanger` (the DOI record says 2009, online; the printed issue
  is 2010, noted in `references.bib`) and `ewing1998basecalling`.
- **Checked while drafting:** instrument Illumina HiSeq 2500, paired
  (ENA filereport); Ensembl's `dna` / `dna_sm` / `dna_rm` wording
  (README); RefSeq assembly `GCF_000146045.2` (NCBI Datasets, paired
  with `GCA_000146045.2`). **Still to check:** Illumina's FASTQ header
  page (its old BaseSpace URL returns 404; the chapter names the fields
  and links no page); who added `kraken:taxid|4932` (the text says only
  "added while the test data were prepared"); the seqkit usage page's
  exact `AvgQual` wording (the text paraphrases and links it); whether
  `samtools faidx` notices a stale index (the text tells readers to
  rerun it, no claim either way); Chapter 2's warning on WSL.
  **The Biostrings tabs on linux-64 are checked** (Nova, 2026-12-10,
  in the Chapter 16 check folder's environment, R 4.4.3, Biostrings
  2.74.0, from a scratch folder since deleted): every R output the same
  as on the Mac, the wrapped-FASTQ error included.

## After the Codex review of the draft (2026-12-10)

`reviews/chapter_15_codex_review.md`. Each finding was reproduced
before changing anything; all seven are taken, one in part.

1. **Quality bytes** (taken). Tab and NUL in a quality line passed:
   `fx2tab | cut -f 3` hid the bytes after a tab, and `grep` let a NUL
   through. The script now reads `seqkit seq -q` into a file and counts
   what `LC_ALL=C tr -d '!-~\n'` leaves; tab, NUL, CR, and space all
   fail.
2. **The two TSVs** (taken). A last row without a newline was skipped,
   and an empty first field was merged away by `read`'s tab `IFS`. One
   `awk` pass now checks the header, four filled fields, and repeated
   runs, and writes the clean rows both loops read. Count rows are
   counted by path: 0 `pending`, 2+ `duplicate rows for <file>`, a blank
   or non-number `not a count for <file>`, else `mismatch for <file>`.
3. **Publishing the report** (taken). A folder named `fastq_checks.tsv`
   swallowed the report and the script still passed. Now: refused up
   front; the rows go to a `mktemp -d` folder in the output folder (two
   checks never share it, and the file keeps umask permissions, which a
   `mktemp` file would not); `md5sum` runs in an assignment, so `set -e`
   sees it fail. The chapter says which outcomes publish a table,
   shows the run as `… && cat`, and gives each array task its own
   output folder.
4. **Partial install** (taken). The manual block skipped when
   `genome.fa` existed, even with no index. It now counts as installed
   only if `checksums.md5` lists the index and every entry passes;
   otherwise it copies both files with `cp -f` and rewrites the list
   without old `genome.fa` lines. Checked fresh, pasted twice, cut short
   (FASTA only, two-entry list), and stale `.fai`: four `OK` each time.
   The catch-up script's conflicting-reference and foreign-list cases
   are now `✗` (exit 1) with a hint, not `!`: the reader's file is still
   kept, but the script no longer says "Ready for Chapter 16" without a
   reference. The setgid claim is qualified to what the clusters showed.
5. **Identity vs compatibility** (taken). Confirmed that `seqkit sum`
   ignores names (swapped sequences, same digest; `-i` adds IDs). §4
   now separates "which reference was meant" (accession) from "the
   bases are that reference's" (a per-name digest, `seqkit fx2tab -n -i
   -s -I`, as in `@SQ M5`, uppercase), and says neither dates an
   unprovenanced annotation. Table, misconception, self-check, summary,
   command table, and `misconceptions.yml` follow. Ensembl assembly
   record linked.
6. **Mates** (taken). A recompressed copy of R1 passed as R2. The
   same-data check now compares decompressed MD5s. The ID check is
   scoped to one unique ID per pair; the `/1` `/2` and `seqkit pair`
   examples save ID lists only after both parser runs succeed and stop
   on a bad suffix count; interleaved and single-end are described.
7. **Encodings and calculator** (taken in part). Codex's 59–104 and
   64–104 are not the format ranges: Cock et al.'s Table 1 gives
   33–126, 59–126, and 64–126 for all three (Q−5 to 62 for Solexa), and
   says only that raw Illumina scores were expected in 0–40. The
   encoding table now shows the full ranges, with that note. The
   script's comment is corrected (Solexa+64, not Phred+64, fits from
   59). The calculator's axis now grows to the highest score (Q93 gives
   ten decades; checked in the browser with `~`).

Teaching points, all taken: the post-link block loads Biostrings
first and reinstalls only if that fails, without hiding errors (output
captured), and says shell-only readers need it too; Phred wording is
"cuts the estimated error probability tenfold"; `N` and `#` are
matched position by position (the capture checks); the averages
paragraph explains the nonlinearity; "five columns, a name and four
numbers"; Check your understanding accepts `pending` and splits `printf`
from the formula; Exercise 3's `awk` also checks start ≥ 0 and start <
end; the seqkit observations name version 2.14.0; `samtools faidx` with
no region is the index-only rebuild; `**Reality.**` leads every
misconception; the human-genome misconception no longer says "one
screen". **Illumina's FASTQ page loads again** and confirms the header
fields; the table's last field is the sample number, not the index,
and the page is linked.

Tests: `tests/catchup/ch16.sh` now feeds the check script tab and NUL
qualities, a last row without a newline, an empty first field, a
recompressed copy, a duplicate and a blank count row, and an output
path that is a folder (each must exit 1 with its message and never
print `all passed`); `states.sh` expects exit 1 and the `✗` line for a
conflicting `genome.fa`. `scripts/ch15_values.sh` captures every
changed output (install repairs, per-name digests, swapped names, the
new examples) and now runs `pixi run --frozen`.

## SRA and ENA: section 10 (added 2026-12-10)

Austin hit `.sra` files on his first try at getting reads from NCBI,
and asked for enough on SRA in this chapter, with Chapter 20 for more.
New section `sec-fasta-fastq-archives` (§10), placed after the script
so §1–§9 keep their numbers; an early pointer sits after the header
table in §5, and the intro calls §10 a short third sitting.

- **Checked against NCBI first** (2026-12-10): the SRA data formats
  page (`.sra` = SRA Normalized; `.sralite` = SRA Lite, every base of
  a passing read Phred 30, of a rejected read 3; the toolkit defaults
  to Normalized), the download guide (Run Browser: one run, under
  5 Gbases), and the toolkit wiki (`prefetch` 20 GB default
  `--max-size`; `fasterq-dump` split-3 default, uncompressed, about
  17x the `.sra` size in disk). The wiki's header format shows `/1` for
  split output; real `fasterq-dump` 3.4.1 output has none
  (`@SRR3198504.1 1 length=76`, `+` line repeats it). The chapter
  shows the real output.
- **Readers run** only the ENA part (curl is already there): the
  `filereport` for SRR6357070 (47,629,288 pairs, 2 × 2.5 GB), then the
  small run SRR3198504 (yeast WGS, 11,664 pairs, 1.3 MB) downloaded and
  checked with `md5sum -c` against ENA's MD5s. ENA's HTTPS server
  refused about one connection in three during capture, so the loop
  uses `curl --retry 3 --retry-connrefused` (curl 7.52+, fine on RHEL 8
  clusters), and the chapter shows the real refusal lines.
- **SRA Toolkit listings are shown, not run**: the book environment
  has no sra-tools until Chapter 20 (the other session was relocking
  `pixi.toml` for Chapter 16, and the package belongs with Chapter 20's
  downloads). Listings are labeled "Terminal (laptop, after Chapter
  20)" and use `pixi run`. Chapter 20 must add sra-tools (its post-link
  script runs under §2's setting) so they work as printed.
- **SRA Lite** shown with `vdb-config -Q yes`: quality line all `?`
  (886,464 of 886,464 characters); pitfall callout and misconception
  (`sra-file-is-fastq`, `downloaded-qualities-are-original` in
  `misconceptions.yml`).
- Also: learning goal 6, accession table (study → sample → experiment →
  run, GEO/BioProject/SRA), routes table, summary bullet, two command
  rows, exercise 7 (all 18 runs of PRJNA421472; GEO accessions refused
  by ENA), further reading (NCBI and ENA pages), `data/README.md` entry
  for SRR3198504, Chapter 20 stub and `PLAN_CHAPTERS.md`.
- Values: `scripts/ch15_archives.sh` (own pixi environment with
  sra-tools 3.4.1 and seqkit 2.14.0, HOME in the work folder so
  `vdb-config` never touches the real one). Run 2026-12-10, exit 0,
  every value matches the chapter.

## Austin's notes

-

## Decisions (Austin, 2026-12-10)

Taken through an interactive selection. Austin followed the
recommendation on all but 3 and 5.

1. **Index the shared reference:** yes, as a staged, verified install
   (§3); the catch-up script treats `genome.fa`, `genome.fa.fai`, and
   `checksums.md5` as one unit.
2. **samtools:** waits for Chapter 16; `samtools faidx` is named in one
   line here.
3. **Language tabsets:** every step with R or Python code is an R |
   Python tabset in Chapter 14's form (2026-12-09), **and both tabs
   read FASTA and FASTQ records as objects**: Biostrings is added for
   R (not the recommendation, which was numbers only). Scope: FASTA and
   FASTQ (§2, §3, §5, §7). Follow-up, after Biostrings turned out to
   need pixi's post-link scripts for GenomeInfoDbData: **keep
   Biostrings and move the post-link step from Chapter 16 to this
   chapter** (§2, catch-up `STATE` ≥ 15). Chapter 16's plan updated to
   refer back (2026-12-10). The step is for **every** reader, not only
   R readers (2026-12-10, to match the catch-up script and Chapter 16).
10. **Chapter 2's warning** (decided in Chapter 16's plan, 2026-12-10,
    moved here with the setting): one sentence in Chapter 2 beside its
    install says pixi's `Skipped running the post-link scripts`
    warning is expected and this chapter's §2 deals with it.
4. **Split with Chapter 20:** this chapter owns recognizing builds and
   names and checking files against each other; Chapter 20 owns
   choosing and downloading a release. Chapter 3's sentence becomes
   "Which genome release to use is @sec-reference-data; why
   chromosome names differ between sources, and how to check them, is
   @sec-fasta-fastq" (applied when this chapter is drafted).
5. **Observable JS quality calculator:** included (not the
   recommendation), in §7 after the stepped figure (*Interactive
   figure*).
6. **Template chapter label:** dropped from Chapter 15's topics in
   `PLAN_CHAPTERS.md` (and the chapter stub), and series `PLAN.md` §8
   item 3 marked superseded (done 2026-12-10).
7. **`src/run_all.sh`:** unchanged; the check script runs on its own.
8. **FASTQ validation:** seqkit plus the extra checks, inside the bash
   script; the one limit (a `+` line that differs from the header) is
   documented.
9. **Pending counts:** exit status 0, with their own summary line
   naming the fix (was *to decide at drafting*).

## Open questions

- None at the moment.

## Review response (2026-12-09)

`chapter_15_codex_review.md` read in full. Every testable claim was
re-run on the Mac before changing anything (seqkit 2.14.0; Biopython,
dplyr, and pandas from the repository's environment; UCSC's alias and
size files and Ensembl's REST API fetched directly). All confirmed:
appending to the read-only `checksums.md5` fails while `md5sum -c`
still passes on the old entries; `genome.fa` and `.fai` MD5s and
`ACCCTCCATT` for `I:121-130`; `seqkit seq -n -i` exits 0 on an empty
gzip, a gzipped FASTA, a quality line with a space, a dangling header
(printing two IDs), and a mismatched `+` caption, and prints 3,315 IDs
before failing on the truncated file; Biopython's
`FastqGeneralIterator` rejects the FASTA, short quality, dangling
header, and caption cases and accepts an empty file and out-of-range
bytes; `seqkit fx2tab -i` shows the quality string in column 3, joined
for the wrapped toy; `seqkit faidx` leaves an empty `.fai` after an
uneven line, indexes CRLF as 6 bytes for 4 bases, reuses a stale index
(`ed he`, status 0), and `-U` gives `TTTT`; `gzip -dc | head -4` is 141
under `pipefail`; `seqkit pair` follows R2's order; the mate-ID MD5
`57c7e17e…`; the single-end rows SRR6357073–75; SRR6357072 has the
most `N` (20,785); `comm -13` under `LC_ALL=C` gives `not_in_genome`;
UCSC lists `chrI  I  BK006935.2  NC_001133.9` and 230,218 bp; Ensembl
calls the assembly R64-1-1 (`GCA_000146045.2`). The Phred+64 and
Solexa+64 ranges are as in Cock et al. 2010.

What changed:

- **Shared reference as a verified unit (review 1).** §3 learns the
  index on a practice copy, shows a stale index and `-U`, and ends with
  a staged install: build, compare MD5s, make the folder *and*
  `checksums.md5` writable, copy, append, close, four `OK` lines, a
  guard against a second run. Catch-up: no `_shared` snapshots (the
  snapshot loop runs first and would copy a `.fai` beside an unchecked
  FASTA); one `STATE` ≥ 16 step that stages and verifies against MD5s
  in the script, is a no-op when all is correct, repairs a missing or
  stale `.fai` beside a correct FASTA, and keeps a reader's
  conflicting file with a message; `states.sh` gains those cases;
  Chapter 16's readiness needs the verified pair.
- **FASTQ validation boundary (review 2).** §9 (b) lists the false
  passes and what catches each; the script adds the format column,
  positive counts, `min_len` > 0, and a quality-byte check, and
  documents its one limit; `tbl-check-promises` added; `fx2tab -i`
  (column 3) replaces any use of `-q` for looking at characters.
- **Four separate results (review 3).** The script validates
  `reads.tsv` first (header, rows, unique runs, distinct paths,
  different MD5s), then reports `structure`, `mates`, `encoding`, and
  `counts` separately; counts are `match`, `mismatch`, `pending`, or
  `duplicate rows`, an absent table is supported, and pending gets its
  own summary naming Chapter 10's update to `01_count_reads.sh` before
  the rerun; output only after the full run; breakage runs write to
  `ch15/checks/`; the `/1` `/2` suffix case is a small reference
  example; "same file twice" is caught.
- **Alias check vs build check (review 4).** §4 retitled; GTF comment
  lines filtered and `LC_ALL=C` on both sorts and `comm`;
  `tbl-reference-checks` (names, intervals, declared lengths,
  accession and release, digest); an equal-length toy told apart only
  by `seqkit sum`; the fixture's chromosome-I-only reference named as a
  deliberate reduction; names table *checked*; the `-1-1`
  interpretation dropped.
- **Encoding from provenance (review 5).** `tbl-encoding-ranges` with
  the Solexa+64 row; the script takes Phred+33 as declared and checks
  the bytes; binning is "consistent with", and neither the binning nor
  the Kraken tag is attributed; Cock et al. described as a
  specification and comparison of a de facto format.
- **Teaching order and details.** Failures in §9 ordered gzip,
  structure, mates, counts; pair repair optional and checked in full;
  weighting named before the full data in §7, with the equal-length
  remark; `Q30(%)` 92 (seqkit, rounded) vs 91.682% (direct) labeled;
  FastQC's per-read means stated; R2's lower quality kept as a finding
  about these files; deliberate failures inside `if`; previews in the
  capture script avoid status 141; the `awk -F,` line marked as a
  shortcut for this known file; Exercise 2 has a shell route
  (`printf`), Exercise 4 sums `N` over both mates, Exercise 5 adds the
  same-file case and a "name what it misses" step; the stray "optional
  Python block" in *Have* removed.

Where this plan goes differently from the review:

- **Record validation stays with seqkit** (review 2 suggests a FASTQ
  parser if the script promises record validation). The script instead
  promises less, says so, and closes every gap but one with seqkit's
  own columns and a byte check; the remaining gap (a mismatched `+`
  caption) is documented. Biopython's parser is shown as the stricter
  comparison in `tbl-check-promises`. Austin agreed (*Decisions* 8).
- **Pending counts exit 0** (*Decisions* 9): the review asks for a
  separate summary, which the plan has; it does not say whether pending
  should fail the script. The plan treats it as not a failure of the
  files.

