# Appendix B — Codex review

Reviewed [Appendix B, Common software packages](../appendices/b-software.qmd), on 2026-12-06.
The review covers the working tree based on `448a0d9`, including the local edits to the appendix and generated card facts.

The task tables and cards work as a lookup reference. The main corrections are in the figure handoffs, how the tables describe inputs and outputs, and the FastQC setup. The MultiQC screenshot matches the captured percentages.

## Findings

### 1. FastQC can fail after a successful tools-environment install

**Medium priority.** [Appendix B](../appendices/b-software.qmd#sec-software-cards-setup), lines 184–202 and 309–316.

The Intel Mac capture used Homebrew Java. In the installed macOS Pixi environment, OpenJDK is at `$JAVA_HOME/bin/java`, with no `java` in the environment's `bin/`. FastQC 0.13.0's launcher searches for `java` on `PATH` or accepts an explicit `--java` path. The launcher ignores `JAVA_HOME` unless the command uses it to supply an explicit Java path.

I ran the installed FastQC on the captured yeast R1 with `JAVA_HOME` set and `PATH` restricted to the tools environment. It exited 1 with `FileNotFoundError: … 'java'`. Adding the environment's Java with `--java` produced both the HTML and ZIP and exited 0. Add a short macOS fallback in the card, using an activated tools shell or expanding `"$JAVA_HOME/bin/java"` **inside** the shell that Pixi activates. A path expanded by the outer shell may point to a different Java. The platform testing note in the plan already identifies this dependency. [Hands-on checks](../plans/appendix_b_checks.md)

### 2. Figure B.1 skips two consequential file handoffs

**Medium priority.** [Pipeline SVG](../figures/tools-on-pipeline.svg), lines 16–42 and 127–155, and [Appendix B](../appendices/b-software.qmd#sec-software-where), lines 54–66.

- **DNA route.** BWA-MEM and Bowtie2 produce SAM in the appendix's own table. The figure jumps straight to BAM and only shows optional duplicate marking before variant calling. FreeBayes's table row already calls for coordinate-sorted BAM, and the GATK example assumes an indexed alignment. Add a compact `convert / sort / index` handoff, or label the caller input as a prepared BAM and name the preparation in the caption. [DNA aligner table](../appendices/_tools/dna-aligners.md) · [Variant caller table](../appendices/_tools/variant-callers.md) · [GATK HaplotypeCaller](https://gatk.broadinstitute.org/hc/en-us/articles/360037225632-HaplotypeCaller)
- **RNA route B.** The caption says this route ends with a genes-by-samples count matrix, but the figure shows only quantification files going to tximport. Gene-level summarization also needs the transcript-to-gene mapping that the package table already lists. Add that reference input at the tximport arrow and label the output `estimated gene counts` to distinguish them from the feature assignments in route A. The tximport table can include the length matrix alongside counts and abundance. Apply the figure correction to the SVG's accessible title too. [R and Python package table](../appendices/_tools/analysis-packages.md) · [tximport vignette](https://bioconductor.org/packages/release/bioc/vignettes/tximport/inst/doc/tximport.html)

### 3. Figure B.3 juxtaposes different counts under similar labels

**Medium priority.** [MultiQC figure](../figures/multiqc-general-stats.png) and [caption](../appendices/b-software.qmd#fig-multiqc-general-stats), lines 1070–1076.

The displayed percentages match the capture for Salmon **82.9%**, STAR **83.7%** mapped and **81.8%** uniquely mapped, and fastp **8.6%** duplication. The two count columns need interpretation. In the report export, samtools' **Reads mapped** is **86,950 mapped BAM records**, including secondary alignments. Salmon's **M Aligned** is **41,441 paired-end fragments**, rounded to **0.0 M** in the screenshot. The fastp count is **95,212 individual reads** after filtering. Add the exact values and units to the caption or recapture with fewer columns and more precision. The **15/30** indicator is the report UI's count of enabled columns, and the PNG displays only the leftmost nine metric columns. The distinction explains both the apparent zero and the blank FastQC rows. [MultiQC General Statistics documentation](https://docs.seqera.io/multiqc/reports)

### 4. Several lookup cells give the wrong output or counting unit

**Medium priority.** [Tool registry](../tools.yml), lines 616–628 and 750–756. Correct the registry and regenerate the table includes.

| Table row | Correction |
|:--|:--|
| Alignment QC, samtools | `flagstat` counts **alignment records** by flag, including secondary and supplementary records when present. The card explicitly teaches this, but the table calls them reads. [samtools flagstat manual](https://www.htslib.org/doc/samtools-flagstat.html) |
| File utilities, samtools | Add the usual CRAM index suffix **`.crai`**. The current list gives only `.bai` and `.csi` while including CRAM among the inputs. [samtools index manual](https://www.htslib.org/doc/samtools-index.html) |
| File utilities, bedtools | Include **BAM** among the possible outputs. For example, `intersect` normally emits BAM for BAM input A, and `-bed` requests BED output. [bedtools intersect manual](https://bedtools.readthedocs.io/en/latest/content/tools/intersect.html#bed-output-when-using-bam-input) |

### 5. The fastp card conflates quality filtering and quality trimming

**Medium priority.** [fastp card](../appendices/b-software.qmd#sec-software-card-fastp), lines 397–400 and 422–447, and [trimming row](../tools.yml#L148).

The command enables no quality-cut option. Its capture shows adapter trimming and whole reads discarded for low quality or excess Ns. The card's opening description makes low-quality base trimming sound like part of that particular command. State what the example does, and describe the optional quality-cut modes separately. Keep the table's description of the tool's capabilities, with the same distinction between trimming bases and filtering reads. [fastp documentation](https://github.com/OpenGene/fastp#per-read-cutting-by-quality)

### 6. The self-check treats a memory recommendation as a job limit

**Medium priority.** [RNA aligner row](../tools.yml#L385) and [self-check answer](../appendices/b-software.qmd#sec-software-check), lines 1135–1137 and 1156–1160.

HISAT2 is a reasonable lower-memory alternative for alignment with an existing index. The README’s 8 GB recommendation is a minimum. The exercise treats it as a ceiling. The index, thread count, and whether the job builds the index matter. HISAT2 documents a much larger requirement for building a mammal-sized graph index with certain annotations or variants. Ask for the likely lower-memory choice, with a compatible prebuilt index and a memory estimate for the intended run. Keep the alternative answer about transcript quantification when the analysis needs no genomic read alignments. [HISAT2 manual](https://github.com/DaehwanKimLab/hisat2/blob/master/MANUAL.markdown)

### 7. The nf-core handoff needs the type of BAM and an identifiable version

**Medium priority.** [Appendix B](../appendices/b-software.qmd#sec-software-where), lines 62–66, and [Salmon card](../appendices/b-software.qmd#sec-software-card-salmon), lines 702–706.

The prose says Salmon quantifies from STAR's alignments, just after Route A shows a genome BAM. In nf-core's `star_salmon` route, STAR also projects alignments onto the **transcriptome** for Salmon's alignment-based quantification. The genome BAM in the STAR card is a different output, and the Salmon card uses FASTQ directly. Name the projected transcriptome BAM. The linked Chapter 26 is still a stub. Give the release number behind the claims about defaults. [Chapter 26](../chapters/26-nf-core.qmd) · [Versioned nf-core/rnaseq usage](https://nf-co.re/rnaseq/3.22.2/docs/usage)

## Small corrections

- **Figure B.2.** `wc -l quant.sf` works from inside `salmon/SRR6357070/`. The appendix tells readers to run the cards from `practice/appB`, where the card uses the full relative path. Use that path in the graphic or indicate the output folder as the working directory. In the same visual and the card, label paired-end Salmon `NumReads` as estimated **fragments**. [Salmon SVG](../figures/tool-card-anatomy.svg) · [Salmon card](../appendices/b-software.qmd#sec-software-card-salmon)
- **STAR.** Change “in read order” to “unsorted, with mates adjacent” at lines 535–537 and 613. The manual guarantees input order only in a particular single-threaded mode. The capture happens to follow input order for primary mate-1 records, but the card uses two threads. [STAR manual source](https://github.com/alexdobin/STAR/blob/master/extras/doc-latex/STARmanual.tex)
- **Minimap2.** Its console excerpt is from a different capture than the resource line. The first run's log says **0.544 s** and the first run's OS timer rounds to **0.6 s**. The later run's log says **0.347 s** and its OS timer is **0.4 s**. The 138 reads and 122 MB agree. Use the later log with the later timer, or label the two runs. [minimap2 card](../appendices/b-software.qmd#sec-software-card-minimap2)
- **Example inputs.** The introduction describes eight tool cards on the book's yeast data, but the minimap2 card uses Arabidopsis chloroplast reads and the bcftools card uses a synthetic VCF. The self-check uses trimmed reads for STAR and Salmon, whereas the cards use raw FASTQs. Label the self-check as a separate example so its handoffs are clear. [Appendix introduction](../appendices/b-software.qmd#sec-software-how) · [Self-check](../appendices/b-software.qmd#sec-software-check)

## Verification performed

- `make check` passed for **48 tools and 13 generated task tables**. The current rendered HTML has **15 tables** (13 task tables, the older-names table, and the self-check answer), all eight Facts fields, and all three figures. All **24 distinct Quarto cross-reference targets** in the appendix resolved. All **22 Bash blocks** passed syntax checks with the Quarto URL variables substituted.
- Inspected both SVGs as XML and rendered each with the book's light and dark figure colors. Inspected the MultiQC PNG against the existing report export, and compared selected card numbers and output claims against the existing Intel Mac logs and files. Reproduced the FastQC Java failure and workaround locally on one read file.
- Used the existing book HTML and Intel Mac captures. Browser layout at narrow widths, fresh installs on Linux or Apple silicon, and a full rerun of the cards were outside these checks.
