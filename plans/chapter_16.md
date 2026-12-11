---
title: "Chapter 16 — Alignment formats: SAM, BAM, CRAM"
subtitle: "Chapter plan · core · agreed · drafted"
date: 2026-12-09
---

**Part:** IV — Data, formats, and references · **Label:** core ·
**Status:** plan draft, 2026-12-09; revised the same day after
`chapter_16_codex_review.md` (*Review response* at the end).
**Agreed (Austin, 2026-12-10; final review the same day, Open question 11 decided):** `PLAN_CHAPTERS.md` and
`misconceptions.yml` updated to match. Written while
`chapter_14.md` and `chapter_15.md` were being planned; reconciled with
both the same day (script number 08 after Chapter 14's `06` and Chapter
15's `07`; `genome.fa` and `genome.fa.fai` from Chapter 15; the shared
reference folder is read-only). Section labels in Chapter 15 are left
for its draft (marked *label from Ch 15*; filled in 2026-12-10 from the Chapter 15 draft). Numbers marked *checked* were run on the
Intel Mac on 2026-12-09 in a scratch folder (not the reader's project),
with the pinned test data (`testdata-url`, commit `9dd6d01`), samtools
1.24 (HTSlib 1.24) and STAR 2.7.11b, the versions already in
`setup/pixi.lock`'s `tools` environment for all three platforms
(linux-64, osx-64, osx-arm64; an earlier run with STAR 2.7.10b, which
`pixi exec` picked on its own, gave the same counts), and
pysam 0.24.1 and Rsamtools 2.22.0 (Bioconductor, R 4.4) through `pixi
exec`. Anything not checked is marked *to
check* and listed under *Checks to capture*.

## From `PLAN_CHAPTERS.md`

- SAM fields and flags
- BAM and CRAM: binary and compressed
- `samtools` basics
- Sorting and indexing (`.bai`)
- A BAM, its index, and its reference must stay matched

**Additions** (all inside existing topics; in `PLAN_CHAPTERS.md`
since 2026-12-10):

- **Where a BAM comes from** (§2): readers make their own BAM from
  `SRR6357070` with a supplied script (STAR, then samtools). The
  aligner is a black box here: how it works is Chapter 31 (idea) and
  Transcriptomics (in depth). Without this, a reader who skipped
  Appendix B has no BAM at all.
- **Records vs reads vs pairs** (§4): the three numbers in
  `flagstat` that readers confuse most.
- **CIGAR, MAPQ, and tags** (§5), inside "SAM fields".
- **Checking a BAM is whole, and what that check cannot prove** (§9):
  `samtools quickcheck` (header and EOF marker only) versus a
  checksum or a full read, tying back to checksums after a transfer (Chapter 9).
- **Reading a pipeline's header** (§9): the `@PG` lines of nf-core's
  own test BAM as provenance, and its extra `@SQ` line as a real
  reference mismatch.
- **Reading a BAM in code, in R or Python** (§10): Chapter 11's
  Rsamtools / pysam row and Chapter 13's pysam promise, as an R |
  Python tabset like Chapter 14's.
- **Sorting on a cluster** (§11, extension): memory per thread,
  temporary files, `-T`.

## What this chapter builds on

Promises made by drafted chapters (each becomes a forward link kept
here):

- **Chapter 1:** `tbl-data-sizes` (BAM: 3.3 MB for `WT_REP2`, the
  nf-core output) and "sorting it into genome order needs temporary
  disk space on top"; Chapter 1's first FASTQ record,
  `SRR6357070.25017281`. §3 starts from that read, now placed on the
  genome; §6 measures the reader's own BAM beside Chapter 1's number;
  §11 keeps the temporary-space promise.
- **Chapter 5:** "`less -S` … you will want it for wide tables and SAM
  files (@sec-sam-bam-cram)". Kept in §3.
- **Chapter 6:** `tbl` row "count alignments · (not text: BAM is
  binary) · `samtools view -c` (@sec-sam-bam-cram)". Kept in §6–§7.
- **Chapter 7:** `TMPDIR` row: "`sort`, `samtools sort`, many tools ·
  @sec-sam-bam-cram, @sec-hpc-slurm". **Does not hold for samtools**
  (*checked*: with `TMPDIR` set to another folder, `samtools sort -m
  1M` wrote its 28 temporary files beside the output and none in
  `TMPDIR`; the samtools manual says the same: temporary files go
  beside the output unless `-T` is given). §11 teaches `-T`. Chapter
  7's row was fixed on 2026-12-09 (*Open questions* 5).
- **Chapter 7 / 10:** `type -a samtools`, `module load samtools/…`
  vs `pixi run samtools` (Chapter 10's self-check already says `pixi
  run samtools`). From this chapter on samtools is in the book
  environment (*Open questions* 1), so that self-check becomes true.
- **Chapter 9:** checksums after a transfer. §9 adds
  `samtools quickcheck` (a file can be whole by checksum and still be
  the wrong file; it can also be cut short and have no checksum to
  compare).
- **Chapter 10:** compute nodes, `--cpus-per-task` passed to the tool
  (`cpus-sets-threads`), node-local `$TMPDIR`. Kept in §11.
- **Chapter 11:** "Reading BAM or VCF in code · Rsamtools,
  VariantAnnotation · pysam · this book (@sec-sam-bam-cram)"; samtools
  is C and brings HTSlib. Kept in §10 (and one sentence on HTSlib in
  §6).
- **Chapter 13:** pysam is in the environment "for BAM, CRAM, and VCF
  files (@sec-sam-bam-cram, …)"; `parse-it-myself`; the first FASTQ
  record's ID printed by Biopython. Kept in §3 and §10.
- **Chapter 15 (`chapter_15.md`, planned 2026-12-09):** FASTA and
  the `.fai`; FASTQ, Phred, paired files; which reference and
  chromosome names. Its §3 makes `genome.fa` and `genome.fa.fai` in the
  shared reference folder with `seqkit faidx` (writable for the step,
  read-only again after, checksums appended) "which Chapter 16 (CRAM,
  `samtools faidx`, region queries) needs"; it names `samtools faidx`
  as the common equivalent and says "Chapter 16 runs it"; samtools
  "stays in the `tools` environment until Chapter 16 decides". Its
  script is `src/07_check_fastq.sh`. Kept here: §2 uses Chapter 15's
  `genome.fa` and `.fai`; §3 runs `samtools faidx` for the first time;
  samtools enters the default environment in this chapter (*Open
  questions* 1); the STAR index follows Chapter 15's pattern for the
  read-only shared folder (§2). **Updated 2026-12-10:** Chapter 15
  now adds **Biostrings** to the `r` feature for its R tabsets, and
  with it owns the **post-link setting** (its *Decisions* 3: `pixi
  config set --local run-post-link-scripts insecure`, then `pixi
  reinstall bioconductor-genomeinfodbdata`, in its §2; its catch-up
  step at `STATE` ≥ 15). Rsamtools 2.22.0 depends on the same
  Bioconductor 3.20 packages (Biostrings 2.74.0, GenomeInfoDb 1.42.0,
  GenomeInfoDbData 1.2.13; *checked*), and `GenomeInfoDbData` is the
  only one with a post-link script (*checked*), so this chapter adds
  Rsamtools with **no new setting**: it refers back to Chapter 15.
- **Appendix B:** the STAR and samtools cards already run STAR on
  `SRR6357070` in the separate `tools` environment and point to this
  chapter for "SAM, BAM, and the samtools basics". Its numbers agree
  with this plan's (*checked*: 81.79 % unique, 41,859 mapped pairs,
  3,232 secondary records). The card shows "100 % mapped" because
  STAR left unmapped reads out; this chapter keeps them in
  (`--outSAMunmapped Within`), so `flagstat` shows 84.23 %, and says
  why the two differ.

**Input state.** What the chapter needs, so a reader who skipped Part
III or Chapters 14–15 is never stuck:

| Input | Required baseline (from) | Extra state, optional here |
|:------|:-------------------------|:---------------------------|
| FASTQ | `data/raw/SRR6357070_1/_2.fastq.gz` (Chapter 3) | six more files after Chapter 10's local data step (exercise 5 only) |
| Reference | `data/ref/genome.fa.gz`, `genes.gtf.gz` via the link to `~/bioinf-computing-shared/…` (Chapter 3) | — |
| Unzipped FASTA + `.fai` | `genome.fa`, `genome.fa.fai` in the shared folder (Chapter 15) | — |
| Book environment | Chapter 2, plus this chapter's packages (*Examples and data*) | — |
| `results/…` from earlier chapters | not needed | — |
| Chapter 12–14 files | not needed | — |

Every required step uses only the baseline column. No number in the
chapter depends on how far a reader got: the BAM is made from one run.

**Boundaries.**

- **Aligning reads** (choosing an aligner, its settings, mapping rates,
  strandedness): Genomics (DNA) and Transcriptomics (RNA). Here: one
  supplied command, run as given.
- **How aligners find positions** (indexes, seeds, BWT): Chapter 31.
  **Why sorting and indexes are fast** (binary search, Big-O): Chapter
  29. Here: what they do and what breaks.
- **Duplicates, alignment QC (Qualimap, RSeQC, Picard), coverage
  tracks, and counting reads per gene:** Genomics and Transcriptomics.
  Here: `flagstat`, `idxstats`, `view -c`.
- **Intervals, BED, coordinates in depth (0- vs 1-based), bedtools,
  VCF, bgzip/tabix:** Chapter 17. Here: SAM's `POS` is 1-based (one
  sentence, checked against `samtools faidx`), pysam's is 0-based (one
  sentence), both pointing to Chapter 17.
- **Reference choice, builds, chromosome naming:** Chapter 15 (and 20
  for downloads). Here: the consequence when the BAM and reference
  disagree.
- **Viewers:** IGV in one optional box (§8); Appendix B lists viewers.
- **Long reads, unaligned BAM (uBAM) as a raw-read format, supplementary
  alignments in depth:** recognized in one row of `tbl-flag-bits` and
  one sentence; Genomics.

## Outcome and check

- **Outcome:** readers can make a coordinate-sorted, indexed BAM from
  the project's reads with a supplied script; read its header and any
  record field by field (FLAG decoded, CIGAR read, MAPQ and tags
  recognized); tell records, reads, and pairs apart in `flagstat`;
  convert between SAM, BAM, and CRAM and explain the sizes; filter and
  count with `samtools view`; query a region; and recognize the errors
  that come from an unsorted file, a missing or stale index, a
  truncated file, or a reference that does not match.
- **Check (laptop, no cluster):** from the project folder, in a fresh
  terminal,

  ```bash
  pixi run samtools quickcheck -v results/align/SRR6357070.sorted.bam && echo "header and EOF check passed"
  pixi run samtools view -c -F 0x904 results/align/SRR6357070.sorted.bam
  pixi run samtools view -c results/align/SRR6357070.sorted.bam I:164000-165000
  ```

  Expected: `header and EOF check passed`; `83718` (primary, mapped records: 41,859 pairs);
  `13267` records overlapping the 1,001 bases (*all checked*, Mac,
  STAR 2.7.11b, samtools 1.24). The third command also proves the
  index belongs to this BAM. And readers can say why the second number is not
  `103232` (all records) and not `50000` (pairs). **Second check,
  same answer two ways:** R (Rsamtools) or Python (pysam), in the
  reader's tab, counts the same 83,718 primary mapped records and the
  same 13,267 in the region (*checked* in both).

## Learning goals (draft of the opening callout)

By the end of this chapter you should be able to:

1. Make a sorted, indexed BAM from paired FASTQ files with a supplied
   script, and check its header, end of file, and index.
2. Read a SAM header and a SAM record field by field, decoding the
   FLAG and reading the CIGAR string.
3. Explain why the same alignments take 31 MB as SAM, 3.8 MB as BAM,
   and 1.8 MB as CRAM, and what CRAM needs to be read back.
4. Count and filter alignments with `samtools view` and in R or
   Python, and tell records, reads, and pairs apart in `samtools
   flagstat`.
5. Query a region through an index, and recognize the errors that come
   from an unsorted file, a stale index, a truncated file, or a
   mismatched reference or chromosome name.

## Before you start (callout) and the catch-up script

In the form of Chapters 11–13 (`plans/book_folder_setup.md`;
checklist in `setup/README.md`, *Adding a chapter*):

- **Know:** how `pixi run` finds the environment
  (`@sec-book-setup-pixi`); the project layout and the shared
  reference folder (`@sec-organizing-projects-layout`, the reference
  link section of Chapter 3); `less -S` and `head`
  (`@sec-shell-basics`'s viewing section); pipes, `cut`, `sort`,
  `uniq -c` (`@sec-text-tools-pipes` or the matching labels); running
  a supplied script (`@sec-shell-scripts-pipeline`); FASTA and its
  `.fai`, paired FASTQ files, chromosome names
  (`@sec-fasta-fastq-fasta`, `@sec-fasta-fastq-index`,
  `@sec-fasta-fastq-pairs`, `@sec-fasta-fastq-reference`).
  Reading code in one language (`@sec-r-essentials` **or**
  `@sec-python-essentials`; either is enough, as in Chapter 14, and
  the callout says so) is needed only for §10. Everything else is
  samtools in the terminal.
- **Have:** on the laptop, the book environment (Chapter 2; this
  chapter's tagged release adds samtools, STAR, and Rsamtools) with
  Chapter 15's post-link setting already made (R tab only needs it;
  the catch-up script makes it from `STATE` ≥ 15), the two
  `SRR6357070` FASTQ files in `data/raw/` and the `data/ref` link to
  the yeast chromosome I reference (Chapter 3). From Chapter 15, the
  shared folder's `genome.fa` and `genome.fa.fai`. Files from Chapters
  8–15 may be there too; this chapter does not use them. The chapter adds the
  alignment script, its STAR index (in the shared reference folder),
  and `results/align/`.
  The callout ends "Skipped ahead? On the laptop: `bash
  ~/bioinf-computing-setup.sh 16` (@sec-book-setup-skipping)".
- **Adds to the project:** `src/08_align.sh` (after Chapter 14's
  `06_run_table.*` and Chapter 15's `07_check_fastq.sh`), the STAR index in
  `~/bioinf-computing-shared/references/yeast_R64-1-1_test/star_index/`,
  and `results/align/` (STAR logs, `SRR6357070.sorted.bam`, `.bai`,
  `.flagstat.txt`). Practice files (SAM extracts, CRAM, broken copies)
  stay in `~/bioinf-computing/ch16/`. So drafting includes:
  - **Snapshot** `setup/snapshots/ch16/src/08_align.sh` (a `block` row
    in `snapshots/index.tsv`; only one block carries
    `filename="src/08_align.sh"`), and `src/run_all.sh`, which now calls
    it (*Open questions* 3, decided).
  - **Script:** `LAST_KNOWN` raised to 17. A `[ "$STATE" -ge 17 ]`
    step (never for older states: the alignment stays opt-in below
    Chapter 17) that **runs** `src/08_align.sh` unless the outputs are
    ready: the BAM, its `.bai`, and the flagstat file all present
    **and** the known region query returning 13,267. A BAM alone is
    not "ready" (*Review response* 5); the script's own staging means
    a reader's interrupted run leaves no partial outputs, and the
    catch-up step reruns it when any piece is missing (a BAM is not a
    snapshot: it is binary, and its bytes carry STAR's command line
    and paths in `@PG`, so they differ between machines). The step
    checks the result by counts (`samtools view -c -F 0x904` →
    83718), not by MD5. Before it, a step builds the STAR index in the shared folder when
    `star_index/BUILD.txt` is missing or does not match the current
    FASTA, GTF, and STAR version (writable for the step, read-only
    after, as Chapter 15's step for `genome.fa`); a reader-owned index
    with a matching `BUILD.txt` is kept. If the alignment joins
    `run_all.sh` (*Open questions* 3), the existing STATE ≥ 9 check
    (which skips `run_all.sh` when Chapter 8's two outputs exist) is
    not enough: the alignment needs this separate readiness check
    (*checked*: `setup/bioinf-computing-setup.sh` line ~612). The
    index build follows Chapter 15's step (a `mktemp -d` stage beside
    the shared folder, moved in only when checked) and leaves
    `checksums.md5` alone: Chapter 15's step accepts that file only as
    the book's two or four lines and keeps a reader's file with "other
    entries" without indexing (*read*, lines ~545 and ~642; *Open
    questions* 11).
    No new download, so no manifest row (the nf-core BAM in §9 is a
    practice download into `ch16/`; *Open questions* 4).
  - **Environment:** samtools and STAR (a `formats` feature) and
    `bioconductor-rsamtools` (the `r` feature) go into
    `setup/pixi.toml` and `pixi.lock`; a new row in
    `setup/env-versions.tsv`. Start from the lock's existing
    `tools` builds (STAR 2.7.11b, samtools 1.24) and verify the
    finished lock on all three platforms. No new post-link step: the
    setting and the `GenomeInfoDbData` reinstall are Chapter 15's
    `STATE` ≥ 15 step (*Open questions* 9, superseded); this chapter's
    test only checks that `library(Rsamtools)` loads.
  - **Test:** `tests/catchup/ch17.sh`: `samtools quickcheck` on the
    BAM, the 83718 count, the indexed region query returning 13,267
    (the real proof the index belongs to the BAM; a newer `.bai` is
    only a hint), `library(Rsamtools)` loading, and Chapter 17's first
    commands once that plan exists. Add 17 to CI's chapter
    list. CI runs on Ubuntu: the expected counts must be checked there
    first (*Checks to capture* 1). Also test recovery: an interrupted
    index build, a BAM without its `.bai`, a wrong newer `.bai`, and an
    existing reader-owned STAR index.
  - **Chapter 2:** a row in `tbl-setup-by-chapter`: "| 17 |
    @sec-sam-bam-cram's alignment `results/align/SRR6357070.sorted.bam`
    |".
  - **Done when** `make check` and `HOME=$(mktemp -d) bash
    tests/catchup/run.sh 17` pass. Chapters 14 and 15 are drafted
    (Chapter 15's draft raised `LAST_KNOWN` to 16, not yet committed
    on 2026-12-10).
  - **`tests/catchup/ch16.sh`** (Chapter 15's test, the start of this
    chapter): append this chapter's first command, `pixi run samtools
    --version`, once samtools is in the default environment (the file's
    last comment asks for it).
  - **`tools.yml`:** the `star` and `samtools` entries gain a second
    package line for the default environment (`environment: default`;
    `tests/check-tools.R` checks each against `pixi.lock`), and the
    samtools use that says "in the book's `tools` environment" changes;
    `make tools-tables` regenerates Appendix B. An Rsamtools entry
    beside pysam's if Appendix B lists R packages.

## Sections

Same pattern as Chapters 1–13: each section opens with something
readers run, then names the idea. **One working-directory rule:** every
command runs from the project folder (`cd ~/bioinf-computing`), with
`pixi run` in front of samtools; practice outputs go to `ch16/` by
path (`mkdir -p ch16` in §2). The project BAM is written once, by the
script; the chapter never edits it in place: every breakage in §9 works
on a copy in `ch16/`.

**Two sittings.** Sitting A (§1–§5) ends with one record read field by
field; sitting B (§6–§9) ends with the check and the matched-files
pitfalls. Required: §1–§10 (§10 in one language: the reader's tab). Extensions:
§11 (cluster), the IGV box in §8, exercise 5.

**Either language (as Chapter 14).** The only code steps outside the
terminal are in §10. Each is an R | Python tabset
(`::: {.panel-tabset group="language"}`, STYLE-GUIDE §6; R first, then
Python, Chapter 11's order), so a reader's choice from Chapter 14 sticks
for the page. Text between tabsets is about BAM files, not about either
language. Shell steps (§1–§9, §11) are not in tabsets: samtools is the
same for everyone.

1. **What this chapter does.** Learning-goals callout. One paragraph:
   an aligner takes reads (FASTQ) and a reference (FASTA) and writes
   where each read fits. The file it writes, SAM or its compressed
   forms BAM and CRAM, is the read-level file most analyses pass
   through: counting reads per gene, calling variants, viewing reads in
   a browser. Readers will use BAMs far more often than they make
   them. *Start hands-on:* `pixi run samtools --version | head -n 2`
   (→ `samtools 1.24` / `Using htslib 1.24`, versions from the lock);
   one sentence: samtools is a C program built on **HTSlib**, the
   library that also reads these files for pysam, bcftools, and many
   other tools (Chapter 11). Key idea: "A BAM is your reads plus where
   each one fits on one particular reference; it means nothing without
   that reference." [key idea]

2. **Make a BAM to study.** *First, once, the index*, in Chapter 15's pattern for the read-only
   shared folder (`@sec-fasta-fastq-index`, "Index the shared
   reference, once": build in a staging folder, check, then install
   with a guard so pasting twice does nothing): `pixi run STAR
   --runMode genomeGenerate …` into `ch16/stage/star_index/` from the
   shared `genome.fa` and `genes.gtf` (`--genomeSAindexNbases 7`,
   Appendix B's reason; 1 s, *checked*; `--outFileNamePrefix
   ch16/stage/` so STAR's `Log.out` does not land in the project
   folder), then a record of how it was built written beside it,
   `BUILD.txt`: STAR version, the full command, and the MD5s of the
   FASTA and GTF it read. Then the install block: `chmod u+w "$SHARED"`
   (not `checksums.md5`: *Open questions* 11), `cp -r` the staged
   folder to `$SHARED/star_index`, `chmod -R a-w` it and the folder
   read-only again. The
   script checks that record against the current FASTA and GTF (MD5)
   and the installed STAR version, and stops with a message if any
   differs or if `BUILD.txt` is missing (an interrupted build leaves no
   record, because it is written last). A folder that merely exists
   proves nothing. *Then the script* (`src/08_align.sh`, embedded in
   the chapter to copy, about 50 lines, `set -euo pipefail`, Chapter
   8's style), run with `bash src/08_align.sh`. About a minute on a
   laptop (*checked*: alignment about 50 s with 2 threads on the Intel
   Mac; Appendix B measured 32 s and 219 MB peak). Its steps, named in
   the text and the script's comments: (1) check the inputs (FASTQ,
   `genome.fa`, `.fai`, `star_index/BUILD.txt`); (2) align with STAR
   into a temporary folder, keeping unmapped reads in the output
   (`--outSAMunmapped Within`), with the run and its sample from the
   settings block (`RUN=SRR6357070`, `SAMPLE=WT_REP1`, used in
   `--outSAMattrRGline ID:$RUN SM:$SAMPLE`; exercise 5 changes both),
   STAR's default seed written out (`--runRNGseed 777`); (3) `samtools
   sort`, `samtools index`, `samtools flagstat`, and a check that a
   known region query works, all in the temporary folder; (4) only
   then move the BAM, `.bai`, flagstat file, and STAR logs into
   `results/align/` together, and print the summary line (uniquely
   mapped %, 81.79 % *checked*; primary mapped records). An
   interrupted run leaves no half-made BAM or BAM without its index in
   `results/align/`. Said plainly: the aligner's settings are not
   taught here; Transcriptomics explains them, and Chapter 26's
   nf-core pipeline runs a fuller version of the same steps. Why the
   index sits in the shared folder: it is built from the reference and
   belongs with it (Chapter 3), and it is specific to a STAR version
   and to those exact files, which `BUILD.txt` records. Then `ls -l
   results/align/` and `mkdir -p ch16`. [`fig-bam-pipeline`;
   self-check]

3. **SAM: the header and the eleven fields.** *Start hands-on:* the
   read from Chapter 1, now aligned. The region must reach the second
   mate's start too, so it runs to 164,567:

   ```bash
   pixi run samtools view results/align/SRR6357070.sorted.bam I:164478-164567 \
     | awk '$1 == "SRR6357070.25017281"' | less -S
   ```

   Two lines, read 1 and read 2 of the pair (*checked*: flags 99 and
   147, positions 164478 and 164566, CIGAR `101M`, MAPQ 255, template
   length 189 and −189; the narrower `I:164478-164478` returns the
   flag-99 record only, *checked*, because its mate starts later).
   `awk` with an exact match reads the whole stream, so it cannot trip
   `pipefail` the way `grep -m` or `head` can (Chapter 8). Then **the
   check that makes it real**: the reference has the same 101 letters
   at the first record's place,

   ```bash
   pixi run samtools faidx data/ref/genome.fa I:164478-164578
   ```

   (*checked*: identical to the flag-99 record's `SEQ`; STAR's `nM:i:0`
   says no mismatches.) And the flag-147 record's `SEQ` matches
   I:164566–164666 as it stands, while its `QUAL` is the FASTQ's read-2
   quality string **reversed** (*checked*): for mapped records SAM
   stores the sequence on the reference's forward strand, so a
   reverse-strand read appears reverse-complemented with its qualities
   reversed. One sentence of caution: `SEQ` and `QUAL` can be `*`
   (absent), and hard clipping (`H`) leaves bases out of `SEQ`. `POS`
   is 1-based and inclusive, which is why the end is 164478 + 101 − 1
   (Chapter 17 compares the systems). *Then the header:* `pixi run
   samtools view --no-PG -H …` (`--no-PG` so samtools does not add a
   line for the viewing command itself; *checked*) → `@HD VN:1.4
   SO:coordinate`, one `@SQ SN:I LN:230218`, `@PG` lines for STAR and
   each samtools step, `@RG ID:SRR6357070 SM:WT_REP1`, `@CO` (STAR's
   command line) (*checked*). The `@SQ` line is where the reference
   sequence's name and length are **declared**; compare it with `cut
   -f1,2` of `genome.fa.fai`: same name, same length (Chapter 15).
   *Then name it:* a SAM file is a tab-separated text file: header
   lines start with `@`; each **record** is one alignment with 11
   required fields and optional tags. `fig-sam-record` labels the real
   record; `tbl-sam-fields` lists the 11 (QNAME, FLAG, RNAME, POS,
   MAPQ, CIGAR, RNEXT, PNEXT, TLEN, SEQ, QUAL) with what each means and
   what `*` or `0` means there. `QUAL` is the FASTQ quality line
   (Chapter 15's Phred). `tbl-header-lines` (@HD, @SQ, @RG, @PG, @CO).
   [`fig-sam-record`, `tbl-sam-fields`, `tbl-header-lines`; self-check]

4. **FLAG, and what the file holds: records, reads, pairs.** *Start
   hands-on:* `pixi run samtools flags 99` → `0x63 99
   PAIRED,PROPER_PAIR,MREVERSE,READ1`, then 147 and 77 (*checked*).
   Then the whole file in one Chapter 6 pipeline:

   ```bash
   pixi run samtools view results/align/SRR6357070.sorted.bam \
     | cut -f 2 | sort | uniq -c | sort -k1,1nr
   ```

   Ten values (*checked*): 99 and 147 (32,910 each), 83 and 163 (8,949
   each), 77 and 141 (8,141 each: unmapped pairs), 355 and 403 (1,522
   each), 339 and 419 (94 each: secondary). Readers decode two with
   `samtools flags`. *Then name it:* FLAG is a sum of powers of two;
   each bit answers one question (`fig-flag-bits`, `tbl-flag-bits`:
   0x1 paired … 0x800 supplementary). Mates come in pairs of values
   (99/147, 83/163) because each mate states its own and its mate's
   strand. Which strand most read 1s fall on is a property of how the
   library was made; the count ratio is not proof of it, and the
   sample sheet says `auto` here (*checked*), so the book names no
   strandedness: Transcriptomics infers it properly (one sentence).
   *Then filter by bits:* `-f` keeps records with all given bits set,
   `-F` drops records with any of them: `view -c -f 4` → 16,282
   unmapped records; `view -c -F 4` → 86,950 mapped; `view -c -F
   0x904` → 83,718 primary mapped (*checked*). `samtools flags` and the
   explain-flags page decode any value; nobody memorizes them.
   *Then the counts* (moved up from §7, after the review):
   `samtools flagstat` (saved by the script; read line by line in
   `fig-flagstat-annotated`), set beside STAR's log in one denominator
   table, `tbl-records-reads-pairs`:

   | Number | From | Counts | Denominator |
   |:-------|:-----|:-------|:------------|
   | 50,000 | STAR "input reads" | read **pairs** | — |
   | 40,895 (81.79 %) | STAR "uniquely mapped" | pairs mapped to one place | 50,000 input pairs |
   | 103,232 | `flagstat` total, `view -c` | **records** (all) | — |
   | 100,000 | `flagstat` primary | one record per read end (2 per pair) | — |
   | 3,232 | `flagstat` secondary | extra records for multi-mapped reads | — |
   | 86,950 (84.23 %) | `flagstat` mapped | mapped records, secondary included | 103,232 records |
   | 83,718 (83.72 %) | `flagstat` primary mapped | mapped read ends | 100,000 primary records |

   (*all checked*.) 83,718 ÷ 2 = 41,859 = STAR's 40,895 unique + 964
   multi-mapped pairs, and 83.72 % equals the mapped-pair fraction,
   **only because** this BAM has no singletons (no pair with one mate
   mapped). The nf-core BAM in §9(e) has 3 singletons (*checked*), so
   there halving primary mapped records does not give pairs exactly.
   Appendix B's `flagstat` said 100.00 % mapped because STAR left
   unmapped pairs out by default; with them kept, 84.23 % of records.
   A percentage means something only with its denominator; read the
   aligner's log too (`no-error-means-correct` revisited).
   [`fig-flag-bits`, `tbl-flag-bits`, `fig-flagstat-annotated`,
   `tbl-records-reads-pairs`; misconception `records-are-reads`;
   self-check]

5. **CIGAR, MAPQ, tags, and what a region returns.** *Start
   hands-on:* a spliced read from the gene *EFB1* (YAL003W), whose
   annotated 366-base intron is the most-used junction in the file
   (*checked*: STAR's `SJ.out.tab`, 210 uniquely mapped reads across
   I:142254–142619):

   ```bash
   pixi run samtools view results/align/SRR6357070.sorted.bam I:142204-142204 \
     | awk '$1 == "SRR6357070.42692509"' | cut -f 1-6
   ```

   (*checked*: flag 83, POS 142204, CIGAR `50M366N51M`.) Readers add
   up the CIGAR: 50 + 51 = 101 read bases; 50 + 366 + 51 = 467
   reference bases spanned, the skipped intron included. *Then the
   toy*, `fig-cigar`: a 30-base reference and five short reads written
   for the book, one row per operation (`M`, `I`, `D`, `N`, `S`; each
   row shows one operation besides `M`), small enough to check by
   hand: which operations use read bases, which use reference bases
   (validated with `samtools view`, *Checks to capture* 7). Operation
   **occurrences** in the real file's 83,718 primary mapped records
   (*checked*; unmapped records have no CIGAR): `M` 85,978, `S` 11,839,
   `D` 1,138, `N` 792 (in 720 spliced records), `I` 330. `M` means
   "aligned", match **or** mismatch; `=` and `X` exist but STAR does
   not write them. *Then MAPQ:* the same pipeline on field 5 gives four
   values (*checked*: 255 81,790; 0 16,410; 1 3,500; 3 1,532). In the
   SAM specification, 255 means "mapping quality not available"; STAR
   uses it, by default, to mark **unique** mappers. For multi-mappers
   STAR gives 3 for two places, 1 for three or four, 0 for five or more
   (STAR manual). The 0 bin here also holds every unmapped record
   (*checked*: all 16,282 have MAPQ 0), so filter on flags, not MAPQ,
   to drop unmapped reads. BWA and Bowtie2 use a different scale,
   closer to a Phred-scaled probability, so `-q 30` means different
   things for different aligners (misconception `mapq-is-universal`).
   *Then tags:* `TAG:TYPE:VALUE`; STAR's `NH` (number of places this
   read aligned), `HI`, `AS`, `nM`, and the `RG` from §2. Standard tags
   are listed in the SAM tags specification; tags beginning with `X`,
   `Y`, `Z` or a lower-case letter are reserved for local use by tools,
   such as STAR's `nM` (`tbl-common-tags`, short: NH, HI, AS, NM, MD,
   nM, RG; which tools write which). The secondary record example
   (`flag 355`, `NH:i:2`, `MAPQ 3`) ties the three together: a read
   that fits two places is listed twice, once as primary.
   *Then what a region returns* (moved here from §8, after the
   review): a region query returns every record whose alignment span
   **overlaps** it, including spliced records that start far away and
   jump over it with `N`, even though they put no aligned base there
   (*checked*: the first record returned for I:164478 starts at 3,545,
   CIGAR `25S8M105436N10M112736N58M`; long gaps like this on chromosome
   I are STAR alignments to distrust, a point for Transcriptomics). So
   a record count in a region is not read depth there; depth and
   coverage belong to Genomics and Transcriptomics.
   [`fig-cigar`, `tbl-cigar-ops`, `tbl-common-tags`; misconception
   `mapq-is-universal`; self-check]

6. **BAM and CRAM: the same records, smaller.** *Start hands-on*, in
   `ch16/`:

   ```bash
   pixi run samtools view -h --no-PG -o ch16/SRR6357070.sam results/align/SRR6357070.sorted.bam
   pixi run samtools view -h --no-PG results/align/SRR6357070.sorted.bam | gzip > ch16/SRR6357070.sam.gz
   pixi run samtools view -C -T data/ref/genome.fa \
     -o ch16/SRR6357070.cram results/align/SRR6357070.sorted.bam
   ls -l ch16/SRR6357070.sam* ch16/SRR6357070.cram results/align/SRR6357070.sorted.bam
   ```

   Sizes, filled into `tbl-alignment-sizes` with the FASTQ files they
   came from, in bytes and decimal MB, from **one** captured run with
   versions and options stated (*checked* with STAR 2.7.11b and
   samtools 1.24; a few bytes differ between runs because the header
   holds command lines and paths): SAM about 31.28 MB; SAM through
   plain gzip about 3.54 MB; STAR's unsorted BAM about 6.33 MB (mates
   together); sorted BAM about 3.77 MB; CRAM about 1.75 MB; the two
   FASTQ files 4.47 MB together; `.bai` 1,936 bytes; `.crai` about 190.
   The same 103,232 records in each (`view -c` on SAM, BAM, and CRAM,
   *checked*). Then `head -c 4 … | xxd -p` on each (*checked*:
   `40484409` `@HD\t` for SAM, `1f8b0804` gzip for BAM, `4352414d`
   `CRAM`). *Then name it:* **BAM** is SAM encoded in binary and
   compressed in **BGZF** blocks (gzip blocks of at most 64 KB that can
   be read separately; `zcat` on a BAM shows binary, not SAM; Chapter
   6's row "count alignments: `samtools view -c`"). The surprise
   readers see (*checked*): plain gzip of the SAM is slightly
   **smaller** than the sorted BAM; but `samtools index` refuses the
   plain `.sam.gz` (*checked*), because ordinary gzip has no blocks to
   jump to. The BAM's few extra hundred kilobytes buy random access.
   Sorted compresses better than unsorted because neighboring records
   are alike. **CRAM** as written here is **reference-based** with an
   external reference: it stores how each read differs from the
   reference, so it needs that reference to give back the sequences.
   The header records, per sequence, the **MD5 of the sequence itself**
   (`M5:` in `@SQ`: computed on the bases, so a re-wrapped or
   re-compressed FASTA with the same sequence still matches; not a
   checksum of the FASTA file's bytes) and, when written with `-T` as
   here, the reference's absolute path (`UR:`) (*checked*). One pitfall
   sentence: that path shows your folder names to anyone you share the
   file with, and is wrong on any other machine. CRAM can also embed
   its reference or be written without one (named only). Decoding a
   CRAM can add `MD` and `NM` tags the BAM did not have (*checked*: the
   11 required fields match the BAM; tags differ), so compare records
   field by field, not line by line. Where CRAM is used: large archives
   (ENA, the 1000 Genomes Project); BAM is still what most tools and
   pipelines write by default. `tbl-sam-bam-cram` (format · text or
   binary · needs reference · index file · typical use).
   [`tbl-alignment-sizes`, `tbl-sam-bam-cram`; misconception
   `cram-is-just-smaller-bam`; self-check]

7. **samtools basics: the everyday commands.** *Start hands-on:* one
   line each, readers predict before running: `samtools view -c`;
   `samtools idxstats` (*checked*: `I 230218 86950 0` and `* 0 0
   16282`: the unmapped records sit at the end, under `*`); `samtools
   view -h … | head`; `samtools view -o out.bam` with `-b`/`-C`/`-h`;
   `samtools view -q`, `-L` (named only, Chapter 17's BED);
   `--no-PG` when capturing output. *Then name it:*
   `tbl-samtools-commands` (command · what it does · needs sorted? ·
   needs index?): `view`, `sort`, `index`, `flagstat`, `idxstats`,
   `stats`, `faidx`, `quickcheck`, `merge`, `fastq` (back to FASTQ),
   `markdup` (named; Genomics), `depth`/`coverage` (named; Genomics).
   [`tbl-samtools-commands`; self-check]

8. **Sorting and indexing: why a region query is fast.** *Start
   hands-on:* `samtools view -c results/align/SRR6357070.sorted.bam
   I:164000-165000` → 13,267 (*checked*). Then a name-sorted copy made
   in `ch16/` (`samtools sort -n`; *Open questions* 2): `samtools
   index` fails with `[E::hts_idx_push] Unsorted positions on sequence
   #1: 164566 followed by 72289` and `cannot be indexed` (*checked*;
   STAR's own unsorted output fails the same way with different
   positions). And a sorted BAM with its `.bai` moved away: `Random
   alignment retrieval only works for indexed SAM.gz, BAM or CRAM
   files` (*checked*). *Then name it:* **coordinate sorting** puts
   records in reference order (`@HD SO:coordinate`); the **index**
   (`.bai`; `.csi` when a single reference sequence is longer than
   2²⁹ bases, about 537 million; `.crai` for CRAM) maps stretches of
   each reference sequence to the **candidate chunks** of the file
   that may hold overlapping records; samtools reads those chunks
   (possibly several blocks) and keeps the records that really overlap
   (the 1.9 KB index for a 3.8 MB file). Sort order by **name**
   (`samtools sort -n`, or `collate`) is what some tools want instead
   (mates together); the header says which. `fig-sort-index` (stepped:
   unsorted records → sorted → blocks → index → a query reads the
   candidate chunks, then filters by overlap). Chapter 29 explains why
   sorted plus index is fast (binary search). *Optional box: look at
   it.* IGV-Web (igv.org/app) or IGV desktop opens the BAM, its
   `.bai`, and `genome.fa` (+ `.fai`) from the laptop; IGV-Web's
   documentation says local files are read in the browser, not
   uploaded (offline use and a screenshot still *to check*). The *EFB1*
   intron shows as reads split by thin lines. [`fig-sort-index`
   (stepped); optional IGV box; self-check]

9. **Keep the BAM, its index, and its reference matched.** Organized
   by the question each check answers (after the review): **is the
   file whole** (structure), **does this index belong to this BAM**
   (pairing), **is this the reference the reads were aligned to**
   (identity). Each case runs on a copy in `ch16/`, never on the
   project's BAM: what you see, what it means, the fix.
   - *(a) Structure: a truncated BAM.* `head -c 2000000` of the BAM (a
     transfer that stopped): `samtools quickcheck -v` prints
     `trunc.bam was missing EOF block when one should be present.` and
     exits 16; `view -c` says `EOF marker is absent. The input is
     probably truncated` and fails (*checked*). A BAM ends with an
     empty BGZF block, so a cut-off file is detectable without a
     checksum.
   - *(b) Structure: damage inside the file.* A copy with eight bytes
     overwritten in the middle **passes** `quickcheck` (status 0) and
     fails a full `view -c` (*checked*). `quickcheck` is a header and
     end-of-file check, not a read of every record. After a copy, the
     real test is a checksum against the source (Chapter 9) when one
     exists, or a full read.
   - *(c) Pairing: a stale or wrong index.* After `touch` on a copy:
     `[W::hts_idx_load3] The index file is older than the data file:
     stale.bam.bai`, and the query still runs (*checked*): a hint, not a
     verdict. The worse case: the same records recompressed into a new
     BAM, with the old `.bai` copied beside it and given a **newer**
     timestamp: no warning at all, and the region query fails with
     `Invalid BGZF header at offset 414` … `retrieval of region #0
     failed` (*checked*); `quickcheck` still passes (*checked*).
     Re-indexing restored 13,267 (*checked*; the recompressed copy
     held all 103,232 records). A newer
     timestamp does not prove the index belongs to the file; make the
     index from the file, after every change, and copy the two together
     (`rsync` both; Chapter 9).
   - *(d) Identity: the wrong chromosome name.* `samtools view -c …
     chrI:164000-165000` prints a warning, `region "chrI:164000-165000"
     specifies an invalid region or unknown reference. Continue
     anyway.`, then **0**, with exit status **0** (*checked*); a truly
     empty region (`I:1-1000`) gives 0 **without** the warning
     (*checked*). A script that only checks the exit status sees success.
     Names come from the reference the reads were aligned to (`@SQ`),
     not from the annotation or a paper (Chapter 15's `chr1` vs `1`).
     Misconception `zero-means-none`.
   - *(e) Identity: CRAM and its reference.* This chapter's CRAM uses
     an external reference. With `genome.fa` out of reach (a copy in
     `ch16/` renamed for the demo), a full read (`samtools view -o
     /dev/null`) fails: `Failed to open reference file '…'`, `Unable to
     fetch reference I:1904-228859`, `Failure to decode slice`
     (*checked*). Given a **different** sequence of the same name and
     length with `-T`, `MD5 checksum reference mismatch at
     I:1904-228859` (*checked*, a one-base change made for the demo).
     Yet the simple `samtools view -c` count succeeds in both cases on
     this CRAM (*checked*): it does not decode sequences, so "it
     opened" is not proof the reference is right. HTSlib 1.24, the
     locked version, does **not** fetch a missing reference from EBI's
     server by default (*checked*: nothing fetched, no cache made;
     HTSlib's NEWS says the default changed in 1.22); lookup through
     `REF_PATH` / `REF_CACHE` happens only when configured (one
     sentence and HTSlib's reference page).
   - *(f) Identity: someone else's BAM.* nf-core stores its own test
     BAM for `WT_REP1` beside the FASTQ files (6.6 MB at the pinned
     commit, SHA-256 as in `data/README.md`, *checked* by the review;
     no `.bai` there, *checked*). Readers compare its **whole** `@SQ`
     dictionary with their `.fai`, from a copy of the header printed in
     the chapter (captured with `--no-PG`, with its provenance), so no
     download is needed; downloading the BAM into `ch16/` is optional
     (*Open questions* 4). The header (*checked*): `@SQ SN:I` **and**
     `@SQ SN:Gfp_transgene LN:729`, with **zero** records on
     `Gfp_transgene` (`idxstats`, *checked*), and `@PG` lines recording
     trimming (`WT_REP1_trimmed_1_val_1.fq.gz`), STAR 2.7.11b,
     `samtools cat` (on one BAM: the two runs of `WT_REP1`, SRR6357070
     **and** SRR6357071, were joined as FASTQ before trimming; corrected
     after the draft review), and `samtools sort --reference
     genome_gfp.fasta`. Then the reason to check **before** converting:
     `samtools view -C -T genome.fa` on that BAM (optional, for readers
     who downloaded it) prints `ref 'Gfp_transgene' not present`,
     `Enabling embed_ref=2 option`, and **exits 0** (*checked*, samtools
     1.24): the conversion "worked" against a reference that is not the
     one used. Names and lengths can expose a mismatch; proving the
     same sequence needs a digest (`M5`) or trusted provenance. Also
     the second `flagstat` (187,109 records, no unmapped ones, 3
     singletons, *checked*) for §4's denominator point.
   *Then name it:* `fig-matched-files` (BAM + index + reference, and
   what breaks each link); `tbl-matched-files-errors` (question ·
   symptom (exact text) · what it proves · fix). The checks to run
   before trusting a BAM: a checksum after copying when the source
   has one; `quickcheck` for a quick header and end check; a full
   `view -c` when in doubt; `samtools view --no-PG -H` for
   `SO:coordinate`, the full `@SQ` dictionary against the `.fai`, and
   `@PG` for how it was made; an index made from this file, proven by
   a known region query. [`fig-matched-files`,
   `tbl-matched-files-errors`; misconceptions `zero-means-none`,
   `index-is-optional`, `quickcheck-means-intact`; pitfall callout;
   self-check]

10. **Reading a BAM in code: R or Python.** Short and required, in the
    reader's tab. *Start hands-on*, in `ch16/bam_count.R` or
    `ch16/bam_count.py`, run from the project folder (`pixi run
    Rscript --vanilla ch16/bam_count.R` or `pixi run python
    ch16/bam_count.py`; the same files also run line by line in the
    console or in `# %%` cells). R readers: Rsamtools needs the
    pixi setting from Chapter 15's §2 (Biostrings needed it first); if
    `library(Rsamtools)` fails with `there is no package called
    'GenomeInfoDbData'`, a margin note sends them back there (two
    commands). Nothing new to set here. Required for the
    language goal only: the shell skills of §1–§9 are complete without
    it, and sitting B ends with §9 for readers who stop there. Every
    step is one tabset; both tabs print the same numbers (*checked* in both, Mac):

    | Step | R (Rsamtools) | Python (pysam) | Result |
    |:-----|:--------------|:---------------|:-------|
    | open | `bf <- BamFile(path)` | `bam = pysam.AlignmentFile(path, "rb")` | — |
    | sequences | `seqinfo(bf)` | `bam.references`, `bam.lengths` | `I`, 230218 |
    | count a region | `countBam(bf, param = ScanBamParam(which = GenomicRanges::GRanges("I", IRanges::IRanges(164000, 165000))))$records` (constructors qualified, so readers see which package each comes from) | `bam.count("I", 163999, 165000)` | 13,267, as §8 |
    | count primary mapped | `countBam()` with `scanBamFlag(isUnmappedQuery = FALSE, isSecondaryAlignment = FALSE, isSupplementaryAlignment = FALSE)` | a loop over `bam.fetch(until_eof=True)` testing `a.is_unmapped`, `a.is_secondary`, `a.is_supplementary` | 83,718, the Outcome's second check |
    | one record | `scanBam()` with `what = c("qname", "flag", "pos", "cigar", "mapq")`, `tag = "NH"`, filtered to `SRR6357070.25017281` | `fetch("I", 164477, 164478)`, then `query_name`, `flag`, `reference_start`, `cigarstring`, `get_tag("NH")` | flag 99, `101M`, NH 1; position **164478** in R, **164477** in Python |

    *Then name it:* both packages carry HTSlib inside another language
    (Chapter 11), each with its own copy (Rsamtools through the
    Rhtslib package, *checked* in its dependencies; pysam bundled), so
    their HTSlib version can differ from samtools'; they read the same
    formats samtools reads, including
    the index; they use the same named flag bits as `samtools flags`
    (§4). The one difference readers must remember: **Rsamtools keeps
    SAM's 1-based positions** (`pos` 164478, regions written
    `164000-165000` as in samtools), **pysam is 0-based and half-open**
    (`reference_start` 164477; the region is written `163999, 165000`).
    Chapter 17 explains both systems; here one sentence and the
    printed numbers. One pitfall per tab, found while checking:
    *Python:* two iterators on one open file share its position, so a
    `next(bam.fetch(...))` before a full loop changed the loop's count
    (*checked*: 83,708 instead of 83,718; a fresh handle gave 83,718);
    the chapter's code opens a fresh handle for each independent step
    (`with pysam.AlignmentFile(...) as bam:`). *R:* `scanBam()` returns a list of vectors per
    region, not a data frame (`[[1]]`, then `data.frame(...)`);
    GenomicAlignments' `readGAlignments()` (named, one line) gives
    alignment objects for the Bioconductor workflows Transcriptomics
    uses. Said plainly: for counting and checking, `samtools` in the
    terminal is shorter; code is for when the numbers feed an analysis
    (Chapters 12–13), never a hand-written parser
    (`parse-it-myself`). [tabset (R | Python); self-check]

11. **BAMs on the cluster (extension, short).** *Start hands-on (read,
    no cluster needed):* `jobs/08_align.sbatch`, Chapter 10's pattern:
    `--cpus-per-task=4`, `--mem`, the script reading
    `$SLURM_CPUS_PER_TASK` for STAR's `--runThreadN` and samtools'
    `-@`. Three points: (1) `samtools sort`'s `-m` (default 768 MB) is
    an **approximate** memory use **per thread**, not a hard ceiling,
    so `-@ 4 -m 2G` can use about 8 GB plus overhead on a large BAM:
    ask SLURM for it (`cpus-sets-threads`, and
    memory too); (2) when the data do not fit, sort writes temporary
    files **beside the output** (*checked*: 28 files for a 1 MB `-m`),
    **not** in `$TMPDIR`; on a cluster point them at node-local space
    with a per-job prefix, `-T "$TMPDIR/sort_$SLURM_JOB_ID"` (Chapter
    10's fourth tier) or at scratch (on Nova and Ceres `$TMPDIR` in a
    job is `/tmp`, already private to the job and emptied when it
    ends, *checked*; the prefix is for clusters where `/tmp` is
    shared),
    and never into a quota-limited home; (3) a real BAM (a few GB per
    sample, Chapter 1) is copied with its index, checked with a
    checksum after transfer (`quickcheck` alone sees only the header
    and the end), and kept in project storage, not in
    `$HOME`. A captured run on Nova and Ceres (*Open questions* 6,
    decided). [pitfall callout; self-check]

12. **Summary and exercises.** Summary bullets (one per section);
    exercises.

## Visuals and teaching aids

### Figures (SVG, §7)

Color roles (STYLE-GUIDE §2): `given` for reads and FASTQ; `ref` for
the reference FASTA and its index; `good` only for checks that pass
(quickcheck, matching `@SQ`); `warn` only for breakages (stale index,
wrong name, missing reference); records, fields, and bits in neutral
`ink`, `line`, `surface`. Outcomes labeled in text, never color alone.

| Label | Section | Kind | What it shows |
|:------|:-------:|:-----|:--------------|
| `fig-bam-pipeline` | 2 | static | What `src/08_align.sh` does: FASTQ pair (`given`) + `genome.fa` and GTF (`ref`) → STAR index (shared folder) → STAR → unsorted BAM → `samtools sort` → sorted BAM → `samtools index` → `.bai`; `flagstat` and `Log.final.out` as side outputs. Sizes from `tbl-alignment-sizes` under each file. "How STAR aligns: Chapter 31, Transcriptomics" on the STAR box. |
| `fig-sam-record` | 3 | static | The real read-1 record of `SRR6357070.25017281` broken into its 11 fields plus tags, each labeled with its name and a short meaning; `SEQ` aligned under the reference letters from `samtools faidx`; `POS` 164478 marked as base 1 of the match. Real text, cut with `…` only in `SEQ`/`QUAL`. |
| `fig-flag-bits` | 4 | static | FLAG 99 as a row of 12 bit boxes (0x1 … 0x800), the four set bits filled, summing 1 + 2 + 32 + 64 = 99; beneath, 147 for its mate. Bit names under the boxes. |
| `fig-cigar` | 5 | static | The toy: a 30-base reference and five reads aligned under it, one row per operation (`M`, `I`, `D`, `N`, `S`; each row shows one operation besides `M`), with each read's CIGAR at the right and the count of read bases vs reference bases. A sixth row: the real *EFB1* read (`50M366N51M`) drawn with the intron shortened (a break mark). |
| `fig-flagstat-annotated` | 4 | static | The `flagstat` output with brackets: total records, primary (= reads), secondary, mapped vs primary mapped, and the ÷2 to pairs; STAR's "50,000 input reads" in a side box as pairs. |
| `fig-sort-index` | 8 | stepped (5 steps) | (1) records in STAR's order (mates together, positions jumping); (2) sorted by position; (3) grouped into BGZF blocks; (4) the index: stretches of the chromosome → candidate chunks of the file; (5) a query for I:164000-165000 reads the candidate chunks (maybe several blocks) and keeps the records that overlap. One sentence per step. |
| `fig-matched-files` | 9 | static | Three boxes, BAM, `.bai`, reference FASTA (+ `.fai`), linked by three lines labeled with the question each check answers (file whole? header and EOF by `quickcheck`, interior only by a checksum or full read; index belongs to this BAM? made from it, proven by a known query, not by timestamps; same reference? the full `@SQ` dictionary, names and lengths, and `M5` digests; CRAM needs the reference to decode). Each line has a `warn` callout with the error text from §9. |

Animation (manim): none. A CSS animation is not needed; the stepped
figure covers the only process.

### Interactive figure (Observable JS, optional)

- **FLAG decoder** (optional, §4): one number input (0–4095) and twelve
  checkboxes that update each other; below, the bit names that are
  set and, for the ten values in the file, how many records have it.
  The lesson in words: "a FLAG is only the sum of the yes answers".
  Small, no data load. Decided: included (*Open questions* 7); same
  `{ojs}` pattern as Chapters 6, 7, 10, and 12.

### Tables (§5)

| Label | Section | Columns |
|:------|:-------:|:--------|
| `tbl-header-lines` | 3 | Line · what it records · example from your BAM — @HD, @SQ, @RG, @PG, @CO |
| `tbl-sam-fields` | 3 | Column · name · meaning · "missing" value · value in the Chapter 1 read |
| `tbl-flag-bits` | 4 | Bit (hex, decimal) · name in `samtools flags` · meaning · records in your BAM with it set |
| `tbl-cigar-ops` | 5 | Op · meaning · uses read bases? · uses reference bases? · occurrences in your BAM's primary mapped records |
| `tbl-common-tags` | 5 | Tag · meaning · written by — NH, HI, AS, NM, MD, nM, RG |
| `tbl-alignment-sizes` | 6 | File · size (decimal MB, rounded; bytes only for the small index files) · records · notes — FASTQ pair, SAM, unsorted BAM, sorted BAM, CRAM, `.bai`, `.crai` (measured) |
| `tbl-sam-bam-cram` | 6 | Format · text/binary · needs reference to read · index · use |
| `tbl-records-reads-pairs` | 4 | Number · from · counts · denominator (the table in §4) |
| `tbl-samtools-commands` | 7 | Command · does · needs sorted? · needs index? · in this book |
| `tbl-matched-files-errors` | 9 | Question (structure, pairing, identity) · symptom (exact text) · what it proves · fix — the six cases |

### Code (§6)

- **Where commands run:** `filename="Terminal (laptop)"` for all of
  §1–§10, always from `~/bioinf-computing`; `filename="src/08_align.sh"`;
  `filename="ch16/bam_count.R"` and `filename="ch16/bam_count.py"`
  (§10, inside the R | Python tabset; Chapter 14's convention);
  `filename="jobs/08_align.sbatch"` (§11, compute node).
- **Tier:** captured output, as Chapter 13 (`.console` blocks),
  produced by `scripts/ch16_values.sh`, which builds a scratch project
  from the pinned test data, runs the reader's script, prints every
  number in the chapter, makes the five breakages, and fails if a
  number differs from the text. `scripts/ch16_align.sh` is the
  reader's `src/08_align.sh` byte for byte (also the snapshot). The
  build needs no samtools.
- **`src/08_align.sh` behavior** (to write and test before drafting):
  `set -euo pipefail`; run from the project folder; settings block
  (`RUN=SRR6357070`, `THREADS=2`, `REF_DIR` = the shared folder);
  `THREADS=${SLURM_CPUS_PER_TASK:-2}` so the same script serves §11's
  job; checks the FASTQ files, `genome.fa`, `.fai`, and
  `star_index/BUILD.txt` against the current inputs and STAR version
  (never writes to the shared folder); aligns, sorts, indexes, runs
  `flagstat`, `quickcheck`, and the known region query in a temporary
  folder, and only then moves the BAM, `.bai`, flagstat file, and STAR
  logs into `results/align/` together (§2), so an interrupted run never
  leaves a BAM that looks finished; removes STAR's unsorted BAM (*Open
  questions* 2, decided); prints the summary (uniquely mapped %,
  primary mapped records) only at the end. Fixed
  `--runRNGseed` (STAR's default 777 stated) and STAR's thread count
  from `THREADS`. No `argparse`-style options (Chapter 34).
- **Annotations** on the script (the four steps), the §3 `view |
  awk` line, and the §4 pipeline.
- **Breakages** use copies: `cp results/align/SRR6357070.sorted.bam
  ch16/stale.bam` etc.; the CRAM demo renames a **copy** of
  `genome.fa` made in `ch16/`, never the shared file (the CRAM is
  written against the `ch16/` copy so that renaming it is safe).

### Plots

- None needed. (A MAPQ or flag histogram adds nothing the tables do
  not show.)

### Callouts (§3, at most ~3 per screen)

| Section | Type | Content |
|:-------:|:-----|:--------|
| 1 | Learning goals | the five goals above |
| 1 | Key idea | A BAM is your reads plus where each fits on one particular reference; it means nothing without that reference. |
| 2 | Background | The aligner is a black box here: Chapter 31 for the idea, Transcriptomics for STAR's settings, Chapter 26 for running it in a pipeline. |
| 4 | Misconception | `records-are-reads` |
| 5 | Misconception | `mapq-is-universal` |
| 6 | Misconception | `cram-is-just-smaller-bam` |
| 6 | Pitfall | A CRAM's `UR:` field records the reference's absolute path on the machine that wrote it. |
| 9 | Misconception | `zero-means-none` |
| 9 | Misconception | `index-is-optional` |
| 9 | Misconception | `quickcheck-means-intact` |
| 9 | Pitfall | Re-index after any change to a BAM; copy the BAM and its index together. |
| 11 | Pitfall | `samtools sort` memory is per thread, and its temporary files go beside the output unless `-T` says otherwise. |

### Self-checks and exercises (§4)

- **Self-checks** (one per concept section, answer folded):
  - §2: Why does the STAR index live in the shared reference folder
    and not in `results/`? (Built from the reference, reused by every
    project, tied to a STAR version.)
  - §3: A record has `POS` 1000 and CIGAR `50M`. Which reference bases
    does it cover? (1000–1049.)
  - §4: What does FLAG 83 say, and what is its mate's FLAG likely to
    be? (Paired, proper pair, read reversed, read 1; 163.)
  - §4: `-f 4` or `-F 4` to keep only mapped records? (`-F 4`.)
  - §5: CIGAR `5S20M100N76M`: how many read bases, how many reference
    bases spanned? (101; 196.)
  - §5: Two BAMs from different aligners; you keep MAPQ ≥ 30 in both.
    Same rule? (No: STAR's MAPQ has four values; BWA's is a scale.)
  - §6: You send a colleague a CRAM. What else must they have? (The
    same reference FASTA, matching by MD5.)
  - §4: `flagstat` says 103,232 in total. How many read pairs went
    in? (50,000: 100,000 primary records ÷ 2, because each read end
    has exactly one primary record.) And can you halve "primary
    mapped" to get mapped pairs? (Only if there are no singletons.)
  - §8: `samtools index` stops with "Unsorted positions". What do you
    run first? (`samtools sort`.)
  - §9: A region query prints a warning and 0. Name two possible
    causes. (A truly empty region gives 0 without a warning; the
    warning means the name is not in `@SQ`: check the header.)
  - §9: `quickcheck` passes after a copy. Is the file intact? (Not
    proven: it checks the header and the end only; compare a checksum
    or read the whole file.)
  - §10 (in both tabs): Rsamtools gives `pos` 164478 for the Chapter
    1 read and pysam gives `reference_start` 164477. Which one is
    wrong? (Neither: Rsamtools keeps SAM's 1-based positions, pysam is
    0-based; Chapter 17.)
  - §11: A job asks `samtools sort -@ 8 -m 4G` with `--mem=8G`. What
    happens? (Up to about 32 GB wanted: the job is killed for memory,
    Chapter 10.)
- **Exercises** (core: run, inspect, adapt; laptop):
  1. **Read one record.** Pick a record with flag 163 from your BAM
     and fill in `tbl-sam-fields`'s last column for it in
     `NOTEBOOK.md`: decode the flag, add up the CIGAR, find its mate.
  2. **Flags by hand, then by samtools.** Decode 77, 141, and 355 on
     paper with `tbl-flag-bits`, then check with `samtools flags`.
     Count the records with flag 0x100 set two ways (`-c -f 0x100` and
     the `cut | sort | uniq -c` table); they must agree (3,232).
  3. **Sizes.** Convert the BAM to SAM and to CRAM (§6) and add one
     row for a gzipped SAM made with `gzip -k`: is it smaller or larger
     than the BAM, and can `samtools index` index it? (Slightly smaller,
     and no: plain gzip has no BGZF blocks, *checked*. A coordinate-
     sorted SAM compressed with `bgzip` can be indexed (the review
     got 13,267 from it; *to check*); bgzip itself and tabix
     are Chapter 17.)
  4. **Break it, read it, fix it.** For each of §9's (a)–(e), record
     the exact message and exit status in `NOTEBOOK.md`, then fix it
     and show the fixed command's output.
  5. **(Optional; needs Chapter 10's local data step) A second run.**
     Change `RUN` in a copy of the script to `SRR6357072` (`WT_REP2`),
     run it, and compare the two `flagstat` files and STAR logs in one
     small table. Then compare your `SRR6357072` BAM's size with
     Chapter 1's 3.3 MB for nf-core's `WT_REP2` and explain one reason
     they differ (unmapped reads kept; trimming; two runs merged in
     `WT_REP1` only).
  6. **(Optional) Flags in code.** In your tab, count records per FLAG
     value (R: `table()` of `scanBam(…, what = "flag")`; Python: a
     `collections.Counter` of `a.flag`) and compare with exercise 2's
     `cut | sort | uniq -c` table: the ten values must match.

## Examples and data

- **Toy examples:** the `fig-cigar` toy (30-base reference, five reads;
  written for the book, shown, not downloaded); the five breakages.
- **Running dataset:** `data/raw/SRR6357070_1/_2.fastq.gz` (Chapter 3);
  the yeast chromosome I reference (`genome.fa.gz`, 230,218 bases,
  one sequence `I`; `genes.gtf.gz`) in the shared folder. Derived here:
  `results/align/SRR6357070.sorted.bam` (about 3.77 MB, 103,232 records;
  3,767,614 bytes on the Mac, 3,767,693 on Nova, 3,767,708 on Ceres,
  same versions: the `@PG` command lines differ, so the chapter rounds).
- **Third-party practice file:** nf-core's
  `testdata/GSE110004/WT_REP1.sorted.bam` at the pinned commit
  (6,582,836 bytes, already listed in `data/README.md` for Chapter 1's
  sizes; same SHA-256 to confirm at the pinned commit). §9(f) can download
  it into `ch16/` (optional, *Open questions* 4); `data/README.md` gets a line that Chapter 16 uses
  it too, and its MD5.
- **Book environment:** `setup/pixi.toml` gains `samtools` (if Chapter
  15 has not) and `star` in the default environment (a `formats`
  feature, like Chapters 12–13's), so readers do not need Appendix B's
  2.3 GB `tools` environment. The lock's `tools` environment already
  has STAR 2.7.11b and samtools 1.24 on linux-64, osx-64, and
  osx-arm64 (*checked* in `setup/pixi.lock`): start from those builds
  so every platform runs the same versions (the earlier claim that
  bioconda had only 2.7.10b for osx-64 was wrong; `pixi exec` had
  picked it on its own). Size and file count to measure before
  tagging (*Checks to capture* 2). For §10's R tab: `bioconductor-rsamtools` joins the
  `r` feature (pysam is already in the `python` feature from Chapter
  13); Chapter 15's Biostrings is the first Bioconductor package. Its
  dependency
  `bioconductor-genomeinfodbdata` installs its data in a post-link
  script, which pixi does **not** run by default (*checked*: without
  it, `library(Rsamtools)` stops with `there is no package called
  'GenomeInfoDbData'`). Decided, then moved: Chapter 15 adds
  Biostrings, which needs the same package, so the setting is made
  there (*Open questions* 9); Rsamtools adds no new post-link script
  (*checked*). When
  testing, keep `R_LIBS_USER = "NULL"`: without it, an old CRAN user
  library on the Mac supplied `GenomeInfoDbData` and made the broken
  install look fine (*checked*).
- **Where commands run:** laptop throughout; §11 compute node (shown).

## Misconceptions

New entries for `misconceptions.yml`:

- `records-are-reads`: "`samtools view -c` (or `flagstat`'s total)
  tells me how many reads I sequenced." It counts records: a pair is
  two, a multi-mapped read adds secondary records, and unmapped reads
  are there only if the aligner kept them. Probe: "`flagstat` says
  103,232 in total and 3,232 secondary. How many pairs went in?"
  (50,000.) [§4 callout and table]
- `mapq-is-universal`: "MAPQ 255 (or ≥ 30) means the same thing in
  every BAM." Each aligner sets its own scale; STAR's 255 means unique
  and is not a probability. Probe: §5 self-check. [§5 callout]
- `cram-is-just-smaller-bam`: "CRAM is BAM with better compression; I
  can read it anywhere." It stores differences from a reference and
  needs that exact reference (by MD5) to give back the sequences.
  Probe: §6 self-check. [§6 callout]
- `zero-means-none`: "My region query returned 0, so there are no
  reads there." A wrong chromosome name gives 0 with a warning and exit
  status 0; a truly empty region gives 0 with no warning. Check `@SQ`. Probe: "`samtools view -c bam chrI:1-1000`
  prints 0. What do you check first?" (The `@SQ` names.) [§9 callout]
- `index-is-optional`: "The `.bai` is a cache; any index next to the
  BAM is fine." Region queries need it, and it must have been made
  from this exact file; an old one points to the wrong places. Probe:
  "You re-sorted a BAM and kept the old `.bai`, then `touch`ed the
  `.bai`. What happens?" (No warning, because the index looks newer,
  and the query fails or returns wrong records; *checked* with a
  recompressed copy: `Invalid BGZF header`. Re-index.) [§9 callout]
- `quickcheck-means-intact`: "`samtools quickcheck` passed, so the BAM
  is intact." It checks the header and the end-of-file block only; a
  copy damaged in the middle passed it and failed a full read
  (*checked*). Probe: §9 self-check. [§9 callout]

Revisited (add `16-sam-bam-cram` to their `chapters:`):
`no-error-means-correct` (§4: 100 % vs 84 % mapped; §9: 0 with exit
0), `parse-it-myself` (§10: pysam, not a hand-written SAM parser for
binary BAM), `cpus-sets-threads` (§11), and Chapter 15's
`chr-names-interchangeable` (§9(d)) and `index-stays-valid` (§9(c)).
*Added to `misconceptions.yml` 2026-12-10.*

## Links to other chapters and books

- **Builds on:** 1 (sizes, the first read), 3 (shared reference,
  provenance), 5 (`less -S`, `file`), 6 (pipes, `cut | sort | uniq
  -c`), 7 (`TMPDIR`), 8 (script style), 9 (checksums, copying), 10
  (jobs, threads, node-local space), 11 (HTSlib, Rsamtools/pysam), 12
  or 13 (one language, for §10), 15 (FASTA, `.fai`, mates, names).
- **Leads to:** 17 (BED and `-L`, 0- vs 1-based, bgzip/tabix share
  BGZF, bedtools on the BAM), 18 (binary formats in general), 20
  (references from Ensembl/NCBI: names again), 23 (pinned versions:
  STAR differs by platform), 25 (the alignment script as a Make
  rule), 26 (nf-core/rnaseq writes these BAMs), 29 (why sorted + index
  is fast; why sort needs memory and temp files), 31 (how STAR and BWA
  find positions), 35 (threads).
- **Other books:** Genomics (alignment, duplicates, alignment QC,
  variant calling from BAM/CRAM); Transcriptomics (STAR settings,
  strandedness, counting reads per gene from BAM).

## Official links to include

- SAM/BAM/CRAM specifications: samtools.github.io/hts-specs (SAMv1,
  SAMtags, CRAMv3); the GA4GH page for the file formats.
- samtools and HTSlib: htslib.org (samtools manual pages: `view`,
  `sort`, `index`, `flagstat`, `idxstats`, `quickcheck`, `faidx`,
  `flags`; "Reference sequences" page for CRAM), github.com/samtools;
  the explain-flags page linked from htslib.org (*to check* the
  official URL).
- STAR: github.com/alexdobin/STAR (manual PDF: MAPQ values,
  `--outSAMunmapped`, `--outSAMattrRGline`).
- pysam: pysam.readthedocs.io; Rsamtools and GenomicAlignments on
  bioconductor.org.
- IGV: igv.org (desktop and igv.org/app).
- ENA's CRAM reference registry page (ebi.ac.uk; *to check* the
  current URL).
- nf-core/test-datasets at the pinned commit (`testdata-page`).

## Further reading (candidates)

Final list 3–6 annotated picks; verify with scite and fetch BibTeX
from the DOI (STYLE-GUIDE §9):

- The SAM format specification (hts-specs) — sections 1.4 (the 11
  fields) and 1.4's FLAG table; the source every tool follows.
- Li et al. 2009, "The Sequence Alignment/Map format and SAMtools",
  *Bioinformatics* (doi:10.1093/bioinformatics/btp352) — the original
  paper, short.
- Danecek et al. 2021, "Twelve years of SAMtools and BCFtools",
  *GigaScience* (doi:10.1093/gigascience/giab008) — what changed since,
  including CRAM.
- Bonfield et al. 2021, "HTSlib: C library for reading/writing
  high-throughput sequencing data", *GigaScience*
  (doi:10.1093/gigascience/giab007) — BGZF, indexes, CRAM, for readers
  who want the "how".
- Hsi-Yang Fritz et al. 2011, "Efficient storage of high throughput DNA
  sequencing data using reference-based compression", *Genome
  Research* (doi:10.1101/gr.114819.110) — where CRAM's idea comes
  from; optional.
- Citation beside first use: Dobin et al. 2013 (STAR,
  doi:10.1093/bioinformatics/bts635); pysam has no paper (cite the
  docs).

## Checks to capture

Before drafting (laptop unless said):

1. **Linux and Apple silicon numbers.** Run the draft script on WSL
   Ubuntu 26.04, in CI, and on an osx-arm64 Mac with the finished
   lock (STAR 2.7.11b, samtools 1.24 everywhere): the same STAR log
   values, flag table, MAPQ table, CIGAR counts, 83,718 / 103,232 /
   13,267? (Same versions, so differences would be surprising and
   worth a sentence.)
2. Environment size and file count with samtools and STAR added (Mac,
   Linux, a cluster's project storage), and `pixi install --locked`
   time. *Done on Nova and Ceres (2026-12-10, `chapter_16_checks.md`
   §3):* with Chapters 15–16's additions, 2.3 GB and 74,398 files on
   Nova (current book environment 2.1 GB, 60,213 files: about +0.2 GB,
   +14,000 files); Ceres shows 3.3 GB for the same files (VAST); install
   57 s / 342 s depending on the cache. Still: the Mac and WSL with the
   tagged lock.
3. *Done (Mac, 2026-12-09):* `view -c` on SAM, BAM, and CRAM
   (103,232 each); first bytes; sizes. Still: sizes on Linux, and
   `file`'s output for each.
4. *Done (Mac, HTSlib 1.24, 2026-12-09):* with no reference and no
   `REF_PATH`, nothing is fetched and no `~/.cache/hts-ref` is made.
   Still: quote HTSlib's NEWS entry for the 1.22 change exactly
   (github.com/samtools/htslib, `NEWS`) before drafting.
5. IGV-Web with local files: nothing uploaded (IGV-Web's file-formats
   page says so, per the review: read it before quoting); works offline
   after loading; a screenshot of the *EFB1* intron
   (PNG, light mode, cropped).
6. §11 on Nova and Ceres: `jobs/08_align.sbatch` with 4 CPUs;
   `sacct` peak memory; `samtools sort -T "$TMPDIR/…"` writes to
   node-local space (captured run decided, *Open questions* 6).
   *Done (2026-12-10, `chapter_16_checks.md` §4–5):* every count
   matches the Mac on both; about 1 minute and 0.6 GB peak (`MaxRSS`
   581 MB) per job; with `-T "$TMPDIR/…"` sort's temporary files went to
   `$TMPDIR` (7 files at `-m 1M`), without it beside the output. In a
   job `$TMPDIR` is `/tmp`, a private per-job mount on local NVMe on
   both clusters. Sorted BAM sizes differ by a few bytes (`@PG` command
   lines), so the chapter rounds sizes.
7. The `fig-cigar` toy validated with `samtools view` (a toy SAM must
   parse). The *EFB1* read is chosen: `SRR6357070.42692509`, flag 83,
   POS 142204, `50M366N51M` (*checked*).
8. *Done (the review):* the nf-core `WT_REP1.sorted.bam` SHA-256 at
   the pinned commit matches `data/README.md`. The captured header for
   the chapter, made with `--no-PG`.

9. Rsamtools under pixi (the setting is now Chapter 15's; these checks
   apply to both chapters, run once). *Nova and Ceres login nodes done
   (2026-12-10, `chapter_16_checks.md` §2):* the same warning, the
   same failure, the same repair; the cold download works and lands in
   `~/.conda/pkgs/bioc_data_cache` in home (13 MB). Remaining: linux-64 on WSL and in CI, osx-arm64, and that
   `tests/catchup/ch17.sh` loads Rsamtools in CI. (The cold-cache
   install and the environment size are done: osx-64 below, Nova and
   Ceres above, check 2.) *Done on osx-64
   (2026-12-09):* with the data cache emptied, the post-link script
   downloaded `GenomeInfoDbData` and Rsamtools loaded; without the
   setting, pixi warns `Skipped running the post-link scripts …` and
   names the command; setting it afterwards and running `pixi install
   --locked` does **not** repair the environment, `pixi reinstall
   bioconductor-genomeinfodbdata` does.

## Austin's notes

-

## Open questions

Questions 1–10 answered by 2026-12-10 (1–4, 6, 7, 10 by interactive
selection; 5, 8, 9 earlier), kept as a record. Question 11 came from the final
review and was decided the same day. None are open.

1. **Where samtools and STAR come from.** Options: (a) a `formats`
   feature in the default environment with samtools and STAR
   (recommended: every reader can make the BAM; samtools is needed in
   Chapters 16–17, and Chapter 15 left it to this chapter; STAR is small next to the R and Python
   packages); (b) only samtools in default, readers use Appendix B's
   `tools` environment (2.3 GB) for STAR; (c) no aligner: readers
   download a BAM the book makes (`bookdata-url`, as Chapter 12's count
   tables) and see STAR only as a captured run. (The old sub-question,
   one STAR version on every platform, is settled by the lock: 2.7.11b
   is already built for all three.)
   *Decided (Austin, 2026-12-10, interactive selection):* (a), a `formats` feature in the default
   environment with samtools and STAR, from the lock's existing builds
   (STAR 2.7.11b, samtools 1.24).
2. **Keep the unsorted BAM?** §8 needs an unsorted file to show the
   index error. Options: the script keeps STAR's unsorted BAM
   (`results/align/…_Aligned.out.bam`, 6 MB) (simple, but an extra big
   file in results); or §8 makes one in `ch16/` with `samtools sort -n`
   (recommended: results hold only the sorted BAM, and a name-sorted
   file is worth seeing anyway; its own error is captured: `164566
   followed by 72289`, *checked*).
   *Decided (Austin, 2026-12-10, interactive selection):* the name-sorted copy in `ch16/`; the script
   deletes STAR's unsorted BAM after sorting.
3. **Is the alignment a `run_all.sh` step?** Chapters 12 and 13's
   scripts are not. Alignment is a real step from reads to results
   (Chapter 17 and Chapter 25's Make would use it). Recommended: yes,
   `run_all.sh` calls it after `02_gtf_summary.sh`; the catch-up script
   then runs it through `run_all.sh`, as it does for Chapter 8, but
   with its own readiness check (the existing one looks only at
   Chapter 8's two outputs; *Review response* 5).
   *Decided (Austin, 2026-12-10, interactive selection):* yes. `src/run_all.sh` calls `src/08_align.sh`
   after `02_gtf_summary.sh` (new `ch16` snapshot of `run_all.sh`); the
   catch-up script's alignment step has its own readiness check (BAM,
   `.bai`, flagstat file, and the known region query), separate from
   Chapter 8's.
4. **The nf-core BAM in §9(f):** the header comparison is required,
   from a captured header printed in the chapter (works offline);
   downloading the BAM into `ch16/` for the conversion demo optional
   (recommended, after the review). Alternative: require the download,
   or read the header remotely with `samtools view -H <URL>` (needs
   network).
   *Decided (Austin, 2026-12-10, interactive selection):* the printed header is required; the download
   and the conversion demo are optional. No manifest row.
5. **Chapter 7's `TMPDIR` row** listed `samtools sort`, which ignores
   `TMPDIR` (checked). *Done (Austin, 2026-12-09):* the row in
   `tbl-common-variables` now says "`sort` and many other tools (not
   `samtools sort`, which writes beside its output unless given
   `-T`)", and `chapter_07.md` says the same.
6. **§11:** a captured cluster run (needs check 6) or a shown job
   script only, as Chapter 13's §11 started?
   *Decided (Austin, 2026-12-10, interactive selection):* a captured run: `jobs/08_align.sbatch` with 4
   CPUs on Nova and Ceres before drafting, with `sacct` peak memory
   and node-local temporary files shown (*Checks to capture* 6).
7. **FLAG decoder (Observable JS):** add it, or keep the chapter to
   SVGs and `samtools flags`?
   *Decided (Austin, 2026-12-10, interactive selection):* add it. (Correction: it is not the book's
   first: Chapters 6, 7, 10, and 12 already use `{ojs}` cells, so the
   build and theme support it; follow their pattern and STYLE-GUIDE's
   *Interactive figures*.)
8. **Chapters 14–15 first.** Settled against their plans
   (2026-12-09): Chapter 15 makes `genome.fa` and its `.fai` with
   `seqkit faidx` and raises `LAST_KNOWN` to 16; this chapter
   introduces `samtools faidx`. Left: the catch-up step for the STAR
   index must make the shared folder writable and read-only again, as
   Chapter 15's step does, and `tests/catchup/states.sh` needs a case
   for a reader who already has a `star_index/`.
9. **Rsamtools for §10's R tab.** Bioconda's Rsamtools (2.22.0 for R
   4.4) needs `GenomeInfoDbData`, whose files arrive through a
   post-link script that pixi skips by default (*checked*). Options
   were: (a) let pixi run post-link scripts for the book workspace;
   (b) move the book to R 4.5 for Rsamtools 2.28.0, which depends on
   `Seqinfo` instead (*checked*: `r-base >=4.5`); (c) captured R
   output only.
   **Superseded 2026-12-10:** Chapter 15 adds Biostrings, which needs
   the same `GenomeInfoDbData`, so the setting and the reinstall moved
   to Chapter 15's §2 and its `STATE` ≥ 15 catch-up step (Chapter 15's
   *Decisions* 3). Route (a) stands; only the chapter changed. This
   chapter refers back. The record below is kept.
   *Decided (Austin, 2026-12-09): (a), set by a Chapter 16 command.*
   `bioconductor-rsamtools` joins the `r` feature. *Revised after
   the review (2026-12-09):* the command moves from §10 to the start
   of §2 and is for **every** reader, because the tagged environment
   (installed in Chapter 2) already holds Rsamtools for everyone:
   `pixi config set --local run-post-link-scripts insecure`, then
   `pixi reinstall bioconductor-genomeinfodbdata` (`pixi install
   --locked` alone does not repair an environment installed without
   the setting, *checked*). One plain sentence on scope: it lets any
   package in this workspace run its install script, not only the one
   that needs it; `--local` writes `.pixi/config.toml` of this project
   only, not the global config. Still a Chapter 16 command, as decided.
   Consequence for Chapter 2: its `pixi install --locked` will print
   pixi's warning `Skipped running the post-link scripts …` (*checked*),
   which needs one sentence there ("expected; Chapter 16 deals with
   it") unless the setting moves to Chapter 2 after all (*Open
   questions* 10). *Checked* on the Mac
   (osx-64, 2026-12-09): the command writes `run-post-link-scripts =
   "insecure"` to `.pixi/config.toml`; a fresh install then loads
   Rsamtools with `GenomeInfoDbData` from the environment's own
   library; without it, the load fails. The catch-up script runs the
   same command from `STATE` ≥ 16 (before `pixi install`), and
   `tests/catchup/ch17.sh` loads Rsamtools. Python readers need
   neither step (pysam has no post-link script), but the catch-up
   script sets it for everyone so the environment is the same.
   Still to check (*Checks to capture* 9): a first install with no
   cached data (my test may have reused a copy cached by an earlier
   manual run), linux-64 and osx-arm64, and on a cluster that the
   download works on a login node (compute nodes may have no
   internet: install on the login node, as Chapter 2 says).
10. **Chapter 2's warning (new, from the review check).** With
    Rsamtools in the tagged environment and the setting made only in
    Chapter 16, every reader sees pixi's `Skipped running the
    post-link scripts` warning at their first install in Chapter 2.
    Options: (a) keep the decision and add one sentence to Chapter 2
    saying the warning is expected and Chapter 16 handles it
    (recommended: keeps the decision, costs one sentence); (b) set it
    in Chapter 2 after all; (c) leave Rsamtools out of the tagged
    environment and have R readers `pixi add` it in Chapter 16 (then
    `pixi.lock` differs from the book's, which the catch-up script
    treats as an edited pair).
    *Decided (Austin, 2026-12-10, interactive selection):* (a). Chapter 2 gets one sentence beside its
    install: the `Skipped running the post-link scripts` warning is
    expected, and a later chapter handles it. **Updated 2026-12-10:**
    the warning now comes from Biostrings (Chapter 15), so the sentence
    points to Chapter 15, and the item belongs to Chapter 15's plan
    (listed there as its *Decisions* 10, 2026-12-10).

11. **Does the STAR index go into `checksums.md5`?** (New, 2026-12-10,
    from reading the Chapter 15 draft.) Chapter 15 appends `genome.fa`
    and `genome.fa.fai` to the shared folder's `checksums.md5`, and its
    catch-up step accepts that file only as the book's exact two or
    four lines. Options: (a) leave `checksums.md5` as Chapter 15 left
    it; `star_index/BUILD.txt` is the index's record (recommended: the
    index is derived and rebuildable, its `genomeParameters.txt` holds
    the build path, so its MD5s differ between machines and the book
    cannot print them, and Chapter 15's catch-up logic stays as it is);
    (b) append the index files too, which needs Chapter 15's step and
    its tests changed to accept machine-specific lines.
    *Decided (Austin, 2026-12-10):* (a). `checksums.md5` stays as
    Chapter 15 left it; `star_index/BUILD.txt` is the index's record.

## Review response (2026-12-09)

Response to `chapter_16_codex_review.md`. Every claim was rerun on the
Intel Mac before changing the plan, with the locked versions (STAR
2.7.11b, samtools/HTSlib 1.24) in a scratch folder. All counts
reproduced (103,232 / 100,000 / 3,232 / 86,950 / 83,718 / 13,267; ten
FLAG values; four MAPQ values; STAR log).

Accepted and applied, each *checked* unless marked:

1. **Opening query (§3):** `I:164478-164478` returns the flag-99
   record only; `I:164478-164567` returns both mates; filtered with an
   exact `awk` match (no `grep -m` under `pipefail`); reverse record
   (reversed `QUAL`, SAM's forward-strand `SEQ`), with the `*` and
   hard-clip caveats; `--no-PG -H` for captured headers.
2. **Integrity (§9, outcome, catch-up):** a recompressed BAM with the
   old `.bai` given a newer timestamp gave no warning and failed with
   `Invalid BGZF header at offset 414`; re-indexing restored 13,267; a
   copy with damage in the middle passed `quickcheck` and failed a full
   read. `quickcheck` is now "header and EOF check"; the outcome label
   changed; the catch-up test asserts the indexed query, not file
   times; §9 is organized as structure / pairing / identity; new
   misconception `quickcheck-means-intact`.
3. **CRAM (§6, §9):** taught as externally referenced CRAM; `view -c`
   counts with a missing or wrong reference, full decoding fails;
   HTSlib 1.24 fetched nothing from EBI with no `REF_PATH` (the NEWS
   entry for 1.22 still to quote, *Checks to capture* 4); `M5` is a
   digest of the sequence, not of the file; `UR:` as observed with
   `-T`; decoded records can gain `MD`/`NM`.
4. **nf-core BAM (§9f):** `Gfp_transgene` has zero records;
   converting with the book FASTA warned, enabled `embed_ref=2`, and
   exited 0 (samtools 1.24): used as the reason to compare the whole
   `@SQ` dictionary first; captured header in the chapter, download
   optional.
5. **Build and restart contract (§2, catch-up):** versions from the
   lock (STAR 2.7.11b and samtools 1.24 on all three platforms; my
   earlier "2.7.10b only on osx-64" was wrong); `star_index/BUILD.txt`
   (version, command, input MD5s) written last and checked by the
   script; outputs staged and moved together after validation;
   readiness check by a known query; separate from the `run_all.sh`
   check (lines ~610–616 skip on Chapter 8's outputs only, *read*);
   alignment opt-in for states below 17; `SAMPLE` setting for the read
   group (exercise 5).
6. **Rsamtools (§10, §2):** setting moved to §2 for every reader;
   scope described as "any package's install script in this
   workspace"; `pixi reinstall bioconductor-genomeinfodbdata` added
   (found while checking: `pixi install --locked` does not repair);
   cold-cache install works on osx-64; constructors qualified; fresh
   pysam handles.
7. **Teaching order:** `flagstat` and one denominator table moved into
   §4 after FLAG (84.23 % of all records, 83.72 % of primary records,
   81.79 % of input pairs; singletons as the counterexample); the
   region-overlap lesson moved to §5 beside CIGAR; balanced splice
   `50M366N51M` (POS 142204).
8. **Technical notes:** MAPQ 255 "not available" first, then STAR's
   use; MAPQ 0 also holds every unmapped record (16,282); no
   strandedness claim from the flag ratio (the sheet says `auto`); tag
   wording per SAMtags; CIGAR toy with five rows and "occurrences";
   sizes from one captured run in decimal MB; plain gzip SAM slightly
   smaller than the BAM and not indexable; BAI "candidate chunks";
   CSI at 2²⁹ bases; `-m` approximate per thread; per-job `-T` prefix;
   IGV-Web's no-upload statement taken from its docs (offline use
   still to check).

Not adopted, or adopted differently:

- **§10 stays required**, not optional: Chapter 14 (core) already
  requires one language, and the either-language tabset was the
  decision for this plan. The review's point is kept in a different
  form: §1–§9 are complete without §10, nothing in them depends on it,
  and the plan says so.
- **Two of my own checks were wrong at first and redone:** a
  "recompressed" test file that held only the header (so its error
  proved nothing), and an "empty" region (`I:229000-230000`) that had
  92 records; the plan uses the redone results (`I:1-1000` is empty).

## Update: post-link setting moved to Chapter 15 (2026-12-10)

Chapter 15's plan now adds Biostrings for its R tabsets, which needs
the same `GenomeInfoDbData` post-link script, so the setting and the
`pixi reinstall bioconductor-genomeinfodbdata` step moved there
(its §2 and `STATE` ≥ 15 catch-up step). Checked before changing this
plan (scratch environment, osx-64): Rsamtools 2.22.0 resolves to the
same Bioconductor 3.20 set as Chapter 15 (Biostrings 2.74.0,
GenomeInfoDb 1.42.0, GenomeInfoDbData 1.2.13), and
`GenomeInfoDbData` is the only package in it with a post-link script.
Changed here: §2 no longer starts with the setting (*Review response*
6's move to §2 is superseded); §10 refers R readers back to Chapter
15; *Have*, the catch-up environment item, the environment bullet,
*Checks to capture* 9, and *Open questions* 9–10 updated; §10 now says
Rsamtools (Rhtslib) and pysam each carry their own HTSlib copy.

## Drafted (2026-12-10)

`chapters/16-sam-bam-cram.qmd` written from this plan, with the
catch-up script raised to `LAST_KNOWN` 17. Every number in the chapter
is rebuilt and checked by `scripts/ch16_values.sh` (with
`ch16_values.R` and `.py`, identical to §10's tabs); it passed on the
Intel Mac with the tagged lock. `make check` passes, and so does
`HOME=$(mktemp -d) bash tests/catchup/run.sh 17`.

What the draft does differently from the plan, and why:

- **Sort's temporary files.** `src/08_align.sh` makes its own folder
  with `mktemp -d "${TMPDIR:-/tmp}/08_align.XXXXXX"` and passes it to
  `-T`, instead of `-T "$TMPDIR/sort_$SLURM_JOB_ID"`. The same script
  works on a laptop and in a job, and the random name keeps jobs apart
  on clusters where `/tmp` is shared. §11 explains it.
- **No `scripts/ch16_align.sh`.** The snapshot
  `setup/snapshots/ch16/src/08_align.sh` is the only copy outside the
  chapter; `make check` compares the two, and `ch16_values.sh` runs the
  snapshot.
- **`BUILD.txt`** has four lines: `star <version>`, the settings, and
  the MD5s of `genome.fa` and `genes.gtf.gz` (the shared folder's
  files). The script checks them with `md5sum -c`. STAR cannot read a
  gzipped GTF, so §2 unzips it into `ch16/stage/`.
- **Catch-up:** when an index's `BUILD.txt` does not match, or is
  missing (an interrupted build), the index is renamed `star_index.bak`
  and built again, like `pixi.toml.bak`. If a `.bak` already exists,
  the script stops with a ✗. The alignment step runs
  `src/08_align.sh` unless the BAM, `.bai`, and flagstat file are all
  there and the region query returns 13,267. At `STATE` ≥ 17,
  `run_all.sh` (Chapter 16's version) also aligns.
- **`jobs/08_align.sbatch`** asks for `--mem=4G` (peak 0.6 GB).
- **The secondary-record example** in §5 is `SRR6357070.14517941`
  (flags 163/83 primary, 419/339 secondary, `101M`, NH 2, MAPQ 3), not
  the plan's 355 example, which had a 138-kb `N` gap.
- **Exercise 3** was checked: `bgzip -c` of the sorted SAM indexes
  (`.bai`), and the region query gives 13,267.
- **The HTSlib 1.22 NEWS line** is quoted (checks item 4, done).
- **Figures:** all seven hand-drawn SVGs, plus the FLAG decoder
  (`{ojs}`, low bit on the left like `fig-flag-bits`).

Still open, as before: Linux numbers in CI and on WSL, osx-arm64 (checks
1, 2, 9); the IGV-Web offline check and screenshot (check 5; the box
has no screenshot yet); `file`'s output (check 3; it is not in the
chapter).

## After the Codex review of the draft (2026-12-10)

`reviews/chapter_16_codex_review.md`. Every finding was checked before
it was acted on; all seven were real. Changes:

- **The STAR index.** The build writes `BUILD.txt` only after the
  unzip and STAR succeed (`&&`), and the install is one `mv` from
  staging, so it is whole or absent. `08_align.sh` (and the catch-up
  script and `ch17.sh`) now require `Genome`, `SA`, and `SAindex`, and
  a `BUILD.txt` identical to what a build now would write (`diff`
  against `build_record`), not just the checksum lines present. The
  text no longer says STAR needs the exact version: STAR refuses only
  incompatible indexes (this one says `versionGenome 2.7.4a`); the
  book's script asks for the exact version as a reproducibility rule.
  New state tests: an incomplete index with a plausible `BUILD.txt`.
- **Publishing.** `08_align.sh` also deletes old `.csi` indexes
  (samtools prefers `.csi` to `.bai`; checked), checks the moved BAM
  with the region query, and logs `md5sum "$0"`, the script that
  actually ran. The text states the guarantee: a failure while moving
  leaves no BAM; run it again. One copy per run at a time (stated, no
  lock).
- **Spot check.** The region query is called a spot check in the text,
  the matched-files figure, the checklist, and the outcome answer. The
  catch-up readiness check adds `quickcheck` and a full `flagstat`
  equal to the saved file. New state tests: damaged inside, EOF block
  removed, a wrong `.csi`.
- **Records and pairs** scoped to this run (unmapped reads kept);
  `PROPER_PAIR` and `REVERSE` reworded; decoder caption says twelve
  defined bits, lowest value first, and suggests 355.
- **Format rules.** Header optional, `@CO` free text, placed unmapped
  reads, `P` in the CIGAR table, MAPQ as a Phred-scaled estimate,
  STAR's 255 tied to `--outSAMmapqUnique`; `idxstats` works without an
  index (slowly; checked); §7's second command now shows records;
  `collate` groups without a full sort; the `.bai` step is labeled
  simplified.
- **CRAM.** A successful full read with `-T`; `samtools dict` to check
  `M5`; "reference-based" where the rule needs it; §9(e) runs in a
  subshell with a `trap` and empty `REF_PATH`/`REF_CACHE`.
- **Capture.** `ch16_values.sh` checks exit statuses and quoted
  messages, the CIGAR, MAPQ and idxstats tables, runs `08_align.sh`
  itself on a mismatched and an incomplete index, uses the printed
  QNAME, and no longer pre-indexes `wrong.fa`.
- **§9(c) was wrong on a fast machine:** `touch` right after `cp` can
  share the second, and samtools then prints no warning (reproduced).
  The index is now made an hour older with `touch -d`.
- **§9(f) was wrong:** the nf-core header shows one input pair and a
  `samtools cat` of one BAM; the runs were joined as FASTQ.
- **Teaching:** `genes.gtf.gz` in Have; updating the environment;
  cluster submission with `mkdir -p logs`; MiB/GiB; the memory
  self-check asks when the request can be exceeded; exercise 4 says how
  to show each fix; the CIGAR caption and exercise 6 cross-references
  fixed; the optional download checks SHA-256 and `@SQ` first.
