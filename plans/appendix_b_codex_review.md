---
title: "Review of Appendix B — Common software packages"
subtitle: "Codex review of appendix_b.md"
date: 2026-11-29
---

The lookup format fits the book. A reader can meet an unfamiliar tool in a
methods section, identify its role and file types, and find where to learn
more. I would keep all 13 plain landscape tables, the separate Pixi
`tools` environment, the shared registry, the two card mockups, and the
agreed title and anchor. The most important changes are to make the
registry support tools with several uses and to explain what the
chromosome I fixture can demonstrate.

## Resolve before drafting

1. **Give each tool one identity and one row per use.** The sample
   `category` field can put FastQC in one table, but fastp, MultiQC,
   minimap2, samtools and several assemblers recur. A list of categories
   alone still leaves one set of inputs and outputs for different modes.
   Keep canonical IDs, aliases, docs and version-scoped facts on the tool
   record, with task-specific inputs, outputs, selection advice and
   teaching links on its entries. For example, minimap2's short-read
   genomic and spliced long-read entries should describe their own
   presets. Give Chapter 11 an explicit list of IDs in its intended
   order. Keep the lookup label, executable and package name distinct
   where they differ, as with featureCounts and Subread. Record the
   verification date and source for version-sensitive facts. The sample
   `sec-nfcore` should be `sec-nf-core`. Let the link check accept
   declared planned books as plain text and validate real local anchors.
   [Registry proposal](appendix_b.md#generating-the-tables-from-tools.yml) ·
   [Chapter 26 source](../chapters/26-nf-core.qmd) ·
   [minimap2 manual](https://github.com/lh3/minimap2/blob/master/minimap2.1)

2. **Define what the yeast cards demonstrate.** The reads come from a
   yeast RNA-seq library and the reference covers chromosome I alone.
   Reads from elsewhere in the genome can lower the STAR mapping and
   Salmon assignment rates for entirely expected reasons. Capture and
   explain the actual summaries, and change the 12% STAR probe so the
   reader first asks what reference was intended and checks the log
   against that expectation. Logs can give clues to wrong pairing,
   reference or strandedness. Checking the inputs and settings is still
   necessary. Keep the yeast example for STAR and Salmon. For minimap2, I
   would choose the proposed tiny long-read fixture if the card's main
   lesson is long-read alignment. If it uses the existing RNA-seq pair
   with the unspliced `sr` preset, call it a demonstration of the SAM
   output and explain the limitations for spliced reads. Give the
   bcftools card a ready-to-use VCF fixture and identify it as a separate
   example. [Dataset and reference](../data/README.md) ·
   [Current misconception probes](../misconceptions.yml) ·
   [minimap2 manual](https://github.com/lh3/minimap2/blob/master/minimap2.1)

3. **Make the cards reproducible from a clean start.** State the working
   directory, input paths and prerequisites in one setup block. Make the
   handoffs explicit for MultiQC (FastQC and fastp reports) and samtools
   (STAR alignment). If STAR and samtools run on different machines,
   account for the transfer or use the same machine for both. Specify
   coordinate sorting before indexing. The STAR and Salmon index builds
   belong in the prerequisite steps so each card can retain one focal
   command. STAR documents a smaller suffix-array setting for small
   genomes. For Salmon, upstream nf-core test config names
   `reference/transcriptome.fasta` at a different commit. Check that path
   at the book's pin and confirm it matches the chromosome I annotation
   before adding its checksum. If it needs to be generated, record the
   generator and its version alongside the pinned reference inputs.
   Capture expected files and a minimal sanity check for each card, with
   separate timings for index building and analysis. Label measurements
   with OS, architecture, threads and peak-memory units. Quote larger
   reference memory figures only where documented and relevant.
   [STAR parameters](https://github.com/alexdobin/STAR/blob/master/source/parametersDefault) ·
   [nf-core test config](https://github.com/nf-core/rnaseq/blob/master/conf/test.config) ·
   [samtools index manual](https://www.htslib.org/doc/samtools-index.html)

4. **Test the complete optional Pixi environment on the three target
   platforms.** Require a locked solve and a small smoke run on each
   advertised platform. A separate native package for each platform is
   unnecessary for a `noarch` package such as FastQC, whose Java
   dependency still needs to resolve. Decide explicitly whether
   `tools` inherits the core dependencies. Pixi includes the default
   feature unless told otherwise. Replace `in_book_env: true` with a
   package and environment mapping so the lint can confirm membership
   for each supported platform. Label each card version with the
   platform used for the capture if the lock resolves different versions.
   Keep Chapter 26's pipeline and module versions tied to its own pin.
   If the full optional environment cannot solve on one target, document
   the supported route for those readers and verify that the default
   Chapter 2 environment still works on all three.
   [Book manifest](../setup/pixi.toml) ·
   [Pixi environment configuration](https://pixi.prefix.dev/latest/reference/pixi_manifest/#the-environments-table) ·
   [Pixi lockfile](https://pixi.prefix.dev/latest/workspace/lockfile/) ·
   [FastQC package listing](https://anaconda.org/bioconda/fastqc)

5. **Add the table generator to the build plan.** The publishing workflow
   currently installs Quarto alone. Executing `knitr::kable()` from
   `tools.yml` on a clean checkout also requires R, knitr and the YAML
   reader. Declare those build dependencies and test that a registry-only
   edit refreshes both Appendix B and Chapter 11 under the chosen caching
   setup. Spot-check that generated tables have working `tbl-` anchors,
   captions and links in the rendered book. Mock a long card as well as
   a short one and try both formats at phone width. I would lean toward a
   definition list if it keeps commands, console output and annotations
   readable there.
   [Publishing workflow](../.github/workflows/publish.yml) ·
   [Quarto table documentation](https://quarto.org/docs/authoring/tables)

## Correct the tool descriptions and diagram

- **Separate the generic workflow from Chapter 26's pipeline.** Label
  the two paths as examples. Give QC a side output, show trimming and
  duplicate marking as conditional, and draw the reference genome,
  annotation and transcriptome/index as inputs where needed. MultiQC
  gathers supported logs and reports, so change “every step” to
  “supported tools.” Label the direct RNA branch “quantify from reads,”
  then distinguish kallisto's pseudoalignment from Salmon's selective
  alignment in the tool rows. Show genomic BAM + GTF going to featureCounts
  and explain that combining per-sample counts gives a matrix. In
  nf-core/rnaseq 3.26.0, the default is STAR with Salmon and
  featureCounts is used for QC. The stand-alone Salmon card and the
  pipeline's transcriptome-alignment route are distinct. Chapter 26 is
  currently a stub, so verify its defaults and FastQC links when its
  release is pinned.
  [MultiQC documentation](https://docs.seqera.io/multiqc/getting_started/running_multiqc) ·
  [Salmon documentation](https://github.com/COMBINE-lab/salmon) ·
  [nf-core/rnaseq 3.26.0 usage](https://nf-co.re/rnaseq/3.26.0/docs/usage/)

- **Make release and legacy labels precise.** The Trim Galore row
  describes the older Cutadapt wrapper. Upstream documents a Rust
  rewrite for 2.x. Salmon similarly changed from C++ to Rust in 2.x,
  and the index format changed. Tie the language, dependencies and
  commands to the release discussed, especially where Chapter 11 reuses
  the data. I would rename the historical section “Older names in
  methods sections” and use “What to look for today” as its comparison
  column. Bowtie 1 has its own upstream releases, so age and the
  existence of Bowtie 2 are insufficient evidence of retirement.
  For Cufflinks, specify which task is being compared before suggesting
  a successor. [Trim Galore history](https://www.trimgalore.com/reference/credits/) ·
  [Salmon migration guide](https://github.com/COMBINE-lab/salmon/blob/master/MIGRATION.md) ·
  [Bowtie releases](https://github.com/BenLangmead/bowtie/releases)

- **Narrow two misconception answers.** FastQC's Per Base Sequence
  Content documentation gives a specific example of expected RNA-seq
  bias. Use that module in the probe and avoid generalizing to every
  FastQC threshold or assuming a duplication failure is benign. For
  STAR versus Salmon, ask which configured command produces the
  coordinate-sorted genomic BAM needed for IGV. Alignment can be written
  as SAM or BAM depending on the tool and options. Salmon can also read
  transcriptome alignments in its alignment-based mode.
  [FastQC sequence content](https://www.bioinformatics.babraham.ac.uk/projects/fastqc/Help/3%20Analysis%20Modules/4%20Per%20Base%20Sequence%20Content.html) ·
  [FastQC duplication levels](https://www.bioinformatics.babraham.ac.uk/projects/fastqc/Help/3%20Analysis%20Modules/8%20Duplicate%20Sequences.html) ·
  [STAR parameters](https://github.com/alexdobin/STAR/blob/master/source/parametersDefault) ·
  [Salmon CLI](https://combine-lab.github.io/salmon/reference/cli/)

## Improve lookup and the self-check

- Put a linked task list and a one-line “search this page by tool name”
  hint at the top. Include common aliases and command spellings where
  readers will find them, such as BWA-MEM versus BWA-MEM2 and Subread
  versus `featureCounts`. The R/Python table has eight planned rows,
  one more than the stated 3–7 target. Treat 3–7 as a typical size and
  use the “Use it when” column to show which tools solve different
  problems, such as importing abundance estimates versus testing for
  differential expression. [Landscape tables](appendix_b.md#planned-sections)
- Make the self-check a small lookup and choice exercise. A short
  author-written methods paragraph based on the book's pinned workflow
  would let every named tool map to a row and would avoid depending on
  the original study's wording or tool list. Ask readers to identify one
  file handoff and choose a suitable alternative for one tool. That
  tests the “when would I use it?” part of the outcome.
  [Outcome and check](appendix_b.md#outcome-and-check)
- Put input/output compatibility and fit to the analysis first in the
  tool-selection checklist. Installation channels, nf-core usage, a
  DOI and release cadence can inform the decision. A quiet release
  history or absence from Bioconda can be compatible with a reliable
  tool. A documented version, licensing terms and a small example with
  an expected result give readers more concrete things to check.
  [Tool-selection checklist](appendix_b.md#planned-sections)

The review checked repository links and selected upstream documentation.
The full tool inventory, the transcript FASTA at the book's exact pin,
the Pixi matrix and the eight card runs still need verification.
