---
title: "Chapter 17 — Intervals, annotation, and variants"
subtitle: "Chapter plan · core · decisions taken"
date: 2026-12-13
---

**Part:** IV — Data, formats, and references · **Label:** core ·
**Status:** chapter drafted 2026-12-14 (*Drafting notes* at the end); plan draft 2026-12-13; open questions decided by Austin
2026-12-14 (*Decisions* near the end; the text below follows them);
revised 2026-12-14 after `chapter_17_codex_review.md` (*After the Codex
review* near the end). Numbers marked *checked*
were run on the Intel Mac on 2026-12-13 in a scratch project
(`$SCRATCH/ch17/proj`, deleted after the plan is agreed) built from
the pinned test data (`genome.fa.gz` `4222a07b…`, `genes.gtf.gz`
`504334f6…`, `SRR6357070_1/_2.fastq.gz` as in `data/README.md`), with
a copy of `setup/pixi.toml` plus the packages this plan proposes
(*Environment* below): samtools, bgzip and tabix 1.24 (HTSlib 1.24),
bedtools 2.31.1, bcftools 1.24, R 4.4.3 with rtracklayer 1.66.0 and
VariantAnnotation 1.52.0, Python 3.12 with pysam and pyranges1 1.5.1.
The BAM was made by Chapter 16's `src/08_align.sh` (snapshot copy),
and gave Chapter 16's numbers (83,718 primary mapped records), so the
scratch project matches what a reader has after Chapter 16. Anything
not run is marked *to check* and listed under *Checks to capture*.

**Model and code style.** Built on `chapter_15.md` (Chapter 16's plan
is not used as a model: it is being updated). Code follows
`STYLE-GUIDE.md` §6 as revised on 2026-12-11/12 (*Commands and their
output*, *Comments in code*, *Where functions come from*), as Chapters
1–15 now do (`plans/code-boxes-revision.md`): transcript boxes where
several short commands print, split boxes where the text belongs
between them, a short comment above every new flag or piece of syntax,
no code annotations, R packages named in comments, `library()` shown
(Bioconductor inside `suppressPackageStartupMessages()`), Python
modules in front of functions. Chapter 16's draft is still to be
revised to that style (~30 `pkg::fun()`); this chapter does not copy
its boxes.

## From `PLAN_CHAPTERS.md`

The topic list as it stood when this plan started (kept as the record,
as Chapter 15's plan does); `PLAN_CHAPTERS.md` and the stub now carry
the expanded list in the chapter's order (2026-12-13).

- BED, GFF3, GTF
- 0-based vs 1-based coordinates, shown on a tiny interval
- VCF structure
- `bgzip` and `tabix`
- `bedtools` basics

**Proposed additions** (inside the existing topics; each is a promise
made by a drafted chapter, listed under *What this chapter builds on*,
or a gap a later chapter would otherwise meet first):

- **Coordinates first, on a toy and on a real gene** (§2): a 10-base
  toy (`ACGTACGTAC`, bases 3–5 = `GTA`) and the start codon of
  YAL069W (`ATG` at GTF 335–337 = BED 334–337, *checked*). A table of
  which formats, tools, and languages count which way, closing
  Chapters 13, 15, and 16's forward links.
- **GTF attributes, properly** (§3): the attribute column read by a
  parser, not by `awk` (Chapters 6, 13, 14 promise it); the feature
  hierarchy (transcript, exon, CDS, start and stop codons; this file has
  no gene lines); a two-exon transcript, so span and spliced length
  differ (Chapter 6's promise).
- **GFF3 beside GTF** (§3): the fixture's own `genes.gff.gz`, which
  says in its first line that gffread made it from the GTF, and a
  five-line toy with `ID` and `Parent`.
- **A real BED from the fixture** (§4): `reference/ngscheckmate.bed`
  (five 2-base intervals inside CDC19, *checked*), and the classic
  GTF-to-BED conversion with its off-by-one.
- **Sorting for intervals** (§4, §7): `sort -k1,1 -k2,2n` and `LC_ALL=C`,
  closing Chapter 6's "sorting coordinates as text breaks interval
  files".
- **One real VCF from the running dataset** (§6): a supplied
  `bcftools mpileup | bcftools call` on Chapter 16's BAM, run as a
  black box (calling belongs to the Genomics book), gives 239 records
  with a real header whose `##contig` length matches the `.fai`
  (*checked*); plus a four-record toy VCF for anatomy.
- **Indel representation and normalization** (§6): the padding base,
  and one deletion written two ways that `bcftools norm -f` makes one
  (*checked*).
- **Plain gzip vs BGZF, and index files in one table** (§7): what
  Chapters 6, 15, and 16 named (`bgzip`, `.gzi`, `.bai`) gathered with
  `.tbi` and `.csi`.
- **A supplied script for the project** (§8): `src/09_check_annotation.sh`
  checks `genes.gtf.gz` against the genome's `.fai` (Chapter 15's
  `tbl-reference-checks` row "feature intervals within the `.fai`
  length", which no chapter has run yet) and writes a sorted, bgzipped,
  tabix-indexed transcript BED (*Decisions* 5).

**Order changed** from the topic list: coordinates come before the
formats (every format section depends on them), and GTF before BED
(readers have met GTF since Chapter 5; BED is then made from it).
`PLAN_CHAPTERS.md` and the chapter stub updated to match on
2026-12-13.

## What this chapter builds on

Promises made by drafted chapters (each is an `@sec-intervals-variants`
link in their text; the chapter keeps them):

- **Chapter 5** (`05-shell-basics.qmd`): the GTF's first line is on
  `not_in_genome`; "GTF is @sec-intervals-variants". Kept in §3 and §8.
- **Chapter 6** (`06-text-tools.qmd`): "Sorting coordinates as text is
  a classic way to break interval files" (misconception `sort-is-numeric`);
  the optional transcript-span `awk` with `match()` taken as given
  ("GTF attributes are @sec-intervals-variants"); "A span on the genome
  is not the length of the spliced transcript; coordinates are
  @sec-intervals-variants"; "`bgzip` is a variant of gzip that allows
  jumping to a position inside the file"; `tbl` rows "indexable
  compression `bgzip f`" and "filter a GTF by feature … an annotation
  package"; exercise 4's extension with supplied attribute commands;
  `fig-awk-fields` ("Reused in Chapter 17", per Chapter 6's plan). Kept
  in §3, §4, §7.
- **Chapter 11** (`11-language-landscape.qmd`): `tbl` row "Genomic
  ranges (genes, peaks, intervals) | GenomicRanges | pyranges | this
  book". Kept in §3 and §5's tabsets.
- **Chapter 13** (`13-python-essentials.qmd`): list slices stop before
  the end, "Genome coordinates have the same 0- versus 1-based
  question"; "reading GTF properly is @sec-intervals-variants"; pysam
  for "BAM, CRAM, and VCF files"; the `+ 1` for GTF spans. Kept in §2,
  §3, §6.
- **Chapter 14** (`14-tabular-data.qmd`): `tbl-delimited-formats` row
  "BED, GTF, GFF3, SAM, VCF | tab | none; each has its own rules";
  Chapter 14's plan leaves the attribute column to this chapter. Kept
  in §3, §4.
- **Chapter 15** (`15-fasta-fastq.qmd`): R counts from 1 and includes
  the end, Python from 0 and leaves it out, "@sec-intervals-variants
  sorts out which is which"; "A reference compressed with `bgzip`
  (blocked gzip, @sec-intervals-variants) can be indexed … `.gzi`";
  `tbl-reference-checks` (names, intervals in bounds, lengths, digests);
  misconception `chr-names-interchangeable`, whose probe is "the tool
  reports 0 overlaps and no error" (bedtools does exactly that,
  *checked*); exercise 3's `sed 's/^chr//'` on a toy BED. Kept in §2,
  §4, §5, §7, §8.
- **Chapter 16** (`16-sam-bam-cram.qmd`): SAM `POS` is 1-based,
  "@sec-intervals-variants compares the counting systems"; Rsamtools
  `pos` 164478 vs pysam `reference_start` 164477, "Neither [is wrong]
  … @sec-intervals-variants"; `samtools view -L regions.bed` in
  `tbl-samtools-commands`; exercise 3, "bgzip itself is
  @sec-intervals-variants's". The BAM `results/align/SRR6357070.sorted.bam`
  and its `.bai`, used in §1, §4, §6. Kept in §2, §4, §6, §7.
- **Appendix B** (`appendices/b-software.qmd`, `scripts/appB_cards.sh`):
  the bcftools card runs on "a stand-in made for the book … To be
  replaced by Chapter 17's fixture once it exists"; `tools.yml` lists
  bedtools, htslib, and bcftools as `taught_in: [sec-intervals-variants]`.
  The card switches to this chapter's toy VCF at drafting (*Decisions*
  9).

**Either language (Chapters 14–15's tabsets).** The required path is
the shell (samtools, bedtools, bcftools, tabix). Wherever R or Python
code appears, it is an **R | Python tabset** in Chapters 14–15's form:
`::: {.panel-tabset group="language"}`, R first, then Python, both tabs
doing the same thing. Here the tabs also carry a lesson of their own:
**the same interval prints as different numbers** in the two tabs,
because R's range packages count from 1 and Python's from 0
(*checked*: CDC19 71786–73288 in R, 71785–73288 in Python). Packages:

| Section | What both tabs do | R | Python |
|:-------:|:------------------|:--|:-------|
| §2 | bases 3–5 of the toy; the toy interval as a range | `substr(s, 3, 5)`; `IRanges(3, 5)` | `s[2:5]`; `pyranges1.PyRanges` with `Start` 2, `End` 5 |
| §3 | read the GTF; CDC19's transcript; attributes as columns | `rtracklayer::import()` → `GRanges` (71786–73288, 21 metadata columns) | `pyranges1.read_gtf()` (71785–73288) |
| §5 | which of the five BED intervals fall in CDC19 | `subsetByOverlaps()` (GenomicRanges) → 5 | `.overlap()` → 5 |
| §6 | read the real VCF; the deletion at 164036 | `VariantAnnotation::readVcf()`; `start()` 164036, `width()` 4, `ref()` `ATTT` | `pysam.VariantFile`; `.pos` 164036, `.start` 164035, `.stop` 164039 |

All four rows *checked* in the scratch environment (§6's R row on
`toy.vcf.gz` and `calls.vcf.gz`; `rtracklayer::import()` of the BED
`I 334 337` gives `335-337`, width 3). VariantAnnotation and
rtracklayer are new packages (*Decisions* 3); pyranges1 is new
for Python (*Decisions* 4).

**Input state.**

| Input | Required baseline (from) | Extra state |
|:------|:-------------------------|:------------|
| `data/ref/genome.fa`, `genome.fa.fai` | the shared reference, indexed (Chapter 15) | — |
| `data/ref/genes.gtf.gz` | the shared reference (Chapter 3) | — |
| `results/align/SRR6357070.sorted.bam` + `.bai` | Chapter 16's `src/08_align.sh` | — |
| Chapter 10's six more FASTQs, Chapter 12–15 files | not needed | — |
| `genes.gff.gz`, `ngscheckmate.bed` | downloaded in this chapter into `ch17/` | — |

One state only: nothing in this chapter depends on Chapter 10's extra
runs.

**Boundaries.**

- **Chapter 6** owns `awk`, `cut`, `sort`; here they appear where a
  format-aware tool is safer (attributes, sorting for an index).
- **Chapter 14** owns joins and TSV reading; BED, GTF, and VCF are
  tab-separated but each has its own rules, which is this chapter.
- **Chapter 15** owns FASTA, `.fai`, region strings like `I:121-130`,
  and checking names between files; here those region strings are
  placed in the full table of counting systems.
- **Chapter 16** owns SAM/BAM/CRAM, `.bai`, and `samtools view`; here
  `samtools view -c -L` is used once, to check a BED against a region
  string.
- **Chapter 18** owns binary and columnar formats; BCF is named here in
  one sentence (`bcftools view -Ob`).
- **Chapter 19** owns databases; Chapter 20 owns *getting*
  annotations (Ensembl's GTF and GFF3, releases, `curl`).
- **Chapter 29** owns why sorting and an index make region queries fast
  (binning, Big-O); here an index is "a table of where each block of
  positions starts".
- **Genomics book** owns variant *calling*, filtering, genotype
  likelihoods (`PL`), and variant annotation (VEP, snpEff); here the
  caller is a black box, as STAR was in Chapter 16, and `QUAL`,
  `FILTER`, and `PL` are named, not interpreted.
- **Transcriptomics book** owns counting reads per gene
  (featureCounts, Salmon); here one region's read count is used only to
  check coordinates, never as expression.
- **Chapter 36** owns text encodings; GFF3's `%3B`-style escapes get
  one sentence.

## Outcome and check

- **Outcome:** readers can convert a position between 0-based
  half-open and 1-based closed counting, and say which one a format,
  tool, or language uses; read GTF, GFF3, BED, and VCF records part by
  part (including GTF attributes and VCF indels); make a correct BED
  from a GTF; answer "what overlaps what" with bedtools; compress and
  index a sorted file with `bgzip` and `tabix` and query it by region;
  and check an annotation against its genome with a supplied script.
- **Check (laptop, no cluster):** from the project folder:

  ```bash
  pixi run bash src/09_check_annotation.sh
  pixi run tabix results/annotation/transcripts.bed.gz I:71786-71786
  ```

  Expected (*to check* with the written script; each value *checked*):
  the summary line `annotation: 124 transcripts on 1 sequence, all
  within the genome; 1 line on a sequence not in the genome
  (not_in_genome), left out` (wording settled at drafting), then one
  BED line, `I 71785 73288 YAL038W 0 +`. Readers explain why the start
  printed (71785) is one less than the position they asked for
  (71786), then run the boundary the other way: `tabix …
  I:71785-71785` prints nothing (*checked* on the scratch BED, revised
  after the Codex review), because base 71785 lies just before CDC19.
  Last, `samtools faidx data/ref/genome.fa I:71786-71788` → `ATG`,
  CDC19's start codon. (The right end is not used for the check: at
  73288 tabix returns CDC19 and the overlapping YAL037C-B, at 73289
  only YAL037C-B, *checked*; an exercise could look CDC19 up there by
  ID.)

  **Second check, by hand:** for the toy `ACGTACGTAC`, write bases 3–5
  as a BED line, a GTF start and end, a region string, and a Python
  slice, and give the length formula for each.

## Learning goals (draft of the opening callout)

By the end of this chapter you should be able to:

1. Convert a position between 0-based half-open and 1-based closed
   counting, and say which one BED, GTF, GFF3, SAM, VCF, region
   strings, R, and Python use.
2. Read a GTF or GFF3 line, including its attributes, and explain how
   transcripts, exons, and CDS lines fit together.
3. Make a BED file from a GTF without an off-by-one error, sort it, and
   check it.
4. Use bedtools to find overlaps, merge intervals, and pull out
   sequence, and explain why mismatched chromosome names give zero
   results without an error.
5. Read a VCF record, including genotypes and indels, compress and
   index it with `bgzip` and `tabix`, and query it by region.

## Before you start (callout) and the catch-up script

Same form as Chapters 11–16 (`plans/book_folder_setup.md`; checklist in
`setup/README.md`, *Adding a chapter*):

- **Know:** `awk` fields and `sort -k` (`@sec-text-tools-sed-awk`,
  `@sec-text-tools-counting`) · compressed files and format-aware tools
  (`@sec-text-tools-compression`, `@sec-text-tools-format-aware`) ·
  running a supplied script and strict mode
  (`@sec-shell-scripts-pipeline`, `@sec-shell-scripts-strict`) · the
  `.fai` index, region strings, and chromosome names
  (`@sec-fasta-fastq-index`, `@sec-fasta-fastq-reference`) · a sorted,
  indexed BAM and `samtools view` (`@sec-sam-bam-cram-index`,
  `@sec-sam-bam-cram-samtools`). The optional R and Python blocks use
  @sec-r-essentials or @sec-python-essentials (slices:
  `@sec-python-essentials-collections`). Every id *checked* in the
  drafted chapters, 2026-12-13.
- **Have:** on the laptop, the book folder as Chapter 16 leaves it:
  the book environment (this chapter's version adds bedtools, bcftools,
  rtracklayer, VariantAnnotation, and pyranges1: download `pixi.toml`
  and `pixi.lock` again as in @sec-book-setup-pixi, or run the catch-up
  script, which replaces an older book version of the pair and keeps a
  copy of yours, as Chapter 16's callout says); the `data/ref` link
  with `genome.fa`, `genome.fa.fai`, and `genes.gtf.gz`
  (@sec-fasta-fastq-index); `results/align/SRR6357070.sorted.bam` and
  its `.bai` (@sec-sam-bam-cram). "This chapter adds
  `src/09_check_annotation.sh` and its indexed transcript BED in
  `results/annotation/`." The callout ends "Skipped ahead? On the
  laptop: `bash ~/bioinf-computing-setup.sh 17`
  (@sec-book-setup-skipping)".
- **Adds to the project:** `src/09_check_annotation.sh` (outputs
  `results/annotation/transcripts.bed.gz` and `.tbi`, git-ignored with
  `results/`). Practice files (the toys, the two downloads, `calls.vcf.gz`,
  the sorted copies) go in `~/bioinf-computing/ch17/`. So drafting
  includes:
  - **Snapshot** `setup/snapshots/ch17/src/09_check_annotation.sh`
    (`block` row; only one chapter block carries
    `filename="src/09_check_annotation.sh"`).
  - **Script:** `LAST_KNOWN` raised to 18. **No `[ "$STATE" -ge 18 ]`
    step:** Chapter 18's plan (*Decisions* 2, 2026-12-14) reads none of
    this chapter's output, so the catch-up script installs the snapshot
    and does not run it (as Chapter 15 did for `fastq_checks.tsv`).
  - **`src/run_all.sh` unchanged** (revised after the Codex review): the
    annotation check runs on its own, as Chapter 15's check script does
    (Chapter 15 *Decisions* 7). The runner's header says "every
    numbered step" but already runs only 01, 02, and 08 (03–07 are
    language and check scripts); that header wording is Chapter 16's
    file to fix, not this chapter's. Not adding 09 also keeps the
    catch-up script's recovery branch (which runs `run_all.sh` when
    Chapter 8's results are missing) doing what it does now.
  - **Environment:** the new packages (*Environment* below) and a row
    for the new pair at the end of `setup/env-versions.tsv`. **In
    place 2026-12-14** as one pair shared with Chapters 18 and 19 (row
    `2026-12-14-ch17-19`): their packages are added too, and no
    package this chapter uses changed version.
  - **Downloads:** `genes.gff.gz` and `ngscheckmate.bed` are practice
    files, so no `manifest.tsv` rows unless a later chapter needs them;
    both get rows in `data/README.md` (series rule: every third-party
    file listed).
  - **Tests:** `tests/catchup/ch17.sh` (written with Chapter 16) ends
    with "Chapter 17's first commands": §1's three commands. New
    `tests/catchup/ch18.sh` (revised after the Codex review): the
    snapshot `src/09_check_annotation.sh` is in place, then Chapter 18's
    first command (its §1 `file` line, Chapter 18's plan). The script's
    own behavior is tested separately, by running it explicitly in the
    same test file as a Chapter 17 behavior check: the fixture's summary
    line, the BED's 124 lines, `tabix … I:71786-71786` giving exactly
    the CDC19 line and `I:71785-71785` giving nothing, and the `.tbi`
    present; plus a small valid GTF (two sequences, a few transcripts,
    none missing from its `.fai`) so no fixture number is built into the
    script; plus each breakage (exit 1 and its message, nothing
    published). Add 18 to CI's list in `.github/workflows/catchup.yml`.
  - **Chapter 2:** a row in `tbl-setup-by-chapter`: "| 18 |
    @sec-intervals-variants's annotation check script
    `src/09_check_annotation.sh` |" (the script only: the catch-up
    script does not run it, so it promises no BED).
  - **Done when** `make check` and `HOME=$(mktemp -d) bash
    tests/catchup/run.sh 18` pass.

## Environment

Proposed additions to `setup/pixi.toml` (*checked*: the copy solves
for linux-64, osx-64, and osx-arm64, and installs on osx-64; lock diff
of the real file *to check* at drafting):

| Package | Feature | Pin | Why |
|:--------|:--------|:----|:----|
| `bedtools` | `formats` | `2.31.*` | §5; resolves to 2.31.1 on all three platforms |
| `bcftools` | `formats` | `1.24.*` | §6; same release as samtools and HTSlib 1.24 already in the environment (the `tools` environment has 1.24 too) |
| `bioconductor-rtracklayer` | `r` | `*` | §3, §5 R tabs: reads GTF, GFF3, BED into `GRanges` (1.66.0) |
| `bioconductor-variantannotation` | `r` | `*` | §6 R tab: `readVcf()` (1.52.0); brings AnnotationDbi, BSgenome, GenomicFeatures, RSQLite |
| `pyranges1` | `python` | `*` | §2, §3, §5 Python tabs (1.5.1; import name `pyranges1`) |

`bgzip` and `tabix` are already there (HTSlib 1.24 comes with samtools,
*checked*: `tabix (htslib) 1.24`); GenomicRanges and IRanges come with
Rsamtools (Chapter 16); pysam (VCF) is there since Chapter 16. No
package needs a new post-link script beyond Chapter 15's setting
(*to check* on a fresh install: the post-link warning lists only
`bioconductor-genomeinfodbdata`). `tools.yml`: bedtools and htslib
change from `environment: null` to the default environment, bcftools
gains it; `make check` compares them with `pixi.lock`.

## Sections

Same pattern as Chapters 1–16: each section opens with something
readers run or work out, then names the idea. **Working directory:**
every command runs from the project folder (`cd ~/bioinf-computing`);
practice files live in `~/bioinf-computing/ch17/` (made with `mkdir -p`
in §2). Everything runs on the **laptop** in seconds (the slowest step,
§6's variant calling, took 5 s, *checked*); a login node would do too.

**Two sittings.** Sitting A (§1–§5): coordinates, annotation, BED, and
bedtools. Sitting B (§6–§8): VCF, bgzip and tabix, and the project
script. Required: all of §1–§8 except blocks marked *optional* or
*reference*.

Visual items in brackets are specified under *Visuals and teaching
aids*.

1. **What this chapter does** (`sec-intervals-variants-intro`).
   Learning-goals callout. One paragraph: the last three chapters gave
   sequences (FASTA, FASTQ) and reads placed on a genome (BAM); this
   chapter is about files that only *point* at places on a genome:
   annotation (GTF, GFF3), intervals (BED), and variants (VCF). Every
   one of them is a table of positions, and the positions are counted
   in two different ways. *Start hands-on (laptop, project folder):*
   one gene in three files.

   ```bash
   # One gene, CDC19: its annotation lines (fields 1-5 and 7)
   gzip -dc data/ref/genes.gtf.gz | grep 'gene_name "CDC19"' | cut -f 1-5,7
   # The first three bases the annotation points at
   pixi run samtools faidx data/ref/genome.fa I:71786-71788
   # How many alignment records overlap the whole transcript
   pixi run samtools view -c results/align/SRR6357070.sorted.bam I:71786-73288
   ```

   Three outputs, so a transcript box (*checked*): five GTF lines (CDS
   71786–73285, exon and transcript 71786–73288, start codon
   71786–71788, stop codon 73286–73288, all `+`); `ATG`; `11093`. What
   this shows (wording revised after the Codex review): the annotation
   gives an interval; the FASTA returns the expected start codon there;
   the BAM returns 11,093 **alignment records** that overlap the
   transcript's span. The lookups work because the three share one
   counting convention. The count alone does not show that the files
   belong together, and it is not an expression value: it includes
   every record the region query finds, whatever its use for
   quantification (Transcriptomics book). Key idea: "Annotation, interval,
   and variant files are tables of positions on a genome. Know how each
   one counts, and check positions against the sequence."
   [key idea; `tbl-position-formats` (the four formats at a glance)]

2. **Counting positions two ways** (`sec-intervals-variants-coordinates`).
   *Start by hand* with a toy readers type:

   ```bash
   mkdir -p ch17
   # A 10-base toy sequence and its index
   printf '>toy\nACGTACGTAC\n' > ch17/toy.fa
   pixi run samtools faidx ch17/toy.fa
   ```

   Readers write down bases 3 to 5 counting from 1 (`GTA`), then run
   `pixi run samtools faidx ch17/toy.fa toy:3-5` → `GTA` (*checked*).
   Then the same bases as BED: `printf 'toy\t2\t5\n' > ch17/toy.bed`,
   `pixi run bedtools getfasta -fi ch17/toy.fa -bed ch17/toy.bed` →
   `>toy:2-5` and `GTA` (*checked*). Same three bases; the header says
   `2-5` because bedtools labels the region in BED's own numbers, and
   samtools' header said `3-5`. Predict first: what would `toy 3 5` in
   the BED give? (`TA`: two bases, 4 and 5.) *Then name it*
   (`fig-coordinate-systems`): **1-based, closed** counting numbers the
   bases 1, 2, 3 … and includes both ends (bases 3 to 5); **0-based,
   half-open** counting numbers the gaps between bases 0, 1, 2 … like
   fence posts, and an interval runs from post 2 to post 5. Length is
   `end − start + 1` in the first, `end − start` in the second; to
   convert an interval, subtract 1 from the start only. An empty
   interval (start = end) is legal in 0-based half-open counting and
   names the point between two bases, which is how BED can mark an
   insertion site; it has no ordinary 1-based closed equivalent (no GTF
   interval or region string), one sentence. *Then the real gene:* YAL069W's start codon, GTF
   335–337: `samtools faidx … I:335-337` → `ATG`; as BED `I 334 337`,
   `bedtools getfasta` → `ATG` (*checked*). **The usual mistake**
   (revised after the Codex review) is copying the GTF numbers into the
   BED unchanged, `I 335 337`: that gives `TG` (*checked*), two bases,
   the `A` lost. Shifting both ends instead (`I 335 338`) gives `TGA`, a
   stop codon (*checked*), named in one sentence as the other way to get
   it wrong. Either way, an off-by-one error is not small when the bases
   matter. **Who counts which way** (`tbl-coordinate-systems`,
   *checked* in each tool's output in this chapter and Chapters 15–16):
   BED 0-based half-open; GTF and GFF3 intervals 1-based closed; SAM
   `POS` and VCF `POS` are 1-based **fields**, single positions, not
   intervals: a SAM record's end follows from its CIGAR (Chapter 16), a
   VCF record's reference span from the length of `REF` (§6); region
   strings (`I:335-337`) in samtools, bcftools, tabix, and pysam's
   `fetch("I:335-337")` 1-based closed, also when the file queried is a
   BED (tabix converts, *checked*: `I:101-101` finds BED `I 100 200`,
   `I:100-100` does not); BAM and BCF store 0-based internally, which
   readers never see; R's range packages (IRanges, GenomicRanges,
   Rsamtools, rtracklayer) 1-based closed; Python slices, pyranges, and
   pysam's **numeric** arguments and attributes (`fetch("I", 334, 337)`,
   `.reference_start`, `.start`/`.stop`) 0-based half-open, while
   pysam's VCF `.pos` keeps the file's 1-based value (`tbl-coordinate-systems`
   gives pysam two rows); the UCSC Genome Browser shows 1-based
   positions on screen and writes BED (one row, link to UCSC's
   coordinate post). *Optional R | Python tabset:* bases 3–5 of the toy string
   (`substr("ACGTACGTAC", 3, 5)` / `"ACGTACGTAC"[2:5]`, both `GTA`)
   and the same interval as a range object, printing `3-5` in R and
   `Start 2, End 5` in Python (*to check*: exact print forms). One
   sentence: the tabs are not inconsistent; each language follows its
   own convention, and converting at the boundary (reading a BED into
   R, writing one from Python) is where errors creep in. Misconception
   `positions-mean-the-same`. [`fig-coordinate-systems`,
   `tbl-coordinate-systems`; misconception callout; interactive
   converter (*Decisions* 7); self-check]

3. **Annotation: GTF and GFF3** (`sec-intervals-variants-annotation`).
   *Start hands-on:* CDC19's exon line in full (`grep … | awk -F'\t'
   '$3 == "exon"'`), and its nine columns named with Chapter 6's
   `fig-awk-fields` (referenced, not repeated) and `tbl-gtf-columns`:
   seqname `I`, source `ensembl`, feature `exon`, start 71786, end
   73288, score `.`, strand `+`, frame `.`, attributes. *Then the
   attribute column:* `key "value";` pairs separated by `; `, with
   spaces inside the column, which is why fields are split on tabs
   (Chapter 6). Every row carries `gene_id`; rows below the gene
   (transcript, exon, CDS, codons) also carry `transcript_id`, while a
   gene row, where a file has one, carries only `gene_id` (Ensembl's
   full GTF; revised after the Codex review). The rest (`gene_name`,
   `gene_biotype`, `exon_number`, …) vary by source.
   *Then the hierarchy:* this file has transcript, exon, CDS,
   start_codon, and stop_codon lines (124, 129, 118, 115, 114,
   *checked*) and **no gene lines** (Ensembl's full GTF has them, one
   sentence; Chapter 20). Two facts readers check with `samtools faidx`:
   CDC19's CDS ends at 73285 and its stop codon is 73286–73288 (`TAA`,
   *checked*): in Ensembl's GTF the CDS leaves out the stop codon; and
   a minus-strand gene's start codon reads backwards (PAU8, YAL068C,
   start codon 2167–2169: `samtools faidx` gives `CAT`, `-i` gives
   `ATG`, *checked*). *Then a two-exon transcript* (Chapter 6's
   promise): TFC3 (YAL001C, minus strand), transcript 147594–151166,
   exons 147594–151006 and 151097–151166 (*checked*). Span 3,573 bp;
   spliced length 3,413 + 70 = 3,483 bp; the 90-bp intron lies between
   (151007–151096). Readers do the arithmetic, then a supplied `awk`
   checks it. Five transcripts in this file have two exons (TFC3, EFB1,
   SNC1, and two tRNAs, *checked*); all others have one, as most yeast
   genes do. [`fig-gtf-hierarchy`]

   *Then GFF3:* download the fixture's GFF3 into `ch17/` (pinned URL,
   `{{< var testdata-url >}}/reference/genes.gff.gz`, MD5
   `d673b6276a02a6c425def5555e5f271a`, 8,572 bytes, *checked*) and
   look at its first lines: `# gffread -F --keep-exon-attrs genes.gtf`,
   `# gffread v0.11.4`, `##gff-version 3` (*checked*). The header
   records the command that made the file (provenance inside the file),
   not proof that it was run on the GTF readers have: the GFF3 was last
   changed in 2019 (`bb09894`), the GTF in 2023 (`cfc925e`, *checked*
   at the pinned commit), and the two now differ (below). The same
   CDC19 exon is `I ensembl exon 71786 73288 . + .` in both files,
   same numbers (both 1-based closed), and only column 9 differs:
   `Parent=YAL038W;exon_id=YAL038W.1;…` (`key=value`, no quotes, `;`
   with no space). **Not every line agrees** (revised after the Codex
   review, *checked*): CDC19's CDS ends at 73285 in the GTF and at
   73288 in the GFF3, which includes the three stop-codon bases; and the
   GFF3 has a CDS row on `I` for YAL069W and one for YAR070C that the
   GTF lacks, while the GTF's only YAL069W CDS row is the one moved to
   `not_in_genome` (119 CDS rows against 118). Converting between the
   dialects can change what a feature means; readers compare one gene
   in both before trusting a converted file. *Name it* (`tbl-gtf-vs-gff3`): GFF3 links lines with
   `ID` and `Parent` instead of repeating `gene_id`/`transcript_id` on
   every line; it has a version line, `###` separators, an optional
   `##FASTA` section, and escapes reserved characters (`%3B` for `;`,
   one sentence, Chapter 36). This converted file also shows what to
   watch for: it has no gene lines, and all 124 transcript rows name
   themselves as their own parent (`ID=YAL069W;Parent=YAL069W`,
   *checked*), a cycle the GFF3 specification treats as an error; tools
   that build the hierarchy may refuse or misread it. So the hierarchy
   is taught with a toy readers type: `##gff-version 3`, a gene, an
   mRNA, and two exons, with distinct IDs (`gene1`, `mRNA1`) and
   `Parent` links pointing up; and `tbl-gtf-vs-gff3` says what Ensembl's
   own GFF3 adds (`ID=gene:…`, `Parent=transcript:…`; *to check* on
   Ensembl's FTP README before quoting). GTF and GFF3 are dialects of
   one nine-column layout, and tools must be told which they get
   (STAR's `--sjdbGTFfile`, featureCounts' `-F`, one line each).
   *Optional R | Python tabset:* read `genes.gtf.gz` with a parser, pick CDC19's
   transcript by `gene_name` and feature, and print its range; the
   attributes arrive as named columns. R prints `I 71786-73288 +`
   (rtracklayer, 1-based); Python prints `Start 71785, End 73288`
   (pyranges1, 0-based) (*checked*). The text names this as §2's lesson
   in real code. Revisit `parse-it-myself` (attributes with `match()`
   break on the next source's spelling). Misconception
   `gtf-gff-same`. [`fig-gtf-hierarchy`, `tbl-gtf-columns`,
   `tbl-gtf-vs-gff3`; misconception callout; self-check]

4. **BED: intervals as a table** (`sec-intervals-variants-bed`).
   *Start hands-on:* a real BED from the fixture, downloaded into
   `ch17/` (`reference/ngscheckmate.bed`, 100 bytes, MD5
   `36446763bb683a429771a297cf0c1a59`, *checked*): five lines, `I
   71839 71841 . 0 .` … `I 71843 71845 . 0 .`. Readers answer before
   reading on: how long is each interval (2 bases), which bases does
   the first cover (71840 and 71841), and are they inside CDC19
   (71786–73288, yes). The nf-core pipeline uses this file as test
   input for NGSCheckMate (a sample-identity tool, named only). *Then
   name it* (`tbl-bed-columns`): three required columns (chrom, start,
   end), then optional name, score (0–1000), strand, and the six more of
   BED12 (thick start/end, color, block count, sizes, starts: how BED
   draws exons, one sentence). The chapter writes tab-separated BED
   (the BED specification also allows other whitespace; tools differ, so
   tabs are the safe choice); no header, though `track` and `browser`
   lines and `#` comments occur; `.` stands for an empty name or
   strand, as in this file, where the specification allows it. bedtools refuses a file whose lines have different
   numbers of fields (`Differing number of BED fields encountered at
   line: 2.  Exiting...`, *checked*). *Then make one:* transcripts from
   the GTF, one `awk` line (supplied, commented): `$3 == "transcript"`,
   `$4 - 1`, `$5`, the `transcript_id` value, score 0, `$7`; then
   `LC_ALL=C sort -k1,1 -k2,2n` → 124 lines, first `I 334 649 YAL069W
   0 +` (*checked*). Why the sort: chromosome as text, start as a
   number; `sort -n` alone, or no `-k`, breaks it (Chapter 6's
   `10091` before `1807`; revisit `sort-is-numeric`). **Same answer two
   ways:** the reads in CDC19 through the BED (`samtools view -c -L
   ch17/cdc19.bed …`) and through the region string (§1) both give
   11,093 (*checked*). And the BED made with the usual mistake, the
   start copied unchanged (`I 71786 73288`), also gives 11,093
   (*checked*): a read count barely notices one base, so counts cannot
   be used to check coordinates; sequence can (§2's `TG` for the same
   mistake on YAL069W's start codon). Misconception
   `off-by-one-shows-up`. [`tbl-bed-columns`; pitfall "convert
   intervals at the boundary" (below); misconception callout;
   self-check]

5. **bedtools: questions about where** (`sec-intervals-variants-bedtools`).
   *Start with a question:* which of the five NGSCheckMate intervals
   fall in an annotated feature? `pixi run bedtools intersect -a
   ch17/ngscheckmate.bed -b data/ref/genes.gtf.gz -wa -wb` (bedtools
   reads the compressed GTF directly and converts it): 15 lines, each
   interval against CDC19's CDS, exon, and transcript rows (5 each,
   *checked*); `-u` for "each interval once" → 5 (*checked*). Then the
   shell equivalent of the language tabs below: filter the GTF to
   transcript rows first (`awk -F'\t' '$3 == "transcript"'`, or the
   transcript BED of §4) and intersect again: 5 lines, all CDC19 (revised
   after the Codex review). *Then three
   more questions on the transcript BED* (`fig-bedtools-ops`, stepped):
   - **merge:** how much of chromosome I is inside some transcript?
     `bedtools merge -i ch17/transcripts.bed` → 105 intervals covering
     145,831 bp (*checked*); merge joins intervals that overlap **or
     touch** (BED `I 10 20` and `I 20 30` become `I 10 30`, *checked*),
     fewer than 124 because transcripts overlap
     (38 overlapping pairs across both strands, *checked*; `-s` keeps
     strands apart, one sentence).
   - **complement:** how much is outside? Needs a *genome file*, two
     columns from the `.fai` (`cut -f 1,2 data/ref/genome.fa.fai >
     ch17/genome.txt`, *checked*: `I 230218`); → 106 intervals, 84,387 bp
     (*checked*). **Same answer two ways:** 145,831 + 84,387 = 230,218,
     the chromosome's length.
   - **getfasta:** sequence for intervals, `-s` for strand, `-name` for
     labels: PAU8's start codon as BED `I 2166 2169 PAU8_start 0 -`
     gives `CAT` without `-s` and `ATG` with it (*checked*).
   *Then name it:* bedtools takes BED, GTF/GFF, VCF, and BAM and
   answers interval questions; `tbl-bedtools-commands` lists
   `intersect` (`-u`, `-v`, `-wa -wb`, `-c`), `merge`, `complement`,
   `getfasta`, `sort`, `slop`, `coverage` (the last two one line each).
   Inputs must agree in chromosome names and, for some commands (`merge`,
   `complement`, `-sorted`), be sorted. **Names that do not match:** a
   one-line BED with `chrI` against the GTF gives 0 overlaps and exit
   status 0, with a warning `***** WARNING: File … has inconsistent
   naming convention for record: chrI …` (printed twice, *checked*).
   Revisit `chr-names-interchangeable` (Chapter 15's probe, now run)
   and `no-error-means-correct`. *Optional R | Python tabset:* the same
   overlap in code: the BED and the GTF read as ranges, CDC19's
   transcript selected, the overlapping BED intervals counted → 5 in
   both (`subsetByOverlaps()` / `.overlap()`, *checked*). [`fig-bedtools-ops`
   (stepped), `tbl-bedtools-commands`; pitfall "zero overlaps is an
   answer to check, not a result"; self-check]

6. **VCF: variants** (`sec-intervals-variants-vcf`). *Start with a toy*
   readers type with `printf` (four records, two samples, checked
   against the genome, *checked*: `bcftools norm -c e -f` passes; MD5
   `0fcca2e78c85b2930bb57cc3a42c3979` *to check* once the printf is
   final): a SNP at 335 (`A`→`G`, the YAL069W start codon's first base),
   a deletion at 1309 (`CA`→`C`), an insertion at 71841 (`G`→`GT`), and
   a multi-allelic site at 71842 (`A`→`T,G`, `FILTER LowQual`), with
   genotypes `0/1 1/1`, `0/1 0/0`, `1/1 ./.`, `1/2 0/1`. Readers read
   each record before the names are given: which base changes, what
   `0/1` means. *Then name it* (`fig-vcf-anatomy`, `tbl-vcf-columns`):
   **meta-information lines** (`##`): `fileformat`, `contig` (with
   length), `FILTER`, `INFO`, and `FORMAT` definitions; one **header
   line** (`#CHROM`); then eight fixed columns (CHROM, POS, ID, REF,
   ALT, QUAL, FILTER, INFO), then FORMAT and one column per sample.
   `POS` is 1-based and is the first base of `REF`; `REF` must match
   the genome (`bcftools norm -c e -f data/ref/genome.fa` stops with
   `Reference allele mismatch at I:71841 .. REF_SEQ:'G' vs VCF:'A'`,
   *checked*, exercise); **simple indels carry a padding base**: the
   deletion `CA`→`C` at 1309 removes the `A` at 1310, and the insertion
   `G`→`GT` adds a `T` after 71841. Three different positions for one
   record (revised after the Codex review): the **anchor** `POS` 1309;
   the **REF span**, bases 1309–1310 (BED `I 1308 1310`); and the
   **deleted base** alone, 1310 (BED `I 1309 1310`). Which one a tool
   uses decides what overlaps the record (`bedtools` and `bcftools
   view -r` use the REF span, so the unchanged padding base counts).
   One sentence: an event at the very first base of a chromosome pads
   on the right instead, the base after (VCF 4.2's definition of `REF`); complex
   events are left to the Genomics book. **Genotypes** (`tbl-genotypes`): `0` the
   reference allele, `1` the first ALT, `2` the second; `/` unphased,
   `|` phased; `.` missing; one number per chromosome copy, so a
   haploid call is `1`. Required and recommended, kept apart (revised
   after the Codex review): VCF 4.2 requires the `##fileformat` line and
   the `#CHROM` header line; it recommends a definition line for every
   key used in `INFO`, `FORMAT`, and `FILTER` (*to check*: the spec's
   exact wording, quoted at drafting), and HTSlib-based tools expect
   them: a `LowQual` without its `##FILTER` line gives
   `[W::vcf_parse_filter] FILTER 'LowQual' at I:71842 is not defined in
   the header` and `Missing headers may cause later processing to fail`
   (*checked*). The toy includes every definition, so it is well formed
   for these tools and for others that read it.
   `bcftools stats` summarizes the toy: 4 records, 2 SNPs, 2 indels, 1
   multi-allelic site (*checked*).

   *Then a real VCF from the running dataset* (supplied, black box).
   Before the command, the text says what the result is (revised after
   the Codex review): a formatting example made in seconds from 50,000
   RNA-seq read pairs on one chromosome, by a caller that assumes two
   chromosome copies; its genotypes are this exercise's caller output,
   not findings about the strain. Calling and judging variants are the
   Genomics book's.

   ```bash
   # Pile up the reads at each position, call variant sites (-v)
   # with the multiallelic caller (-m), write bgzipped VCF (-Oz)
   pixi run bcftools mpileup -f data/ref/genome.fa -a AD,DP \
     results/align/SRR6357070.sorted.bam |
     pixi run bcftools call -mv -Oz -o ch17/calls.vcf.gz
   ```

   (5 s, *checked*; the pipe form *to check* with `pixi run` on both
   sides, or one `pixi run bash -c` line.) Its messages are worth
   reading (*checked*): `[mpileup] maximum number of reads per input
   file set to -d 250` and `Note: none of --samples-file, --ploidy or
   --ploidy-file given, assuming all sites are diploid`: the caller
   assumed two copies of each chromosome; whether that suits these
   cells is a question for the Genomics book. Then `bcftools view -h`
   (the header: `##contig=<ID=I,length=230218>`, the same length as the
   `.fai`, Chapter 15's check; `##reference=file://data/ref/genome.fa`;
   the commands that made the file; sample `WT_REP1` from Chapter 16's
   read group) and the first records. 239 records: 235 SNPs, 4 indels
   (*checked*). **Read it with a tool, not `cut`:** `bcftools query -f
   '%CHROM\t%POS\t%REF\t%ALT[\t%GT]\n'` prints chosen fields; `bcftools
   view -v indels` keeps indels. One of them sits in Chapter 16's
   region (9 records there, *checked*): `I 164036 ATTT ATT`, genotype
   `1/1`, with two depths that readers find in the record: the site's
   `INFO/DP=145` and the sample's `FORMAT/DP=142` (*checked*; the query
   prints both, labeled `%INFO/DP` and `[%DP]`); one of three Ts
   deleted, written at the base before the run.
   **One variant, two spellings:** a toy with that kind of deletion
   written at the end of a run (`228859 AA A`) and at its start
   (`228855 CAAAAA CAAAA`); `bcftools norm -f` turns both into
   `228855 CA C` (`realigned 2`, *checked*): left-aligned and trimmed.
   `bcftools norm -f` makes these two simple representations agree
   against this reference; comparing whole files also depends on how
   multi-allelic and complex records are written (splitting with `-m`,
   one sentence; Genomics book for more). A warning on every read of this file:
   `[W::bcf_hdr_check_sanity] MQ should be declared as Type=Float`
   (*checked*): bcftools 1.24 writes one header line that HTSlib 1.24's
   check dislikes; it is a warning, the tool goes on (*Decisions*
   8). `QUAL`, `FILTER`, `PL`, and the INFO statistics are named, not
   interpreted (Genomics book). BCF, VCF's binary form, in one sentence
   (Chapter 18). *Optional R | Python tabset:* open `calls.vcf.gz`, find the
   deletion at 164036, print its position, REF, ALT, and genotype: R
   (VariantAnnotation) gives `start()` 164036 and `width()` 4, the REF's
   length; pysam gives `.pos` 164036 and `.start` 164035 (*checked*):
   pysam offers both counts on one record. Without an index pysam
   prints `[E::idx_find_and_load] Could not retrieve index file for
   'ch17/calls.vcf.gz'` and still reads it (*checked*): reading every
   record in order needs no index, a region fetch does, which leads into
   §7. Misconceptions `pos-is-the-changed-base`,
   `one-way-to-write-a-variant`. [`fig-vcf-anatomy`, `tbl-vcf-columns`,
   `tbl-genotypes`; misconception callouts; self-check]

7. **bgzip and tabix: jump to a region** (`sec-intervals-variants-tabix`).
   *Start with a failure:* `gzip -c ch17/transcripts.bed >
   ch17/plain.bed.gz`, then `pixi run tabix -p bed ch17/plain.bed.gz` →
   `[tabix] the compression of 'ch17/plain.bed.gz' is not BGZF`, status
   1 (*checked*). Then `pixi run bgzip -k ch17/transcripts.bed` and
   `pixi run tabix -p bed ch17/transcripts.bed.gz` → a `.tbi` beside it;
   `pixi run tabix ch17/transcripts.bed.gz I:71786-71786` → the CDC19
   line (*to check* on this file; the same lookup *checked* on the GTF:
   CDS, exon, transcript lines). *Then name it* (`fig-bgzf-blocks`):
   **BGZF** compresses in independent blocks of up to 64 KB, so a
   reader can start at any block; it is still valid gzip (`gzip -t`
   passes, `zcat` reads it, *checked*), slightly larger (the sorted GTF:
   11,226 bytes bgzipped vs 10,452 for the original gzip, *checked*).
   `htsfile` tells them apart: `unknown gzip-compressed data` vs
   `unknown BGZF-compressed data`, and `VCF version 4.2 BGZF-compressed
   variant calling data` for `calls.vcf.gz` (*checked*). **tabix**
   writes an index (`.tbi`; `.csi` for chromosomes longer than 2^29
   bases, one sentence) listing which block holds which positions, for
   any tab-separated file sorted by chromosome and position: `-p bed`,
   `-p gff`, `-p vcf` set the columns. **Sorting rules:** each
   chromosome's lines together (indexing breaks if a chromosome's lines
   come back after another chromosome's) and starts never decreasing
   within a chromosome; an
   unsorted file fails with `[E::hts_idx_push] Unsorted positions on
   sequence #1: 501 followed by 101` and `tbx_index_build3 failed`
   (*checked*; the positions printed are 1-based, BED's 500 and 100 plus
   one). The fixture's GTF indexes as it is (status 0, *checked*):
   `not_in_genome` comes first but is a separate sequence, and the lines
   on `I` are in start order. A GTF that is not sorted is sorted with
   `grep -v '^#'` plus `LC_ALL=C sort -t $'\t' -k1,1 -k4,4n` before
   `bgzip` (*checked*). **A stale index:** after the file is rewritten
   (a line added), tabix prints `[W::hts_idx_load3] The index file is
   older than the data file` and still printed the right line, status 0
   (*checked* on a three-line toy, rewritten, not just touched). The
   text says only what was seen: the warning comes from the files'
   dates, and a stale index can point into the wrong blocks of a larger
   file, so the answer is not to be trusted; regenerate it with `tabix
   -f` before querying (revised after the Codex review, which asked
   that the behavior be captured, not promised; the capture script
   records both the rewrite and a deliberately aged index on an
   untouched copy). Revisit `index-stays-valid` (here the tool warns; seqkit
   in Chapter 15 did not). VCF: `bcftools index -t ch17/calls.vcf.gz`
   (or `tabix -p vcf`), then `bcftools view -r I:164000-165000` gives
   the 9 records in Chapter 16's region (*checked*). **Every
   index file in one table** (`tbl-index-files`): `.fai` (FASTA, Ch 15),
   `.gzi` (bgzipped FASTA, Ch 15), `.bai`/`.csi` (BAM, Ch 16), `.crai`
   (CRAM, Ch 16), `.tbi`/`.csi` (bgzipped BED, GFF, VCF, here), plus
   aligner indexes (Ch 16, 31): made by, beside which file, what goes
   wrong when stale. Misconception `gz-is-gz`. Cluster note (one
   sentence): large VCFs on shared storage are queried by region with
   their index, never decompressed to read one gene (Chapter 10).
   [`fig-bgzf-blocks`, `tbl-index-files`; pitfall "sort, bgzip, index,
   in that order"; misconception callout; self-check]

8. **Check the annotation: the supplied script** (`sec-intervals-variants-script`).
   *Start with what could go wrong:* readers list what Chapter 15's
   `tbl-reference-checks` says an annotation needs (names in the
   genome; intervals within its lengths) and what §2–§4 added (start ≤
   end, start ≥ 1, nine tab-separated fields, a transcript ID). *Then
   the script:* readers save `src/09_check_annotation.sh` (embedded,
   Chapter 10's convention; about 80 lines with comments, *to check*),
   read it top to bottom (Chapter 8's habit), and run it. Its
   arguments are `[gtf] [fai] [outdir]`, defaults `data/ref/genes.gtf.gz`,
   `data/ref/genome.fa.fai`, `results/annotation`, so the breakage runs
   write to their own folder (revised after the Codex review). Nothing
   about the fixture (124 transcripts, CDC19) is written in the script;
   those numbers belong to the worked example and the tests. It:
   1. checks the inputs exist and `gzip -t` passes; checks the `.fai`:
      five tab-separated columns, columns 2–5 whole numbers, length > 0,
      every name once;
   2. checks the syntax of **every** non-comment GTF line first,
      whatever its sequence (one `awk` pass): nine tab-separated fields;
      start and end whole numbers with 1 ≤ start ≤ end; strand `+`,
      `-`, or `.`; on transcript rows, a `transcript_id`, each once
      (other feature types are not asked for one: a gene row has only
      `gene_id`);
   3. then, for well-formed lines only: lines on sequences missing from
      the `.fai` are a warning with a count, and are left out (here the
      one `not_in_genome` CDS line, *checked*; *Decisions* 5); a line
      whose end is past its sequence's length is a failure; if no
      transcript is left after that (every name missing, as in a GTF
      renamed to `chrI`), the script fails with that message rather
      than writing an empty BED; any failure stops with status 1 and
      names the line and the check;
   4. writes the transcripts as BED6 (§4's conversion: start − 1, end
      unchanged; score 0) into a staging folder made with `mktemp -d`
      inside the output folder, sorted with `LC_ALL=C sort -k1,1
      -k2,2n`, then `bgzip` and `tabix -p bed` there;
   5. checks the staged pair before publishing either file: every
      accepted transcript appears in the BED **by ID with start − 1 and
      the same end** (a join on ID, so a BED with both ends shifted
      fails; a length-only check would not catch that), the line count
      equals the number of accepted transcripts, and a tabix query for
      the first transcript's first base returns that transcript's ID;
   6. publishes: removes any old `transcripts.bed.gz.tbi`, moves the
      BED, then the index, into the output folder. If the run is cut
      off between the two moves, the folder holds a BED with no index
      (tabix then refuses to query it), and the next run rebuilds and
      republishes both from the start, since the script never reuses
      earlier output;
   7. logs to `logs/` and prints one summary line (Outcome).
   The summary and the text describe what passed as a **structure and
   bounds check**: names exist and intervals fit the genome named in
   the `.fai`. It does not establish that the GTF was made for this
   assembly; matching names and lengths cannot (Chapter 15's
   `tbl-reference-checks`, `same-name-same-build`).
   *Then break it* (inputs in `ch17/breaks/`, output to
   `ch17/breaks/out/`, never `results/`): a copy of the GTF with an
   exon past the chromosome's end (end 230219), one with start > end,
   one with a line of eight fields, one renamed to `chrI` throughout
   (no transcript left: fails), and a `.fai` with a name twice. Readers
   see each failure named and that nothing was published. Commit the
   script (Chapter 8's git routine).
   Cluster note: annotations of real genomes are millions of lines; the
   script runs as it is on a login node for small genomes and as a job
   for large ones (one sentence, Chapter 10). [`fig-annotation-check`
   (stepped); pitfall "a check that
   leaves lines out must say so"; self-check]

9. **Summary, check, exercises, further reading.** Summary bullets,
   one per section; *Check your understanding* (the outcome check
   above); a reference table of commands (`tbl-ch17-commands`: task ·
   shell · R · Python · goes further in), "—" where a tab has nothing.

## Visuals and teaching aids

### Figures (SVG, §7)

Color roles (STYLE-GUIDE §2): `ref` for genome sequence (bases,
positions on the chromosome), as Chapter 15's figures; `given` for file
content (GTF, BED, VCF lines); the accent for the part being named (a
coordinate, a padding base, a block boundary); `good` for checks that
pass, `warn` for problems (an off-by-one interval, a name the genome
lacks, an unsorted line); neutral `ink`, `line`, `surface` elsewhere.
Outcomes labeled in text, never color alone.

| Label | Section | Kind | What it shows |
|:------|:-------:|:-----|:--------------|
| `fig-coordinate-systems` | 2 | static | The toy `ACGTACGTAC`: bases numbered 1–10 below (1-based), fence posts 0–10 between them above (0-based); the interval `GTA` bracketed as `3–5` (closed) and `[2, 5)` (half-open); below, how each writes it (GTF `3 5`, BED `2 5`, region `toy:3-5`, slice `[2:5]`) and the two length formulas. |
| `fig-gtf-hierarchy` | 3 | static | TFC3 (YAL001C, minus strand) drawn to scale on a strip: transcript, two exons, the 90-bp intron, CDS, start and stop codons; beside each piece its GTF line (shortened); on the right the GFF3 way, the same pieces linked by `ID`/`Parent` arrows. |
| `fig-bedtools-ops` | 5 | stepped (4 steps) | Three toy intervals A, B, C on one chromosome and two B-file intervals: (1) `intersect -u`; (2) `merge`; (3) `complement` with the genome file; (4) `getfasta -s` on a minus-strand interval, showing the reverse complement. One sentence per step. |
| `fig-vcf-anatomy` | 6 | static | The toy VCF: meta lines, header line, records, with brackets; one record's columns named; below, the reference strip at 1309–1310 with the deleted `A` crossed out and the padding `C` in the accent, and at 71841 the inserted `T`. |
| `fig-bgzf-blocks` | 7 | static | A file as one gzip stream (no way in except from the start) vs the same file as BGZF blocks; a region query `I:71786-71786` goes to the `.tbi`, which names the candidate blocks for that range; the reader decompresses only those and keeps the lines that really overlap (the overlap check, a second step). |
| `fig-annotation-check` | 8 | stepped (5 steps) | The script's path: inputs and `.fai` checked → every line's syntax checked → names and bounds (warning and count for lines on missing sequences; failure if no transcript is left) → BED, bgzip, and index built in a staging folder and checked by ID and coordinates → both published, BED then index. |

`fig-awk-fields` (Chapter 6) is referenced in §3, not redrawn.

### Interactive figure (Observable JS)

- **Coordinate converter** (§2, after `fig-coordinate-systems`;
  *Decisions* 7): two number inputs (start, end) and a choice of
  system (1-based closed or 0-based half-open); a 20-base toy sequence
  with the chosen bases highlighted, and the same interval written in
  the other system, as a BED line, a GTF start/end, a region string,
  and a Python slice, with the length. Nonempty intervals only, said under the inputs (an empty half-open range, start = end, has no GTF or region-string form, §2); invalid input (start > end, out
  of range) named in text. Lesson beside it: "convert the start, never
  the end". Light and dark, text not color alone.

### Tables (§5)

| Label | Section | Columns |
|:------|:-------:|:--------|
| `tbl-position-formats` | 1 | Format · what a line is · counting · typical extensions · index · where it is made (BED, GTF, GFF3, VCF; SAM for comparison) |
| `tbl-coordinate-systems` | 2 | Format, tool, or language · first base is · end included? · bases 3–5 written as · length (BED, GTF/GFF3, SAM `POS`, VCF `POS`, region strings in samtools/bcftools/tabix, BAM/BCF internally, R ranges, Python slices and pyranges, pysam numeric arguments, pysam VCF `.pos`, UCSC browser) |
| `tbl-gtf-columns` | 3 | Column · name · CDC19 exon value · meaning |
| `tbl-gtf-vs-gff3` | 3 | Property · GTF · GFF3 (attribute syntax, required keys, how lines are linked, version line, gene lines in Ensembl's files, typical tools) |
| `tbl-bed-columns` | 4 | Column · name · required? · example (BED3, BED6, BED12) |
| `tbl-bedtools-commands` | 5 | Command · question it answers · example · needs sorted input? |
| `tbl-vcf-columns` | 6 | Column · meaning · value in the toy's first record |
| `tbl-genotypes` | 6 | GT · meaning (`0/0`, `0/1`, `1/1`, `1/2`, `./.`, `0|1`, `1` haploid) |
| `tbl-index-files` | 7 | Index · for · made by · chapter · when stale |
| `tbl-ch17-commands` | 9 | Task · shell · R · Python · goes further in |

### Code (§6)

- **Where commands run:** laptop throughout, `filename="Terminal
  (laptop)"`, from the project folder. `filename="src/09_check_annotation.sh"`
  for the snapshot block only; the breakage runs are labeled `Terminal
  (laptop)`.
- **Output layout (STYLE-GUIDE §6, *Commands and their output*):**
  §1's three commands and the `htsfile`/`gzip -t` checks are transcript
  boxes; §2's predict-then-run steps are split boxes (the question goes
  between command and output); long outputs (`bcftools view -h`, ~40
  lines) are split boxes, shown in full or with lines cut marked
  `…` in the text, never in the output.
- **Comments in code:** every flag on first use (`-k1,1 -k2,2n`, `-wa
  -wb`, `-u`, `-s`, `-name`, `-p bed`, `-f`, `-mv`, `-Oz`, `-a AD,DP`,
  `-c e`, `-r`), `LC_ALL=C`, `$4 - 1`, `\` continuations (comments
  above the whole command), and each `printf` toy ("four VCF records,
  two samples"). No annotations. Tab boxes keep comments under ~62
  characters.
- **Packages:** R comments name rtracklayer (`import()`), GenomicRanges
  (`subsetByOverlaps()`, `start()`, `width()`), IRanges (`IRanges()`),
  and VariantAnnotation (`readVcf()`, `geno()`, `ref()`); `library()`
  in each section's first R box inside `suppressPackageStartupMessages()`.
  VariantAnnotation loads AnnotationDbi, which masks dplyr's `select()`
  (STYLE-GUIDE's own example): the §6 R tab uses no dplyr, so no `::`
  is needed; the text says so only if a reader would meet the clash
  (*to check* whether anything in the tab is masked). Python:
  `import pyranges1 as pr` (*Decisions* 4: `pr` joins the
  STYLE-GUIDE's list of usual aliases), `import pysam`.
- **Tier:** captured, as Chapters 5–16: `scripts/ch17_values.sh` builds a
  scratch project from the pinned data (genome, GTF, GFF3, BED, reads),
  runs Chapter 16's `src/08_align.sh` to make the BAM, makes every toy,
  and prints every value the text shows; `scripts/ch17_values.R` and
  `scripts/ch17_values.py` print the tabs' values. Runs under `set -euo
  pipefail`; deliberate failures inside `if … then … else echo "status
  $?"; fi`; previews without `| head` on a live pipe (status 141, as
  Chapter 15).
- **Tabsets (four):** labels `filename="ch17/explore.R"` and
  `filename="ch17/explore.py"`, as Chapters 14–15; R tabs as transcripts
  (`.r .transcript`, `R console (laptop): ch17/explore.R`), Python file
  tabs keeping one output box (Chapter 13's and 14's practice).

### Plots

- None. Positions are drawn in SVGs; there is nothing measured to plot.

### Animation (manim)

- None. Coordinates and blocks are static or stepped SVGs; the
  converter is the interactive piece.

### Callouts (§3, at most ~3 per screen)

| Section | Type | Content |
|:-------:|:-----|:--------|
| 1 | Learning goals | the five goals above |
| 1 | Key idea | Annotation, interval, and variant files are tables of positions. Know how each counts, and check positions against the sequence. |
| 2 | Misconception | `positions-mean-the-same` |
| 3 | Misconception | `gtf-gff-same` |
| 4 | Pitfall | Convert intervals at the boundary: GTF or GFF3 to BED subtracts 1 from the start only (BED to GTF adds 1 to the start only). A VCF record is not an interval: its anchor (`POS`), its REF span (BED `POS − 1` to `POS − 1 + len(REF)`), and the changed bases differ; say which one you mean (§6's `CA`→`C`). |
| 4 | Misconception | `off-by-one-shows-up` |
| 5 | Pitfall | Zero overlaps and exit status 0 can mean mismatched chromosome names: read the warnings, and check names first (Chapter 15). |
| 6 | Misconception | `pos-is-the-changed-base` |
| 6 | Misconception | `one-way-to-write-a-variant` |
| 7 | Misconception | `gz-is-gz` |
| 7 | Pitfall | Sort, then `bgzip`, then index; rebuild the index whenever the file changes. |
| 8 | Pitfall | A check that leaves lines out must say how many and why. |

### Self-checks and exercises (§4)

- **Self-checks** (one per concept section, answer folded):
  - §2: A BED line reads `I 334 337`. Which bases, counting from 1,
    and how many? (335–337, three.)
  - §2: pysam reports `reference_start` 164477 for a read whose SAM
    `POS` is 164478. Which is wrong? (Neither; Chapter 16's question,
    now with the rule.)
  - §3: A GTF transcript spans 147594–151166 with exons 147594–151006
    and 151097–151166. How long is the spliced transcript? (3,483 bp.)
  - §3: In this GTF, is CDC19's stop codon inside its CDS? (No:
    Ensembl's CDS ends at 73285, the stop codon is 73286–73288.)
  - §4: You convert a GTF exon `335 649` to BED as `335 649`. What is
    wrong, and would a read count reveal it? (Start should be 334; the
    count barely changes, the first base is lost.)
  - §5: `bedtools intersect` returns nothing and exit status 0. Name
    two reasons to check before believing "no overlaps". (Chromosome
    names differ; the files are on different builds or coordinates;
    also: wrong file given.)
  - §6: A VCF record reads `I 1309 . CA C`. Which base is deleted, at
    which position, and what BED interval is the record's REF span?
    (The `A` at 1310; `C` at 1309 is the padding base; REF span BED
    `I 1308 1310`, the deleted base alone `I 1309 1310`.)
  - §6: What does genotype `1/2` mean at a site with `ALT` `T,G`? (One
    copy `T`, one copy `G`; neither is the reference.)
  - §7: `tabix` says the file is not BGZF. What do you run? (`gzip -dc
    … | bgzip > file.gz`, after sorting if needed, then `tabix -p …`.)
  - §7: Why must a file be sorted before tabix can index it? (The
    index maps position ranges to blocks; unsorted lines would put one
    range in many places.)
  - §8: The script reports one line left out. Is the annotation
    usable? (Yes for chromosome I, if you know which line and why; the
    script says.)
- **Exercises** (core: run, inspect, adapt supplied code; laptop):
  1. **One interval, five ways.** For YAL068W-A (GTF transcript
     538–792), write the BED line, the region string, the Python slice
     on the chromosome string, and the length; confirm the first three
     bases with `samtools faidx` and `bedtools getfasta` (same answer
     two ways: `ATG` at `I:538-540`, *checked*).
  2. **Spliced lengths.** Adapt §3's supplied `awk` to print span and
     spliced length for all five two-exon transcripts; check TFC3
     against §3 (3,573 and 3,483).
  3. **BED from GTF, then back.** Make a BED of every exon; convert it
     back to GTF-style start/end with `awk`, and show with `diff` that
     the numbers match the GTF's (same answer two ways).
  4. **Which VCF records overlap transcript spans?** With `bedtools
     intersect -u` and the transcript BED, count the records of
     `calls.vcf.gz` whose REF span overlaps a transcript's span
     (*checked*: 114 of 239) and the ones that do not (`-v`, 125,
     *checked*); then only SNPs (`bcftools view -v snps` first: 113,
     *checked*). State the rule being counted: transcript spans include
     introns, and an indel's REF span includes its unchanged padding
     base, so "overlaps a transcript span" is not "changes a gene's
     coding sequence" (revised after the Codex review).
  5. **Fix a VCF.** A supplied toy has an undefined `FILTER` and a
     wrong `REF`. First read the warning `bcftools view` prints and add
     the missing `##FILTER` line; then run `bcftools norm -c e -f`,
     which stops at the first REF mismatch, and fix the `REF` from
     `samtools faidx`. Two problems, two runs (revised after the Codex
     review: the fail-fast check would otherwise hide the order).
  6. **Index and query.** Sort, bgzip, and tabix-index the fixture's
     GTF, and query TFC3's region; then change one line, query again,
     and record the warning and what `tabix -f` changes.
  7. **Break the script** (§8's breakages, plus one of your own): in
     `NOTEBOOK.md`, record each message and exit status, and name one
     problem the script would not catch (a GTF from another build with
     the same chromosome lengths; Chapter 15's `same-name-same-build`).
  8. **(Optional) In code.** In your language's tab, read the
     transcript BED and the GTF, and print CDC19 from each; explain why
     R prints the same start for both and Python prints the BED's
     number for both.

## Examples and data

- **Toy examples** (made with `printf`, in `ch17/`): `toy.fa` (10
  bases) and `toy.bed`; `cdc19.bed` and its off-by-one twin; `x.bed`
  (PAU8 start codon, minus strand); a five-line GFF3 (`##gff-version 3`,
  gene, mRNA, two exons); `chr.bed` (`chrI`); `toy.vcf` (four records, two samples;
  *checked* against the genome); `norm.vcf` (one deletion written two
  ways); `bad.vcf` (exercise 5); `unsorted.bed`; §8's broken GTF copies.
  All *checked* except the GFF3 toy, `bad.vcf`, and the broken GTFs.
- **Running dataset:** `data/ref/genome.fa` and `.fai` (Chapter 15),
  `data/ref/genes.gtf.gz` (600 lines, 124 transcripts, *checked*),
  `results/align/SRR6357070.sorted.bam` (Chapter 16; 11,093 records in
  CDC19, *checked*).
- **New downloads** (practice, `ch17/`), from the pinned commit
  `9dd6d014…` of nf-core/test-datasets (`rnaseq` branch), MIT:
  `reference/genes.gff.gz` (8,572 bytes, MD5
  `d673b6276a02a6c425def5555e5f271a`; 375 lines: 3 comment lines, 124
  transcript, 129 exon, 119 CDS; *checked*) and
  `reference/ngscheckmate.bed` (100 bytes, MD5
  `36446763bb683a429771a297cf0c1a59`; *checked*). Last commits
  touching each at the pinned commit (for `data/README.md`, as for
  `genes.gtf.gz`): `bb09894` (2019-09-03) and `25f7e7b` (2023-03-31),
  *checked*. The GFF3's 119 CDS rows against the GTF's 118 are
  explained in §3 (the GFF3 predates the GTF's last change).
- **Derived (practice):** `calls.vcf.gz` from the BAM (239 records),
  `transcripts.bed` (124 lines). Not third-party files; made by commands
  in the chapter.
- **Where commands run:** laptop throughout; the same work on a login
  node for files this size; a job for whole-genome VCFs and
  annotations (§7, §8).

## Misconceptions

New entries for `misconceptions.yml` (id, claim, reality, probe), and
revisits.

- `positions-mean-the-same`: "Position 100 means the same base in
  every file." Reality: BED counts from 0 and leaves the end out; GTF,
  GFF3, SAM, VCF, and region strings count from 1 and include the end;
  R's range packages follow 1, Python's 0. Convert the start, never the
  end. Probe: "A BED line `I 334 337` and a GTF line `335 337`: same
  bases?" (Yes.) [§2 callout, `tbl-coordinate-systems`, self-check]
- `off-by-one-shows-up`: "If my coordinates were off by one, my results
  would look wrong." Reality: read counts barely move (11,093 both ways
  for CDC19, *checked*); sequence does (copying the GTF start into a
  BED turns YAL069W's `ATG` into `TG`, *checked*). Check
  coordinates against the sequence, not against counts. Probe: "Your
  BED of exons gives the same read counts as the GTF. Is the conversion
  right?" (Not proven: compare the first bases.) [§4 callout]
- `gtf-gff-same`: "GTF and GFF3 are the same format with different
  extensions." Reality: same nine columns, different attribute syntax
  and linking rules; tools ask which one they get. Probe: "Your tool
  wants `gene_id` and finds none in a GFF3. Why?" (GFF3 links with
  `ID`/`Parent`; `gene_id` is GTF's.) [§3 callout, `tbl-gtf-vs-gff3`]
- `pos-is-the-changed-base`: "A VCF indel's POS is the first changed
  base." Reality: for a simple indel, POS is the padding base before
  the change (after it, at a chromosome's first base); the inserted or
  deleted bases follow it, and the record's REF span includes the
  unchanged padding base. Probe: the `CA`→`C` record.
  [§6 callout, `fig-vcf-anatomy`, self-check]
- `one-way-to-write-a-variant`: "Two files with the same variant will
  have the same line." Reality: an indel in a repeat can be written at
  several positions; normalize both files against the same reference
  (`bcftools norm -f`) before comparing. Probe: the two spellings in
  `norm.vcf`. [§6 callout]
- `gz-is-gz`: "A `.gz` file is a `.gz` file; any gzip will do for an
  index." Reality: indexing needs BGZF (`bgzip`), which is valid gzip
  but blocked; plain gzip cannot be entered in the middle. Probe: the
  tabix "not BGZF" error. [§7 callout] (Close to Chapter 16's
  `cram-is-just-smaller-bam` family; kept separate: different file.)

Revisited (add `17-intervals-variants` to their chapters): `sort-is-numeric`
(§4), `parse-it-myself` (§3), `chr-names-interchangeable` (§5, the probe
run), `index-stays-valid` (§7), `no-error-means-correct` (§5),
`same-name-same-build` (exercise 7), `index-is-optional` (Chapter 16's,
§7, if its wording fits; *to check*).

## Links to other chapters and books

- **Builds on:** Chapter 5 (the GTF's first line), Chapter 6 (`awk`
  fields, `sort -k`, `fig-awk-fields`, bgzip named), Chapter 8 (strict
  mode, `.tmp`, logs, supplied scripts), Chapter 10 (jobs for large
  files), Chapter 13 (slices; pysam named), Chapter 14 (TSV rules),
  Chapter 15 (`.fai`, region strings, chromosome names,
  `tbl-reference-checks`, `.gzi`), Chapter 16 (BAM, `.bai`, `samtools
  view -L`, Rsamtools vs pysam positions, BGZF exercise).
- **Leads to:** Chapter 18 (BCF; Parquet for large interval tables),
  Chapter 19 (querying annotation tables), Chapter 20 (downloading
  Ensembl GTF and GFF3 releases), Chapter 26 (nf-core uses GTF, BED, and
  bgzipped VCF inputs), Chapter 29 (why sorted files and indexes make
  region queries fast), Appendix B (bedtools, htslib, bcftools cards);
  Genomics book (variant calling, filtering, annotation); Transcriptomics
  book (GTF in quantification).

## Official links to include

- UCSC: BED format page (genome.ucsc.edu/FAQ/FAQformat.html#format1)
  and UCSC's post "The UCSC Genome Browser coordinate counting systems"
  (genome-blog.gi.ucsc.edu/blog/2016/12/12/the-ucsc-genome-browser-coordinate-counting-systems/,
  UCSC's own blog).
- GA4GH BED specification (samtools.github.io/hts-specs/BEDv1.pdf).
- Ensembl GTF/GFF format page (ensembl.org/info/website/upload/gff.html)
  and FTP README for GTF and GFF3 files.
- GFF3 specification (Sequence Ontology, github.com/The-Sequence-Ontology/Specifications/blob/master/gff3.md).
- VCF specification (samtools.github.io/hts-specs/VCFv4.2.pdf; 4.3
  and 4.5 named).
- HTSlib `bgzip` and `tabix` manual pages (htslib.org/doc/bgzip.html,
  htslib.org/doc/tabix.html); `htsfile`.
- bcftools manual (samtools.github.io/bcftools/bcftools.html), for
  `view`, `query`, `norm`, `index`, `stats`, `mpileup`, `call`.
- bedtools documentation (bedtools.readthedocs.io), for `intersect`,
  `merge`, `complement`, `getfasta`.
- gffread (github.com/gpertea/gffread), one link where the GFF3's
  header names it.
- NGSCheckMate (github.com/parklab/NGSCheckMate), one link where the
  BED's purpose is named.
- rtracklayer, GenomicRanges, VariantAnnotation (Bioconductor pages);
  pysam (pysam.readthedocs.io); pyranges1 (its documentation site,
  *to check* URL).

## Further reading (candidates)

Final list: 3–6 annotated picks, scite-verified, BibTeX from the DOI
(STYLE-GUIDE §9). Candidates, to verify:

- Quinlan & Hall (2010), "BEDTools: a flexible suite of utilities for
  comparing genomic features", *Bioinformatics*
  (10.1093/bioinformatics/btq033; already in `tools.yml`, check whether
  `references.bib` has it). Strong pick.
- Danecek et al. (2011), "The variant call format and VCFtools",
  *Bioinformatics*: where VCF was defined. Strong pick.
- Danecek et al. (2021), "Twelve years of SAMtools and BCFtools",
  *GigaScience* (10.1093/gigascience/giab007; in `tools.yml` for
  htslib): bgzip, tabix, bcftools. Probably already cited by Chapter 16;
  reuse the key.
- Li (2011), "Tabix: fast retrieval of sequence features from generic
  TAB-delimited files", *Bioinformatics*: BGZF and the index.
- Tan, Abecasis & Kang (2015), "Unified representation of genetic
  variants", *Bioinformatics*: normalization (left-align and trim).
- Lawrence et al. (2013), "Software for computing and annotating
  genomic ranges", *PLOS Computational Biology*: GenomicRanges, for R
  readers. Optional.
- Pertea & Pertea (2020), "GFF Utilities: GffRead and GffCompare",
  *F1000Research*: only if gffread is more than named.

## Checks to capture

Done in the scratch project on 2026-12-13 (*checked* above): §1's
three outputs; toy and YAL069W coordinates, off-by-one `TGA`; tabix's
region conversion on a BED; CDC19 CDS/stop and PAU8 `CAT`/`ATG`; TFC3
exons; feature and biotype counts; the GFF3 header and exon line; both
downloads' MD5s; the transcript BED (124 lines); `-L` vs region (11,093
both, off-by-one too); merge/complement totals; bedtools with `chrI`;
mixed BED field counts; the real VCF (239/235/4, header, the 164036
deletion, messages, MQ warning); the toy VCF (`norm -c e`, stats,
undefined FILTER); `norm` realigning two spellings; tabix on plain gzip,
unsorted, stale, sorted GTF; `htsfile`; BGZF size; all four tabsets'
values; the environment solve on three platforms. Still to capture:

1. The real `setup/pixi.toml` change and lock diff (only the five
   packages and their dependencies new); fresh install on osx-64,
   linux-64 (Nova or Ceres), and WSL; post-link warning unchanged;
   install size and time added (VariantAnnotation's dependencies).
2. `library(VariantAnnotation)` startup: what it masks, time to load;
   `library(rtracklayer)` likewise.
3. pyranges1: print forms for §2's toy range (the alias is decided, `pr`).
4. ~~`bedtools intersect … -wa -wb` on the `.gz` GTF~~ (done 2026-12-14:
   15 lines, 5 each CDS, exon, transcript; `-u` 5).
5. `tabix results/annotation/transcripts.bed.gz I:71786-71786` once the
   script exists (on the scratch BED: exactly the CDC19 line, and
   nothing for `I:71785-71785`, *checked*).
6. The pipe of two `pixi run` commands in §6 (or a single `pixi run
   bash -c`), under `set -euo pipefail` in the capture script.
7. The toy VCF's final bytes and MD5; the GFF3 toy; `bad.vcf`.
8. ~~Exercise 1's bases; exercise 4's counts~~ (done 2026-12-14: `ATG`; 114, 125, 113 SNPs).
9. `src/09_check_annotation.sh` once written: summary line, each
   breakage's message and status, runtime; ShellCheck clean (Chapter 15
   found SC2218 with functions in pipelines: avoid them again).
10. ~~Last commits touching the downloads~~ (done 2026-12-14:
    `genes.gff.gz` `bb09894`, 2019-09-03; `ngscheckmate.bed` `25f7e7b`,
    2023-03-31; for `data/README.md`). The GFF3's 119 CDS rows are
    explained (§3: stop codons included, two extra rows, one row moved
    to `not_in_genome` in the GTF).
11. Ensembl's GFF3 attribute style (`ID=gene:…`) from its FTP README.
    (UCSC's coordinate post found: genome-blog.gi.ucsc.edu, 2016-12-12.)
12. The same values on linux-64 (one cluster), as Chapter 15's checks
    did.
13. The stale-index behavior on a deliberately aged index of an
    untouched copy (`touch -d` on the data file), beside the rewrite
    already captured.
14. The script's breakages and the small valid GTF (`tests/catchup/ch18.sh`).

## After the Codex review of the plan (2026-12-14)

`chapter_17_codex_review.md`. Every testable claim was rerun in the
scratch project first; all reproduced: Chapter 18 reads none of this
chapter's output; `TG` for the start-only mistake; `ATG` at
`I:538-540`; tabix boundaries (71786 CDC19 only, 71785 nothing, 73288
CDC19 and YAL037C-B, 73289 YAL037C-B only); 15 rows from the
all-feature intersect; 9 records in `I:164000-165000`; 114 / 125 /
113 for exercise 4; `INFO/DP=145` and `FORMAT/DP=142`; all 124 GFF3
transcripts self-parented; CDC19's GFF3 CDS ending at 73288; the CDS
row differences (YAL069W and YAR070C extra in the GFF3, YAL069W on
`not_in_genome` in the GTF); merge joining touching intervals; the two
last commits (`bb09894`, `25f7e7b`; the GTF's is `cfc925e`, 2023).

Taken:

1. **Catch-up contract** (taken in part): no `STATE` ≥ 18 step;
   `ch18.sh` checks the snapshot and Chapter 18's first command, and
   tests the script by running it explicitly; Chapter 2's row promises
   the script only.
2. **The script** (taken): arguments for all inputs and the output
   folder; no fixture numbers inside; `.fai` checked (numbers, unique
   names); syntax checked before unknown sequences are skipped; fails
   when no transcript is left; staged output checked by ID and
   coordinates, not lengths; BED then index published, with what a
   cut-off run leaves and how a rerun recovers; described as a
   structure and bounds check, not assembly identity; a small valid GTF
   in the tests.
3. **VCF anchor, REF span, changed bases** (taken): the coordinate
   list treats SAM and VCF `POS` as 1-based fields (SAM's end from the
   CIGAR); the `CA`→`C` example gives all three; the §4 pitfall no
   longer says "VCF to BED subtracts 1"; exercise 4 renamed with its
   overlap rule; the padding rule limited to simple events, with the
   first-base exception; pysam's numeric arguments and `.start`/`.stop`
   listed apart from region strings and `.pos`.
4. **GFF3** (taken): the fixture teaches provenance and its own
   limits (self-parent cycles, no gene lines, the CDS differences, a
   header that records a command, not this exact GTF); the toy teaches
   the hierarchy, with `##gff-version 3` and distinct IDs; GTF
   attribute rules by feature type.
5. **Real VCF framing** (taken): what the calls are (RNA-seq,
   50,000 pairs, one chromosome, diploid assumed) stated before the
   count; required vs recommended header lines kept apart; `norm`'s
   claim limited to the two simple representations; exercise 5 split
   into two runs.

Teaching details, taken: the start-only off-by-one (`TG`) as the main
example, `TGA` as the other mistake; empty half-open ranges excluded
from the converter; tab-separated BED as the chapter's choice; `.` per
field; merge joins touching intervals; the tabix sorting rule in full;
the index figure shows candidate blocks then an overlap check; the
outcome check gains the negative boundary; §1's wording ("alignment
records", what the lookups do and do not show); every tabset marked
optional; §5's shell path filtered to transcript rows; both depths
labeled; the drafting references closed.

Where this plan goes differently from the review:

- **`src/run_all.sh` stays as it is** (the review asks to decide). The
  check runs on its own, as Chapter 15's does (its *Decisions* 7); the
  runner already leaves out 03–07, so its "every numbered step" header
  is inaccurate before this chapter, and fixing it belongs to Chapter
  16's file (being revised in another session) or to Chapter 25's
  workflow discussion. Leaving it unchanged also keeps the catch-up
  recovery branch unchanged.
- **The stale-index claim was already captured on a real rewrite**,
  not promised: a three-line toy was rewritten with a new line, and
  tabix warned and still printed the right line. The plan now says
  exactly that, adds that a larger file can give wrong answers, tells
  readers to rebuild, and adds the aged-index case to the captures as
  the review suggests; the claim itself stays.
- **`From PLAN_CHAPTERS.md` keeps the original list** (the review asks
  for the current wording): the section is the record of where the plan
  started, as in Chapter 15's plan; a note points to the updated
  `PLAN_CHAPTERS.md` entry instead.

## Austin's notes

-

## Decisions (Austin, 2026-12-14)

Taken through an interactive selection. Austin followed the
recommendation on all but 10.

1. **Real VCF:** yes, toy and real: §6 calls variants from Chapter 16's
   BAM with the supplied `bcftools mpileup | call` (black box), beside
   the four-record toy.
2. **bedtools and bcftools:** in the default environment (`formats`
   feature), pinned `2.31.*` and `1.24.*`; bcftools stays in `tools`
   too.
3. **R packages:** rtracklayer and VariantAnnotation both join the `r`
   feature (AnnotationDbi's `select()` mask handled as STYLE-GUIDE §6
   says, if the tab ever meets it).
4. **Python:** pyranges1, imported as `import pyranges1 as pr`; add
   `pr` to STYLE-GUIDE §6's list of usual aliases
   (`book-bioinf-theme`, committed locally, then copied into the book)
   when the chapter is drafted.
5. **Project step:** `src/09_check_annotation.sh` as in §8. Lines on
   sequences missing from the genome: a warning with a count, left out,
   exit 0; malformed or out-of-bounds lines: failure, exit 1.
6. **Downloads:** both `genes.gff.gz` and `ngscheckmate.bed` into
   `ch17/`, with `data/README.md` rows (no manifest rows).
7. **Coordinate converter (Observable JS):** included in §2.
8. **bcftools' `MQ` warning:** shown as printed and explained in one
   sentence.
9. **Appendix B:** the bcftools card switches from the stand-in to this
   chapter's `toy.vcf` at drafting (`scripts/appB_cards.sh`, numbers
   re-captured).
10. **`fig-annotation-check`:** included (not the recommendation): a
    five-step stepped figure in §8.

## Open questions

- None at the moment.

## Drafting notes

Drafted 2026-12-14 (Austin's okay the same day). Every value in the
chapter is printed and checked by `scripts/ch17_values.sh` (with
`ch17_values.R` and `.py`), which builds a stand-in home as Chapter 16
leaves it and runs the chapter's commands in order (about a minute
once the STAR index and BAM exist; the script activates the
environment once with `pixi shell-hook`, because `pixi run` before
every command took several seconds each).

Where the chapter differs from the plan above:

- **19 overlapping pairs, not 38.** The plan's 38 counted each pair
  twice (A–B and B–A in the self-intersect). The chapter says "19 pairs
  of transcripts overlap".
- **`htsfile` names the BED:** `BED gzip-compressed genomic region data`
  and `BED BGZF-compressed genomic region data`, not "unknown …"
  (the plan's capture was on another file).
- **Mixed BED field counts:** `Differing number of BED fields
  encountered at line: 2` comes from `bedtools sort`; `merge` and
  `intersect` say `Type checker found wrong number of fields`. The
  chapter shows `sort`.
- **Ensembl's GFF3 checked** (*Checks to capture* 11): release 63's
  chromosome I file has `ID=gene:YAL069W`,
  `ID=transcript:YAL069W_mRNA;Parent=gene:YAL069W`, real `%3B` escapes
  in descriptions, and its CDS includes the stop codon (335–649, like
  the fixture's GFF3), so `tbl-gtf-vs-gff3` has a CDS row.
- **The real VCF's 228855 deletion** (`CAAAAA CAAAA`) is the same
  variant as the normalization toy; the chapter links the two.
- **The toy deletion at 1309** removes the first of five `A`s; the text
  says so in one parenthesis (the link to normalization).
- **Toy VCF MD5** `cf71246f863f00df8b011639d54eb8df` (*Checks to
  capture* 7); GFF3 toy `89dcba9ed2c5e339208b0a5100faf9b8`; `bad.vcf`
  is made from the toy with `grep -v` and `awk` (exercise 5), MD5
  `96938007e589c9c65c4697a0c6b6c9c0`.
- **The script** is 147 lines with comments (plan: about 80), ShellCheck
  clean; breakages print `<file>: line <n>: <check>` or `no transcript
  on a sequence named in <fai>`, exit 1, nothing published.
  `tests/catchup/ch18.sh` adds a bad strand, a missing
  `transcript_id`, and a cut-off gzip.
- **Figure colors:** GTF and the BED made from it are `ref` (STYLE-GUIDE
  §2 lists GTF under `ref`), not `given` as *Visuals* said; VCF content
  stays `given`. No figure uses `solve`; the accent is a thick ink
  outline, as in `fai-offsets.svg`.
- **VariantAnnotation load:** about 7 s; its `select()` masks dplyr's,
  said in one sentence in the R tab (the tab uses no dplyr).
- **Linux checked** (*Checks to capture* 1 and 12, `chapter_17_checks.md`):
  fresh installs on Nova, Ceres, Ubuntu 26.04, and WSL (79,137 files, the
  same post-link warning); all 93 value checks pass on all four;
  `run.sh 18` passes on Ubuntu 26.04 (Docker) and WSL. The lock diff
  adds packages only.
- **Appendix B:** the bcftools card runs on `inputs/toy.vcf` (3 of 4
  records kept, 617 bytes, captured with the tools environment's
  bcftools 1.24); `scripts/appB_cards.sh` writes the same file. The
  card's time and memory lines were not re-measured.
- **After the chapter review** (`reviews/chapter_17_codex_review.md`,
  2026-12-15): the script (now 176 lines) reads attributes pair by pair
  (`id_of()`), refuses a folder with an output's name, removes a
  leftover `.csi`, checks each staged ID once with its strand, and runs
  `md5sum` as its own command; the stale-index steps age the index with
  `touch -d`; exercise 6 works on a copy. `ch18.sh` asserts exit 1
  exactly and covers these cases; `ch17_values.sh` now makes 104 checks
  (rerun on osx-64 only; the four Linux runs above predate this).
  Not taken: a lock against parallel runs (one sentence instead), and
  weakening the CDS/stop-codon row (Ensembl release 63's GTF and GFF3
  and the GFF3 specification support it).
