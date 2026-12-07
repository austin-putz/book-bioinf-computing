---
title: "Appendix B — Common software packages"
subtitle: "Appendix plan · optional · agreed"
date: 2026-11-29
---

**Part:** Appendices · **Label:** optional · **Status:** agreed
2026-11-29 (open questions decided by Austin, *Decisions*); revised the
same day after `appendix_b_codex_review.md` (what changed and why:
*Review response* at the end). Confirmed appendix: added to
`PLAN_CHAPTERS.md`, `_quarto.yml`, `index.qmd`, and a stub
`appendices/b-software.qmd` (`{#sec-software}`); misconceptions added
to `misconceptions.yml`. Desk checks and the Intel-Mac card run done
2026-11-30 (`appendix_b_tool_facts.md`); checks needing other machines
are in `appendix_b_checks.md`. Every statement here about what a tool does,
its language, inputs, outputs, memory, or maintenance is *to verify*
against the tool's own documentation, for the release discussed, before
drafting (*Checks to capture*).

## Why this appendix

There is no place in the book where tools are gathered. They appear
scattered across chapters, each for a different reason:

| Where | What it covers | What it leaves out |
|:------|:---------------|:-------------------|
| Ch 11, table of example tools | what 8 tools are written in, what they need to run | what they do, inputs, outputs |
| Ch 16–17 | samtools, bedtools, bgzip/tabix as format tools | other tools that read those formats |
| Ch 26 | MultiQC as the report of an nf-core run | the tools behind each section of the report |
| Ch 30–31 | BLAST, BWA, Bowtie, minimap2, Salmon to explain algorithms | when to choose one over another |

Readers need one place to answer three questions when they meet a tool
name (in a methods section, a pipeline log, a lab protocol, or a later
book): *what does it do, what goes in and comes out, and when would I
use it instead of the alternative?* This appendix answers those
questions and sends readers on.

## Purpose and rules

- **Recognition, not instruction.** Series `PLAN.md` §7 gives sequencing
  QC, trimming, and read alignment to the Genomics book, quantification
  to Transcriptomics, and variant calling to Genomics. This appendix
  names each tool, says what it is for, shows its inputs and outputs and
  one typical command, and **links to the book or chapter that teaches
  it**. It does not teach how to interpret results (e.g., what a FastQC
  warning means for an experiment) or how to tune parameters. Same
  pattern as the book's scope rule: "make readers aware of every core
  item … defer depth to the book that owns the topic."
- **Facts from official sources, dated, for one release.** What a tool
  does, its inputs and outputs, its language, its memory needs, and its
  licence come from the tool's own documentation, manual, or paper (by
  DOI), with the date checked and the release they apply to. Tools
  change between major releases (language, index format, options), so a
  fact without a release is not recorded.
- **No rankings** ("the best aligner") unless a benchmark paper is
  cited, and even then phrased as "commonly used for", not "best".
- **Neutral choices.** Where several tools do the same job, the
  "use it when" column says what *distinguishes* them (data type,
  speed, memory, what output you need), not which is better.
- **Versions from one place.** Every version number shown comes from
  the book environment's `pixi.lock` (through `tools.yml`, below), never
  typed by hand. Chapter 26's pipeline and module versions stay tied to
  its own pinned pipeline release, not to this appendix.
- **Links:** official docs, GitHub repos, Bioconda pages, papers by DOI
  (series rule). No unofficial tutorials.
- **Grows with the series.** Rows start with "Taught in: Genomics
  (planned)" as plain text and get section links as those books are
  written.

## Outcome and check

- **Outcome:** given a tool name from a methods section or pipeline log,
  readers can say what kind of job it does, what files it needs and
  produces, which alternatives exist, and where in the series to learn
  it.
- **Check (lookup and choice):** a short methods paragraph *written for
  the appendix*, describing the book's own yeast workflow (so every tool
  it names has a row, and nothing depends on a paper's wording). Readers:
  1. for each tool named, fill in *category · input → output · taught
     in* from the tables;
  2. name one file handoff (which tool's output is the next tool's
     input, e.g. STAR's BAM → samtools);
  3. choose a suitable alternative for one tool and say why, using the
     "Use it when" column (e.g. Salmon instead of STAR + featureCounts
     when a BAM is not needed).
  Answers given.

## Planned sections

1. **How to use this appendix.** Opens with a **linked task list** (one
   link per landscape table) and a one-line hint: "Looking for one tool?
   Search this page for its name (Ctrl-F / Cmd-F)." Common aliases and
   command spellings appear in the tables so that search finds them
   (BWA-MEM vs bwa-mem2 and `bwa mem`; Subread vs `featureCounts`;
   BLAST+ vs `blastn`). Names the three questions (what, in → out,
   when). Links Chapter 4 (reading a methods section) and Chapter 11
   (what tools are written in). [callout: background]

2. **Where tools sit in an analysis.** One static SVG of two **example**
   paths (labelled as examples, not as the only way), with each step
   labelled by its file type and its common tools as badges:
   - **Inputs drawn where they enter:** reference genome, annotation
     (GTF), and transcriptome / index beside the steps that need them.
   - **QC as a side output** (reports, not a step the reads pass
     through); **trimming and duplicate marking as conditional**
     (dashed: used when the data or pipeline call for them).
   - DNA: FASTQ → (trim) → align (BWA-MEM, Bowtie2) → BAM → (mark
     duplicates) → call variants → VCF.
   - RNA, through a genome: FASTQ → (trim) → spliced align (STAR,
     HISAT2) → genomic BAM; BAM + GTF → count (featureCounts) →
     per-sample counts, **combined across samples** into a count matrix.
   - RNA, **quantify from reads:** FASTQ + transcriptome index →
     Salmon or kallisto → quantification table per sample. The tool rows
     distinguish kallisto's pseudoalignment from Salmon's selective
     alignment.
   - MultiQC collecting the logs and reports of **supported tools** into
     one report.
   Short text: most "which tool?" questions are really "which step,
   and which kind of input?". The pipeline Chapter 26 runs
   (nf-core/rnaseq) is one specific arrangement of these steps; its
   defaults are described there, at its pinned release, not here.
   [fig-tools-on-pipeline]

3. **Landscape tables, one per task.** The core of the appendix. Each
   table has the same columns (below), typically 3–7 rows (more where
   the task needs it). A tool with several uses appears in each table it
   belongs to, with inputs and outputs for *that* use (e.g. minimap2's
   short-read genomic preset and its spliced long-read preset are
   separate rows). Planned tables and candidate rows:

   | Table | Candidate tools |
   |:------|:----------------|
   | `tbl-tools-read-qc` | FastQC, fastp (QC report), seqkit stats, NanoPlot (long reads) |
   | `tbl-tools-trimming` | fastp, Cutadapt, Trim Galore (description tied to the release discussed: 2.x is reported to be a rewrite, to verify), Trimmomatic |
   | `tbl-tools-dna-aligners` | BWA-MEM (`bwa mem`) / bwa-mem2, Bowtie2, minimap2 (`-ax sr`, short reads) |
   | `tbl-tools-rna-aligners` | STAR, HISAT2, minimap2 (`-ax splice`, long reads) |
   | `tbl-tools-long-read` | minimap2 (`map-ont` / `map-hifi`), NanoPlot, Flye, hifiasm |
   | `tbl-tools-quantification` | Salmon (selective alignment), kallisto (pseudoalignment), featureCounts (Subread package), HTSeq-count, RSEM |
   | `tbl-tools-alignment-qc` | samtools flagstat/stats, Qualimap, RSeQC, Picard CollectMetrics family |
   | `tbl-tools-file-utilities` | samtools, bcftools, bedtools, seqkit, bgzip/tabix (htslib), Picard (MarkDuplicates) |
   | `tbl-tools-variant-callers` | GATK HaplotypeCaller, DeepVariant, bcftools mpileup/call, FreeBayes |
   | `tbl-tools-assemblers` | SPAdes, MEGAHIT, Flye, hifiasm, Trinity (RNA) |
   | `tbl-tools-similarity-search` | BLAST+ (`blastn`, `blastp`, …), DIAMOND, MMseqs2 |
   | `tbl-tools-reports-viewers` | MultiQC (collects supported tools' reports), IGV, UCSC/Ensembl genome browsers |
   | `tbl-tools-analysis-packages` | R/Python packages, not command-line tools: tximport (import abundance estimates), DESeq2, edgeR, limma (test for differential expression), Seurat, scanpy (single-cell), Biopython, pysam (read files in Python) |

   **Columns (every table):**

   | Column | Content | Example (FastQC) |
   |:-------|:--------|:-----------------|
   | Tool | name linked to official docs; aliases and command name where they differ | FastQC (`fastqc`) |
   | What it does | one plain sentence | summarizes read quality and content per file |
   | Input → output | file types, for this use | FASTQ (or BAM/SAM) → HTML report + zip |
   | Use it when | what distinguishes it from the other rows | a first look at any short-read file; per-file, no changes to the reads |
   | Taught in | chapter link, or planned book as plain text | Genomics (planned); its report appears in Ch 26 through MultiQC |

   Five columns keep each table readable on one screen. Language,
   licence, and versions go in the tool cards and in `tools.yml`, not in
   these tables.

4. **Older names in methods sections.** A short table of tools readers
   meet in older papers, with columns *Older name · What it did · What
   to look for today · Source*. "What to look for today" names current
   tools for **the same task**, without claiming one replaced the
   other. A tool is called "no longer developed" only where its own page
   says so; age, or a newer tool's existence, is not evidence. Planned
   rows (each to verify):
   - TopHat / TopHat2 (spliced alignment) → HISAT2, STAR. TopHat's own
     page: "largely superseded by HISAT2" (quoted in the facts file).
   - Cufflinks, split by task: transcript assembly → StringTie;
     differential expression → count-based packages (DESeq2, edgeR).
     Cufflinks' page names **no** successor and no deprecation (last
     release 2.2.1, 2014), so "What to look for today" is the book's
     own suggestion, and the text says so.
   - Bowtie 1 is **not** listed: not retired (last release 1.3.1,
     2021), and still the right tool for some short-read uses.
   - Also note in the DNA aligner table, not here: BWA's README says
     BWA-MEM "will be replaced by minibwa for short reads" (quoted in
     the facts file); BWA-MEM itself is still released and widely used.
   Links Chapter 4 (methods sections). [tbl-tools-older]

5. **Tool cards.** One card each for the tools readers are most likely
   to run first. Every card has the same fields, in this order:

   | Field | Content |
   |:------|:--------|
   | What it does | one or two sentences |
   | Use it when / not when | data types and situations; the alternative to reach for instead |
   | Inputs | files and indexes it needs, with the format chapter linked (Ch 15–17), and which earlier card produced them |
   | Outputs | the files it writes (listed, as captured), and which one you look at first |
   | Typical command | **one focal command**; where it runs; shown, not run, with captured output |
   | Sanity check | one quick check that the output is what you expect (a file exists and is non-empty, a read count, a line in the log) |
   | Resources | measured on the card's example, labelled with OS, CPU architecture, threads, and peak memory in stated units; index building and analysis timed separately; a large-genome figure only where the tool documents one, with source |
   | What to look at | the one or two lines or plots a beginner checks first, no interpretation beyond "where to look" |
   | Common mistakes | 2–3, each tied to a book chapter (wrong reference build Ch 15, BAM not coordinate-sorted before indexing Ch 16, threads not matching the job Ch 10) |
   | Facts | language, licence, version tested and the platform it was captured on (from `pixi.lock`), docs link, paper DOI |
   | Taught in | the chapter or book that owns it |

   **One setup block before all cards** (shown once, reproducible from a
   clean start): the working folder (`~/bioinf-computing/practice/appB/`:
   inside `practice/`, so the project's `.gitignore` and the rsync to
   the cluster already leave it out, which a top-level `appB/` would
   not; to confirm with `book_folder_setup.md`), the input paths, the
   environment (`pixi run -e tools …`), and the **prerequisite steps**:
   decompress the reference, build the STAR index (with a small
   `--genomeSAindexNbases`, as STAR documents for small genomes; value
   computed from chromosome I's length and recorded) and the Salmon
   index. Index builds live here so each card keeps one focal command.
   All cards run **on one machine**, so STAR's BAM is already where
   samtools needs it (no transfer step).

   **What the yeast cards can and cannot show.** The reference is
   chromosome I only, but the nf-core fixture's reads were evidently
   chosen to come mostly from chromosome I: on the Intel-Mac run (2026-11-30)
   STAR mapped **81.8 %** of pairs uniquely and Salmon **82.9 %**, with
   library type **ISR** detected (the Codex review expected low rates;
   the run shows otherwise). The STAR and Salmon cards show these
   numbers and say why they are high here: a rate only means something
   against the reads and reference you intended (reads from the whole
   genome against chromosome I alone would map far less). Logs give
   clues to wrong pairing, reference, or strandedness, but checking the
   inputs and settings is still needed.

   **Cards (8) and their examples:**

   | Card | Why this one | Example | Handoff |
   |:-----|:-------------|:--------|:--------|
   | FastQC | the first tool almost everyone runs | `fastqc` on SRR6357070_1 and _2 | reports → MultiQC |
   | fastp | QC and trimming in one, with its own report | trim the pair, compare read counts before/after | JSON report → MultiQC |
   | MultiQC | the report readers see from every nf-core run (Ch 26) | collect the FastQC and fastp outputs into one report | from FastQC, fastp |
   | STAR | a common spliced aligner (its role in nf-core/rnaseq: Ch 26) | align the pair to chromosome I (index from setup); read `Log.final.out` | BAM → samtools |
   | Salmon | quantification from reads, without a genomic BAM | quantify the pair against the chromosome I transcripts (index from setup); open `quant.sf` | none |
   | samtools | the tool every BAM passes through | coordinate-sort, then index, then `flagstat` STAR's BAM | from STAR |
   | minimap2 | the long-read aligner | align 138 *Arabidopsis* chloroplast HiFi reads (separate fixture, below) to the chloroplast genome with `-ax map-hifi`; all 138 map | none |
   | bcftools | the VCF counterpart of samtools | filter a ready-made **tiny VCF** (separate fixture, below) by QUAL and DP | none |

   Candidates for later cards: BWA-MEM, HISAT2, featureCounts, Cutadapt,
   bedtools (already taught in Ch 17), BLAST+ (already in Ch 30).

6. **How to judge a tool you have never seen.** Short checklist,
   linked to Chapters 4 and 20, in this order:
   1. **Fit:** does it take the files you have and give the output your
      next step needs? Does it fit your data type and question?
   2. **Documentation:** a documented version, inputs, outputs, and
      memory; a small example with an expected result you can rerun.
   3. **Terms:** a licence you can use it under; a paper (DOI) or
      citation instructions.
   4. **Signals, not rules:** on Bioconda or BioContainers, used in an
      nf-core pipeline, recent releases, issues answered. A quiet release
      history or absence from Bioconda can still fit a reliable tool.
   [callout: tip]

7. **Further reading.** Annotated: the Bioconda and BioContainers
   catalogues, the nf-core module list (as a living catalogue of
   tools with tested commands), and one or two review or benchmark
   papers per table only where they help choose (verified with scite).

## Generating the tables from `tools.yml`

Series `PLAN.md` proposes a `tools.yml` per book ("registries of file
formats and tool versions, linted like `notation.yml`"). This appendix
is the first user. **Decided: build it now** (2026-11-29).

**One record per tool, one entry per use.** Facts about the tool itself
(name, aliases, docs, language, licence) sit on the tool; inputs,
outputs, advice, and teaching links sit on each use, so a tool in
several tables describes each use correctly. Proposed format:

```yaml
- id: minimap2
  name: minimap2
  aliases: []
  executable: minimap2
  docs: https://lh3.github.io/minimap2/
  doi: 10.1093/bioinformatics/bty191       # to verify with scite
  facts:                                    # release-specific, each sourced
    release: "2.x"                          # the release these apply to
    language: C
    license: MIT
    source: https://github.com/lh3/minimap2  # where checked
    checked: 2026-11-29
  packages:                                 # replaces in_book_env
    - name: minimap2
      channel: bioconda
      environment: tools
      platforms: [linux-64, osx-64, osx-arm64]   # confirmed by the lint
  retired: false
  uses:
    - table: dna-aligners
      label: minimap2 (`-ax sr`)
      does: Aligns short genomic reads to a reference.
      input: FASTQ + reference FASTA
      output: SAM (or PAF)
      use_when: One tool for short and long reads; ...
      taught_in: [genomics]                 # planned book: plain text
    - table: long-read
      label: minimap2 (`-ax map-ont`, `map-hifi`)
      does: Aligns long reads to a reference.
      input: FASTQ + reference FASTA
      output: SAM (or PAF)
      use_when: ...
      taught_in: [sec-indexing-genomes, genomics]

- id: featurecounts
  name: featureCounts                       # the lookup label
  aliases: [Subread]
  executable: featureCounts
  packages:
    - name: subread                         # package name differs
      channel: bioconda
      environment: null                     # not in the book env
  ...
```

- **Build: a script writes committed Markdown** (decided 2026-11-29).
  `scripts/appB_tool_tables.R` reads `tools.yml` and writes each
  landscape table with `knitr::kable()` (one table system, series rule)
  into committed include files (e.g. `appendices/_tools/dna-aligners.md`),
  each with its `tbl-` label and caption. Appendix B and Chapter 11
  `{{< include >}}` them. The publish workflow needs no R, and
  `freeze: auto` does not matter, since the pages contain no executed
  code. Run it after editing `tools.yml` (a `Makefile` target).
- **Chapter 11** gets an explicit, ordered list of tool ids (its eight
  tools, in its own order) and reads only the `language` and
  `packages` facts, so the two pages never disagree.
- **Lint (`tests/`):**
  - the include files are newer than `tools.yml` (else: "run
    `make tools-tables`");
  - every `docs` link is on the tool's own domain or GitHub;
  - every `taught_in` value is a declared planned book (rendered as
    plain text) or a real local anchor (`sec-…`, e.g. `sec-nf-core`);
  - every package with an `environment` is in `pixi.lock` for each
    listed platform;
  - every `facts` block has `release`, `source`, and `checked`.
- Spot-check in the rendered book: `tbl-` anchors resolve, captions
  show, links work.

**Built (2026-12-06, step 1).** As proposed above, with these changes:

- `tools.yml` at the book root (beside `misconceptions.yml`): 48 tools,
  13 tables, every fact from `appendix_b_tool_facts.md`. Top-level
  `capture_platform` (osx-64), `books` (planned books shown as text),
  `allowed_hosts`, and `tables` (order and captions). Per tool: `kind`
  (tool, package, or web; UCSC and Ensembl are web), `doi` as a list
  (first = the one to cite). Per use: `detail` (command or preset,
  shown in brackets after the linked name so Ctrl-F finds it) and an
  optional `order`. Dropped: `retired` (the *Older names* table stays
  hand-written) and per-package `platforms` (the check uses every
  platform in `pixi.lock`).
- `scripts/appB_tool_tables.R` writes `appendices/_tools/<table>.md`
  (kable pipe table + `: caption {#tbl-tools-<table>}`) and
  `appendices/_tools/facts-<tool>.md` for the 8 card tools. A facts
  file is the whole **Facts** field (`Facts` / `:   …`), because an
  include is only expanded at the start of a line: a card includes it at
  the left margin between its fields (tested: renders inside the
  `.tool-card` list). Its version comes from `pixi.lock` for the capture
  platform and names any platform that differs (bcftools: 1.25 on
  linux-64).
- `tests/check-tools.R` (`make check`): the "includes newer than
  `tools.yml`" check became **regenerate and compare** (file times are
  not kept by git). Also checks that the locked **major** version matches
  `facts.release` (so a Salmon-style rewrite forces a recheck), and DOI
  shape. Tested by planting five errors in a copy: all reported.
- `Makefile`: `tools-tables`, `check`, `book`.
- Every docs and repo link loaded on 2026-12-06 (GATK's page blocks
  scripts; read in a browser the same day).
- **Step 2 (2026-12-06):** the 13 tables are in
  `appendices/b-software.qmd` under *Tools by task*
  (`sec-software-tasks`), one heading per table
  (`sec-software-<table>`), so the page's contents list doubles as the
  task list. Each generated table sits in `.wide-table` with its
  caption first (as Appendix A) and fixed column widths
  (`tbl-colwidths="[17,25,22,24,12]"`: without them each table sized
  its columns differently). The bracket after a tool name is left out
  when it only repeats a one-word name. Checked at 1400 px and in a
  390 px frame: desktop reads well; on a phone the five columns are
  narrow and rows tall (a minimum table width was mocked as the
  alternative, for Austin to choose).
- **Theme 14d02b9 (Austin, 2026-12-06):** minimum table width chosen
  for the phone view: a `.wide-table` is at least 40rem and scrolls
  sideways (Appendix A's tables too).
- **Step 3 (2026-12-06): the eight cards** in *Tool cards*
  (`sec-software-cards`), one heading each (`sec-software-card-<tool>`).
  - **Setup block** (`sec-software-cards-setup`): `pixi install -e
    tools` (pixi's message for an older `pixi.toml`, quoted:
    `unknown environment 'tools'`; `pixi run -e tools` checked to work
    from a subfolder), the inputs into `practice/appB/inputs` (new
    `_variables.yml` entry `testdata-modules-url`, the `modules` commit
    `b0a0c57`), the tiny VCF written with `printf` (byte-identical to
    the old heredoc; pasted tabs are less safe), the STAR and Salmon
    indexes, and the "what these examples can show" paragraph.
  - **Order changed:** MultiQC is **last** (it collects FastQC, fastp,
    STAR, samtools' flagstat, and Salmon), and samtools follows STAR.
  - **Numbers** from a fresh run of `scripts/appB_cards.sh` (run2,
    2026-12-06, Intel Mac), after two script changes (VCF by `printf`;
    STAR's index log inside `star_index/`). Same results as run1;
    times differ (STAR 32 s vs 47 s in run1 and the theme mock).
  - **Found while writing:** `samtools flagstat` on STAR's BAM says
    100 % mapped because STAR writes no unmapped reads by default
    (`outSAMunmapped None` in `source/parametersDefault`): now a common
    mistake on the samtools card. minimap2's 52 secondary alignments
    all fall in the chloroplast's inverted repeat (two copies of
    26,264 bp, 84,171–110,434 and 128,215–154,478, found by aligning
    NC_000932.1 to itself with `minimap2 -x asm5`; the GenBank record
    does not annotate it); 12 of the 18 supplementary ones start in the
    first ten bases or at the repeat edge (circular genome written as a
    line).
  - **MultiQC screenshot** `figures/multiqc-general-stats.png`
    (`fig-multiqc-general-stats`), light mode, cropped to General
    Statistics so no folder paths (with the user name) show; column
    owners checked in `multiqc_general_stats.txt`.
  - **Pandoc trap:** a definition starting `@sec-x.` became a numbered
    example, and `(@sec-x)` elsewhere then showed "(2)". No field may
    start with a cross-reference.
  - SeqKit's sanity check uses `-T --quiet | cut -f 1,4` so the output
    fits the card.
- **Step 4 (2026-12-06): the two SVGs**, checked in light and dark
  mode in the rendered page (headless Chrome).
  - `figures/tools-on-pipeline.svg` (720 × 668) in a new section 2,
    *Where tools sit in an analysis* (`sec-software-where`), with the
    plan's short text (nf-core/rnaseq uses STAR, then Salmon from
    STAR's alignments). Layout: DNA lane on top; RNA reads shared,
    then branching into route A (through the genome) and route B
    (quantify from the reads); a QC strip where six supported tools'
    reports feed MultiQC → one HTML report; a legend. Badges match
    the tables' names (`tximport` combines route B's tables;
    duplicate marking: Picard, samtools). In-lane QC: FastQC on reads,
    `flagstat` on the DNA BAM.
  - `figures/tool-card-anatomy.svg` (720 × 452) in the cards' intro,
    from the Salmon card: What it does / Use it when band; Inputs →
    `salmon quant` (with Resources) → Outputs folder, `quant.sf`
    heavier (ink stroke, "open this first"), library type, mapping
    rate and log in green, `cmd_info.json` muted; Sanity check, What
    to look at, and Common mistakes (warn: a pitfall) below; a line
    naming Facts and Taught in.
  - Drafted with small Python helpers in the scratchpad (box widths
    from text length); the SVGs are the content, edited directly
    from now on.
- **Step 5 (2026-12-06): the text sections.** Page order now: How to
  use (`sec-software-how`: task list grouped Reads / Alignment / After
  alignment / Other jobs / Looking at results, search hint, background
  callout), Where tools sit, Tools by task, Older names
  (`sec-software-older`, `tbl-tools-older`: TopHat/TopHat2, Cufflinks,
  Cuffdiff; Bowtie 1 and BWA-MEM explained in a paragraph), Tool cards,
  How to judge (`sec-software-judge`: four questions, tip "Find a
  tested command" on nf-core modules, misconception
  `newest-tool-best`), Check yourself (`sec-software-check`: the
  methods paragraph, three tasks, answers), Further reading
  (`sec-software-reading`).
  - Misconception callouts after the FastQC (`fastqc-fail-means-bad`),
    STAR (`no-error-means-right`, which also serves as §5's pitfall), and
    Salmon (`all-aligners-give-bam`) cards. Both FastQC sentences are
    on the module's help page (facts file §2).
  - `references.bib`: 8 entries verified with scite and fetched from
    the DOIs (`chen2025fastp`, `dobin2013star` (print issue 2013; renamed after the agy review),
    `li2018minimap2`, `patro2017salmon`, `danecek2021twelve`,
    `ewels2016multiqc`, `daveigaleprevost2017biocontainers`,
    `conesa2016survey`); Bioconda was already there.
  - Facts lines now cite `[@key]`: the generator finds the key by DOI
    in `references.bib` and stops if the entry is missing.
  - Under-construction box removed: the appendix is written. Still to
    add later: Chapter 11's records.
- Later: Chapter 11's tools not in the appendix (ShellCheck, Nextflow,
  sourmash) get records when Chapter 11 is written.

## Visuals and teaching aids

### Figures (SVG, §7)

| Label | Section | Kind | What it shows |
|:------|:-------:|:-----|:--------------|
| `fig-tools-on-pipeline` | 2 | static | Two example paths (DNA; RNA through a genome and RNA quantified from reads) as file cards joined by steps; reference, annotation, and index as inputs where they enter; QC as side outputs; trimming and duplicate marking dashed (conditional); per-sample counts combined into a matrix; tools as neutral badges; MultiQC collecting supported tools' reports. Colour roles: file types vs steps vs tools (theme classes). |
| `fig-tool-card-anatomy` | 5 | static | One card drawn as inputs → tool → outputs, with the output to open first highlighted. Shown once, so readers know how to read every card. |

### Interactive figure (Observable JS, optional)

- None (decided 2026-11-29: plain tables only).

### Tables (§5)

| Label | Section | Columns |
|:------|:-------:|:--------|
| `tbl-tools-*` (13 tables) | 3 | Tool · What it does · Input → output · Use it when · Taught in |
| `tbl-tools-older` | 4 | Older name · What it did · What to look for today · Source |
| `tbl-card-<tool>` (8) | 5 | **Definition list** in `::: {.tool-card}` (chosen 2026-12-06 after mock-ups of both at desktop and phone width; theme `example/cards.qmd`). |

### Code (§6)

- Card commands: **shown, not run**, with captured output in `.console`
  blocks, all run on one machine by `scripts/appB_cards.sh` from a clean
  folder, which also records the expected output files, sanity-check
  results, and timings (index builds and analysis separately).
- `filename="Terminal (laptop)"` (or compute node, if an index build
  needs it) on every command; annotations for each option used.

### Plots

- None of our own. A MultiQC screenshot (open-source tool on our own
  data, allowed by series `PLAN.md`) on the MultiQC card, captioned
  with the tool and version.

### Animation (manim)

- None.

### Callouts (§3)

| Section | Type | Content |
|:-------:|:-----|:--------|
| 1 | Background | This is a reference: you do not need to read it in order; search for a tool's name; each row links to where it is taught. |
| 5 | Pitfall | A tool that finishes without an error has not necessarily done what you meant (wrong reference, wrong strandedness, single-end run as paired). Compare the log's summary numbers with what you expected, then check inputs and settings. |
| 6 | Tip | How to judge a tool you have never seen (checklist). |

### Self-checks and exercises (§4)

- Optional appendix: no required exercises.
- One self-check at the end: the lookup-and-choice exercise from
  *Outcome and check*.

## Examples and data

- **Running dataset:** `SRR6357070_1.fastq.gz`, `SRR6357070_2.fastq.gz`,
  `genome.fa.gz`, `genes.gtf.gz` (all already in `data/README.md`).
- **Transcript FASTA for Salmon** (checked 2026-11-30): use
  `reference/transcriptome_match_gtf.fa` at the pin: exactly the 124
  transcripts of `genes.gtf`. The folder's `transcriptome.fasta` adds
  `Gfp_transgene_gene`. Recorded in `data/README.md`. The commit also
  has prebuilt `salmon*.tar.gz` and `star.tar.gz` indexes; the book
  builds its own, so the index matches the tool version in `pixi.lock`
  (Salmon 2.x cannot read Salmon 1.x indexes).
- **Long-read file for minimap2** (chosen 2026-11-30): 138 real PacBio
  HiFi reads from the *Arabidopsis thaliana* chloroplast (nf-core
  test-datasets, `modules` branch, 1.8 MB FASTA) and the chloroplast
  reference NC_000932.1 from NCBI. nf-core has no yeast long reads; the
  two other candidates were rejected (simulated mixed bacterial reads;
  moth reads with another species' reference): see the facts file.
  Recorded in `data/README.md`; the Darwin Tree of Life ENA accession
  is still to look up for the citation.
- **Tiny VCF for bcftools:** for now a 5-record stand-in written by
  `scripts/appB_cards.sh` (made-up variants on chromosome I); replaced
  by Chapter 17's fixture once it exists, and labelled on the card as a
  separate example.
- Where commands run: see *Code*.

## Book environment

The cards need tools not yet in `setup/pixi.toml` (currently python,
r-base, seqkit, nano, tree, shellcheck): fastqc, fastp, multiqc, star,
salmon, samtools, minimap2, bcftools. Chapters 16–17 will add samtools,
bcftools, bedtools anyway. **Decided: option B** (2026-11-29), a
separate environment: `[feature.tools]` and
`[environments] tools = ["tools"]`, run as `pixi run -e tools …`.

- **Done (2026-11-30):** added to `setup/pixi.toml`; `pixi lock` solves
  all three platforms, and the default environment's locked packages
  are unchanged. `tools` installs at **2.3 GB** on osx-64 (default
  1.1 GB). Versions per platform in the facts file (bcftools 1.25 on
  linux-64, 1.24 on macOS; openjdk differs too).
- **Java:** the conda `openjdk` package sets `JAVA_HOME` but puts no
  `java` in the environment's `bin/` (seen on osx-64), and FastQC 0.13
  runs the first `java` on `PATH`. On macOS, `/usr/bin/java` follows
  `JAVA_HOME`, so it works; on Austin's Mac, Homebrew's Java 26 was
  found first. On the Apple silicon Mac (2026-11-30), a system Java 11
  was installed, yet `/usr/bin/java` ran the environment's Java 27, so
  macOS is settled. On Linux (Nova, 2026-11-30) the package does put
  `java` in `bin/` (OpenJDK 23.0.1-internal), so FastQC works with no
  extra setting; no `pixi.toml` change.
- **`tools` includes the core dependencies** (pixi's default: an
  environment includes the default feature unless told otherwise).
  Readers then have Python, R, and seqkit beside the tools in one
  environment.
- **Test the whole matrix before release:** a locked solve
  (`pixi install --locked -e tools`) and a smoke run of every card's
  command on `linux-64`, `osx-64`, and `osx-arm64`. A `noarch` package
  (e.g. FastQC) needs no per-platform build, but its Java dependency
  must still resolve.
- If `tools` cannot solve on one platform, document the supported
  route for those readers (e.g. run the cards on the cluster), and
  confirm the default Chapter 2 environment still works on all three.
- If the lock resolves different versions on different platforms, each
  card's *Facts* names the platform its output was captured on.

## Misconceptions

(Entries in `misconceptions.yml`, updated after the review.)

- `newest-tool-best`: "The newest tool (or the one in the latest paper)
  is the one I should use." Reality: the right tool depends on the data
  type, the question, and what the rest of the pipeline expects;
  established tools in maintained pipelines are often the safer choice.
  [§3 "Use it when" column; §6 checklist]
- `fastqc-fail-means-bad`: "A red FAIL in FastQC means the data are bad."
  Reality: FastQC's thresholds assume a random library. Its own
  documentation for **Per Base Sequence Content**: "Nearly all RNA-Seq
  libraries will fail this module because of this bias, but this is not
  a problem which can be fixed by processing, and it doesn't seem to
  adversely affect the ablity to measure expression" (sic). This does
  not make every failure harmless; what each module means is taught in
  Genomics. [FastQC card]
- `no-error-means-right`: "If the tool finished without an error, the
  output is right." Reality: wrong reference, strandedness, or pairing
  produce valid-looking files. Compare the log's summary numbers with
  what you expected *for the reads and reference you intended* (the
  book's reads map at about 82 % to chromosome I), then check inputs
  and settings. [§5 pitfall; STAR and Salmon cards]
- `all-aligners-give-bam`: "Salmon and STAR do the same thing, so they
  give the same output." Reality: an aligner places reads on a
  reference (genomic alignments, as SAM or BAM); Salmon run on reads
  estimates abundance per transcript and writes a table, with no genomic
  BAM. [§2 figure; quantification table; Salmon card]

## Links to other chapters and books

- Builds on: Ch 4 (methods sections, tool docs), Ch 10 (threads and
  memory requests), Ch 11 (what tools are written in; `-Xmx`), Ch 15–17
  (formats), Ch 20 (downloads, Bioconda), Ch 23–24 (environments,
  containers).
- Referenced from: Ch 4, Ch 11 (shares `tools.yml`), Ch 16, Ch 17,
  Ch 26 (each tool section in the MultiQC report), Ch 30–31.
- Leads to: Genomics (QC, trimming, alignment, variants) and
  Transcriptomics (spliced alignment, quantification) as they are
  written.

## Official links to include

- Each tool's own documentation site or GitHub repository (one per row).
- [Bioconda](https://bioconda.github.io/) and
  [BioContainers](https://biocontainers.pro/) package pages.
- [nf-core modules](https://nf-co.re/modules) as a catalogue of tools
  with tested commands.

## Further reading (candidates)

- Bioconda paper (Grüning et al. 2018, *Nature Methods*): why most
  tools install the same way. (verify with scite; fetch BibTeX)
- One review or benchmark per landscape table only where it helps
  choose (e.g., RNA-seq aligners/quantifiers); to search with scite.

## Checks to capture

Status 2026-11-30. Evidence for every "done" in
`appendix_b_tool_facts.md`; what is left for other machines in
`appendix_b_checks.md`.

| # | Check | Status |
|:-:|:------|:-------|
| 1 | What each tool does, inputs, outputs (official docs) | **done** for all ~50 tools; a few output lists still from memory (marked in the facts file) |
| 2 | Language and licence by release | **done.** Salmon 2.x **is** a Rust rewrite (2.0.0, 2026-06-13; BSD-3-Clause; new index format). Trim Galore 2.x **is** a Rust rewrite with FastQC built in (Bioconda installs 2.7.0). Ch 11's "STAR, Salmon · C++" row must change (Salmon: Rust) |
| 3 | Maintenance status | **done.** TopHat "largely superseded by HISAT2" (own page); Cufflinks: no statement; Trinity's "no dedicated funding" notice removed 2026-11-20, new releases since; MEGAHIT no numbered release since 2019; Qualimap quiet since 2023 (no statement) |
| 4 | nf-core/rnaseq defaults | **done for 3.28.0** (latest, 2026-11): trimmer Trim Galore, aligner `star_salmon`, featureCounts for biotype QC; 3.28.0 runs Salmon 2.11.0. Ch 26's pin still to choose |
| 5 | Transcript FASTA at the pin | **done:** `transcriptome_match_gtf.fa` |
| 6 | STAR `--genomeSAindexNbases` | **done:** 7 for chromosome I |
| 7 | STAR memory for a mammal | **done:** README "at least 16GB of RAM, ideally 32GB"; default `limitGenomeGenerateRAM` 31 GB "enough for human or mouse genome" |
| 8 | Long-read fixture | **done:** *Arabidopsis* chloroplast HiFi reads + NC_000932.1 |
| 9 | Pixi solve and card runs | solve **done** (3 platforms); cards **done on osx-64, osx-arm64, and linux-64 (Nova)** (same results); and WSL (2026-12-01) |
| 10 | FastQC RNA-seq sentence | **done** (quoted above) |
| 11 | Pages that refused automated access | **done** (2026-12-06, in a browser): GATK 4.7.0.0, `-Xmx4g` in the examples; GATK asks to cite Van der Auwera & O'Connor 2020 (book) and, for HaplotypeCaller, Poplin et al. 2017 (10.1101/201178); BLAST+ manual documents 2.17.0, cites itself. `appendix_b_checks.md` Part 4 |
| 12 | Darwin Tree of Life ENA accession for the chloroplast reads | **done:** PacBio run ERR8705874, study PRJEB50917, sample SAMEA7522149 (now in `data/README.md`) |

## Austin's notes

- 

## Decisions (Austin, 2026-11-29)

1. **Scope: all 13 landscape tables now** (RNA, DNA, long reads,
   assembly, similarity search, viewers, R/Python packages), not only
   the RNA-seq path.
2. **Run the cards in a separate pixi environment** (option B): a
   `tools` feature in `setup/pixi.toml`, run as `pixi run -e tools …`,
   so Chapter 2's core install stays small. Platform builds to check.
3. **Build `tools.yml` now** and generate the landscape tables from it;
   Chapter 11's language table reads the same file; a lint checks it
   against `pixi.lock`.
4. **Card format: mock both** (table per card and definition list) in
   the theme's `example/`, then pick one. **No interactive filter
   table**: plain tables only.
   **Chosen (2026-12-06): definition list** (`::: {.tool-card}` in a
   `#tbl-card-<tool>` div). The table version squeezed commands into a
   narrow column on a phone and is hard to edit as a grid table. Theme
   commit 5f60a62, `example/cards.qmd`, STYLE-GUIDE §5.
5. **Title and file:** "Common software packages",
   `appendices/b-software.qmd`, `{#sec-software}`.
6. **minimap2 card uses a tiny long-read file** (after the review), so
   the card shows what minimap2 is mainly for.
7. **Tables built by a script into committed Markdown includes** (after
   the review), not executed in the page: no R in the publish workflow,
   and a lint catches includes older than `tools.yml`.

## Review response (Codex, 2026-11-29)

Source: `appendix_b_codex_review.md`. All points accepted; two needed
Austin's choice (decisions 6–7).

| # | Review point | Response | Where |
|:-:|:-------------|:---------|:------|
| 1 | One record per tool, one entry per use; aliases; executable vs package; dated facts; `sec-nf-core`; planned books as text | Accepted. Registry restructured; `sec-nf-core` confirmed as Ch 26's anchor | *Generating the tables* |
| 2 | Chromosome I reference lowers mapping rates; fix the 12% probe; minimap2 fixture; bcftools VCF | Accepted. Caveat added to cards; probe rewritten; long-read file chosen (decision 6); VCF as separate fixture | §5, *Examples and data*, `misconceptions.yml` |
| 3 | Reproducible cards: setup block, handoffs, one machine, sort before index, index builds as prerequisites, small-genome STAR setting, transcript FASTA at the pin, labelled measurements | Accepted. Pin checked: two transcript FASTAs exist; which matches `genes.gtf` still to check | §5, *Examples and data* |
| 4 | Test the optional environment on all three platforms; does `tools` inherit core; package mapping instead of `in_book_env` | Accepted. `tools` includes the core dependencies; fallback route if a platform fails | *Book environment*, registry |
| 5 | Build needs R in CI; registry-only edits and caching; phone-width card mocks | Accepted, solved differently: script writes committed includes (decision 7). Long and short card mocks at phone width | *Generating the tables*, *Tables* |
| 6 | Diagram: examples, QC side output, conditional steps, inputs, featureCounts BAM + GTF, matrix, "supported tools", nf-core defaults in Ch 26 | Accepted | §2, figure table |
| 7 | Release-tied facts (Trim Galore, Salmon 2.x); "Older names…" with "What to look for today"; Bowtie 1 not retired; Cufflinks by task | Accepted. Language changes recorded as to verify (not yet checked by us) | §3, §4, *Checks* 2–3 |
| 8 | Narrow two misconceptions | Accepted: FastQC probe uses Per Base Sequence Content only; STAR/Salmon probe asks which command gives a genomic BAM for IGV | *Misconceptions* |
| 9 | Task list, search hint, aliases; 3–7 rows as typical | Accepted | §1, §3 |
| 10 | Self-check as lookup and choice on an author-written paragraph | Accepted | *Outcome and check* |
| 11 | Checklist: fit and I/O first; signals not rules | Accepted | §6 |

## Review response (Codex, 2026-12-06: the written appendix)

Review in `reviews/appendix_b_codex_review.md`. Each point checked
against the files, run logs, and docs before changing.

| # | Finding | Response |
|:-:|:--------|:---------|
| 1 | FastQC may not find Java on macOS | **Not changed.** Settled in `appendix_b_checks.md`: on both Macs `/usr/bin/java` (Apple's stub, always present) follows the `JAVA_HOME` pixi sets and runs the environment's Java 27; rechecked 2026-12-06 with `PATH=/usr/bin:/bin`. On Linux the conda `openjdk` puts `java` in `bin/`. The failure needs `/usr/bin` off `PATH`. |
| 2 | Figure B.1 skips SAM → sorted BAM, and tx2gene | Accepted: DNA route now align → (SAM) → sort, index (samtools) → BAM; route B has a "transcript → gene" reference at tximport and ends in "gene counts, estimated"; caption and SVG title updated. |
| 3 | MultiQC caption: units, hidden columns | Accepted; my caption was wrong: FastQC's columns are *shown* (`multiqc_data.json` headers), just right of the crop. Caption now gives each count with its unit (86,950 alignment records; 41,441 read pairs; 95,212 reads). |
| 4 | samtools/bedtools cells | Accepted: flagstat counts alignment records; `.crai` added; bedtools can write BAM. |
| 5 | fastp: filtering vs quality trimming | Accepted: the card says what the command does; `--cut_*` modes named as off by default. Trimming row reworded. |
| 6 | Self-check treats 8 GB as a limit | Accepted: question now "memory is tight"; answer gives the minimums, the index-building figure (HISAT2 manual: about 200 GB with `--snp`/`--ss`/`--exon`, quote in the facts file), and "measure a test run". |
| 7 | nf-core: which BAM Salmon reads; version | Accepted: section 2 and the Salmon card name the transcriptome BAM and release 3.28.0. |
| — | Small corrections | All accepted: Figure B.2 (`wc -l` described, NumReads = read pairs); STAR "unsorted, mates together" (two places); minimap2 log lines now from run2, matching its 0.4 s; the intro says which cards use non-yeast data; the self-check says it is a separate example. |

Figure B.1 was regenerated with the scratchpad helper (still present);
edit the SVG directly if it is gone.

## Review response (Antigravity, 2026-12-07: after the Codex fixes)

Review in `reviews/appendix_b_agy_review.md`, of `1d1389a`. Each point
checked before changing.

| # | Finding | Response |
|:-:|:--------|:---------|
| 1 | `practice/` not yet in `.gitignore`/rsync; wrong chapter linked | Accepted. Chapters 8–9 are not migrated yet (`book_folder_setup.md`). Setup step 2 now says: add `practice/` to `.gitignore` in VS Code if missing (`sec-shell-scripts`), and `--exclude /practice/` when copying to the cluster (`sec-working-remotely`). Simplify once Chapters 8 and 9 do this themselves. |
| 2 | `pixi install -e tools` without `--locked` | Accepted: `pixi install --locked -e tools`, as in Chapter 2 and the card script. |
| 3 | Figure B.1: index before duplicate marking; `samtools markdup` needs `fixmate`; table mismatch | Accepted: DNA route is now align → (SAM) → sort → BAM → mark duplicates (Picard only, matching the table) → index → call variants; caption and SVG title updated. |
| 4 | `references.bib`: "da", casing, article numbers, STAR year | Accepted, all checked in the rendered page and on Crossref: `{da Veiga Leprevost}`; tool names and `{RNA-seq}` braced; ASCII hyphens in the fastp title; `pages` = Crossref `article-number` (e70078, giab008, 13); STAR is `dobin2013star` (Crossref published-print 2013-01-01). |
| 5 | samtools card: thread wording; `flagstat` not timed | Accepted: "`-@ 2` lets `sort` use two threads" (samtools-sort(1): "sorting and compression threads"); `flagstat` timed the script's way on run2 (0.05 s, 1 MB, three runs) and `scripts/appB_cards.sh` now measures it. |
| 6 | Self-check: samtools → MultiQC; two cells | Accepted: samtools dropped from the MultiQC handoff (with why); Salmon's Taught in and MultiQC's task now match the tables. |
| 7 | Zero-length arrow; "open this first" near the edge | Accepted: the MultiQC strip's arrow now has length; Figure B.2's Outputs column moved 10 left and its boxes narrowed (176). |
| 8 | `tools.yml` details; `0.x` blind spot | Accepted except samtools `facts.release` 1.25 vs locked 1.24: by design (`facts.release` = the release the facts were checked against; the tested version comes from `pixi.lock`). Variant callers all take a "coordinate-sorted, indexed BAM"; Salmon's input adds the transcriptome-BAM mode; kallisto `abundance.tsv` (verified in its manual and source); Trinity's output named. `check-tools.R` now compares `0.minor` when the major is 0 and checks `facts.source` hosts (added `pypi.org`, the official Python index, used by five tools). |
| — | Small corrections | Accepted: MultiQC "at least one *Found* line" per tool; `{{< kbd >}}` for shortcuts (STYLE-GUIDE §6); a note that some linked chapters are still being written. |

## Open questions

- None at the moment.
