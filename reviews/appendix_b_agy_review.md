# Appendix B — Antigravity review

Reviewed [Appendix B, Common software packages](../appendices/b-software.qmd), on 2026-12-06.
Revision reviewed: clean working tree at `1d1389a` (after the Codex review fixes). Appendix SHA-256:
`6d2e0273906fbda34390d22ef6673a36ccf48906f09e8a0bc93927e96bcc8003`.

Commit `1d1389a` cleanly resolved the earlier review points: the SAM → sorted BAM and `tximport` handoffs in Figure B.1, the unit breakdown in the MultiQC caption, `fastp` filtering versus base-cutting, the HISAT2 memory caveat, and the versioned `nf-core/rnaseq` 3.28.0 transcriptome-BAM handoff. All card arithmetic (read counts, pair vs. record counts, mapping percentages, and filtered VCF byte size) checks out.

The remaining issues are in the setup block's folder/lockfile assumptions, the new `references.bib` entries, Figure B.1's duplicate-marking step and SVG geometry, an internal contradiction on thread count in the `samtools` card, a leaked handoff in the self-check answer, and a few lookup-table and linter details.

## Findings

### 1. `practice/appB` is not yet ignored by `.gitignore` or cluster `rsync`, and links the wrong chapter

**Medium priority.** [Appendix B](../appendices/b-software.qmd#sec-software-cards-setup), lines 213–215; compare [Chapter 3](../chapters/03-organizing-projects.qmd), line 46, [Chapter 8](../chapters/08-shell-scripts.qmd), lines 2207–2212, and [Chapter 9](../chapters/09-working-remotely.qmd), lines 1542–1553.

Setup step 2 creates `~/bioinf-computing/practice/appB/inputs` and says: *"Inside `practice/`, so the project's `.gitignore` and the copy to the cluster leave it out (@sec-organizing-projects)."*

- **Current book state:** Until the `plans/book_folder_setup.md` migration lands in Chapters 1–10, Chapter 8's `.gitignore` (`data/`, `results/`, `logs/`, `.pixi/`) and Chapter 9's `rsync` exclusions do not exclude `practice/`. A reader who followed Chapters 1–9 and then runs Appendix B's setup puts ~30 MB of FASTQs, indexes, BAMs/SAMs, and HTML reports inside the git working tree (`?? practice/` in `git status`) and includes them in a cluster `rsync`.
- **Cross-reference target:** Even after `book_folder_setup.md` updates Chapters 1–10, `@sec-organizing-projects` (Chapter 3) neither creates `.gitignore` (Chapter 8, `@sec-shell-scripts`, and later `@sec-git`) nor copies the project to the cluster (Chapter 9, `@sec-working-remotely`).

**Suggested correction:** Point the cross-reference to `@sec-shell-scripts` / `@sec-working-remotely` (or `@sec-git`), and until Chapters 1–10 are migrated, note that readers who already initialized git in Chapter 8 should add `practice/` to `.gitignore`.

### 2. `pixi install -e tools` omits `--locked`

**Medium priority.** [Appendix B](../appendices/b-software.qmd#sec-software-cards-setup), lines 202–209; compare [Chapter 2](../chapters/02-book-setup.qmd), lines 127–136 and 250, and [`setup/pixi.toml`](../setup/pixi.toml), line 2.

Every other install command in the book—as well as `scripts/appB_cards.sh` (line 12) and `plans/appendix_b_checks.md` (line 63)—uses `pixi install --locked`. In `setup/pixi.toml`, all eight packages under `[feature.tools.dependencies]` are wildcarded (`"*"`). Without `--locked`, a reader who updates `pixi.toml` while leaving an older `pixi.lock` (a likely slip in the recovery instructions on lines 207–209) or who hand-edited `pixi.toml` triggers a fresh solve against current Bioconda rather than getting the mismatch error Chapter 2 taught them to rely on. (`pixi add` updates both files together, so `--locked` still works if the reader added packages via `pixi add`.)

**Suggested correction:** Use `pixi install --locked -e tools` on line 204.

### 3. Figure B.1's DNA duplicate-marking step conflicts with index timing, `samtools markdup` prerequisites, and `@tbl-tools-file-utilities`

**Medium priority.** [Pipeline SVG](../figures/tools-on-pipeline.svg), lines 2, 29–35, and 54–60; [Appendix B](../appendices/b-software.qmd#sec-software-where), lines 59–61; [File utilities table](../appendices/_tools/file-utilities.md), lines 8 and 13.

The DNA route currently runs `align → (SAM) → sort, index [samtools] → BAM → mark duplicates [Picard, samtools] → call variants [bcftools, GATK] → VCF`, and the caption says *"samtools sorts it by position into a BAM and indexes it, which duplicate marking and variant callers need."* Three things clash here:

1. **Index order:** Neither `picard MarkDuplicates` nor `samtools markdup` requires an input `.bai` index on a coordinate-sorted BAM, and both write a **new** BAM file. Variant callers such as GATK `HaplotypeCaller` require the *duplicate-marked* BAM entering the caller to be indexed (via `samtools index` afterwards, Picard `CREATE_INDEX=true`, or `samtools markdup --write-index`); indexing only before `mark duplicates` leaves the new BAM unindexed.
2. **`samtools markdup` input requirements:** Running `samtools markdup` directly on a paired-end BAM produced by `bwa mem` + `samtools sort` fails (`[markdup] error: no MC tag. Please run samtools fixmate on file first`). As `samtools-markdup(1)` documents, paired reads need name-collated `samtools fixmate -m` before coordinate sorting.
3. **Lookup mismatch:** Readers who see the `samtools` badge under `mark duplicates` in Figure B.1 and look up `samtools` in `@tbl-tools-file-utilities` find no mention of `markdup` or duplicate marking (only `Picard` has a `MarkDuplicates` entry there).

**Suggested correction:** Either keep `Picard` alone under `mark duplicates` in Figure B.1 (matching `@tbl-tools-file-utilities`) or mention `markdup` (after `fixmate -m`) in `samtools`'s utility row; and adjust the step/caption so indexing applies to the final BAM entering variant calling (not as a prerequisite to duplicate marking).

### 4. `references.bib` entries added for Appendix B render a truncated surname, wrong casing, and missing article numbers

**Medium priority.** [`references.bib`](../references.bib), lines 327–444; rendered in `_book/references.html` and `_book/appendices/b-software.html`; rules in [`STYLE-GUIDE.md`](../../book-bioinf-theme/STYLE-GUIDE.md) §9, lines 408–411.

1. **Compound surname parsed as a `von` particle (`daveigaleprevost2017biocontainers`, line 425):** `author = {da Veiga Leprevost, Felipe and ...}` causes BibTeX/citeproc to strip `da` from the in-text citation—rendering `(Veiga Leprevost et al. 2017)` in Appendix B (`b-software.qmd` line 1196)—and to sort the entry under **V** (`Veiga Leprevost, Felipe da`) on the References page. Wrap the surname in braces: `author = {{da Veiga Leprevost}, Felipe and ...}`.
2. **Unbraced tool names and acronyms (`STYLE-GUIDE.md` §9):** Citeproc's title-casing renders `fastp 1.0` as **`“Fastp 1.0: ...”`** (`chen2025fastp`, line 328; note also the Unicode hyphens U+2010 `‐` in `ultra‐fast` and `all‐round`) and turns `RNA-seq` into **`“RNA-Seq”`** in both `dobin2012star` (line 342) and `conesa2016survey` (line 433). Protect `{fastp}`, `{FASTQ}`, `{STAR}`, `{RNA}-seq`, `{Minimap2}`, `{SAMtools}`, `{BCFtools}`, `{MultiQC}`, and `{BioContainers}` with braces in `references.bib`.
3. **Missing article identifiers (`STYLE-GUIDE.md` §9):** Crossref omitted `pages` (article numbers) on three electronic-only journal articles, unlike earlier entries in `references.bib` (`shen2016seqkit`, `wilkinson2016fair`):
   - `chen2025fastp` (*iMeta* 4 (5)): add `pages = {e70078}`
   - `danecek2021twelve` (*GigaScience* 10 (2)): add `pages = {giab008}`
   - `conesa2016survey` (*Genome Biology* 17 (1)): add `pages = {13}`
4. **Online-first vs. print year for STAR (`dobin2012star`, lines 341–353):** Crossref paired the advance-access online date (`year = {2012}, month = oct`) with the January 2013 print issue (`volume = {29}, number = {1}, pages = {15--21}`). Both `plans/appendix_b_tool_facts.md` (line 523) and the theme demo (`book-bioinf-theme/example/cards.qmd`, line 210) cite this paper as **Dobin et al. 2013**, which is also how readers will meet it in methods sections. Consider updating to `dobin2013star` (`year = {2013}, month = jan`).

### 5. The `samtools` card contradicts itself on thread count and leaves `flagstat` out of `Resources`

**Medium priority.** [`samtools` card](../appendices/b-software.qmd#sec-software-card-samtools), lines 640–651 and 678–680; [`scripts/appB_cards.sh`](../scripts/appB_cards.sh), lines 173–175.

- **Thread count:** Line 650 states *"`-@ 2` gives `sort` two extra threads"* (which implies 1 main + 2 extra = 3 threads, exceeding a 2-CPU job), while line 679 states *"`(2 threads for sort)`"*. (`samtools` itself splits here: its shared CLI usage summary prints `Number of additional threads to use [0]`, whereas `samtools-sort(1)` documents `-@ INT` as *"Set number of sorting and compression threads. By default, operation is single-threaded"*, unlike `samtools-view(1)` and `samtools-flagstat(1)`, which say *"additional threads"*.) Make lines 650 and 679 agree.
- **Missing step in `Resources`:** `Typical command` runs three commands (`sort`, `index`, `flagstat`) and `Outputs` marks `star/SRR6357070.flagstat.txt` as **open this first**, but `scripts/appB_cards.sh` runs `flagstat` with `run` rather than `measure`, so `Resources` reports only `Sort 0.2 s, 38 MB; index 0.0 s, 1 MB`. Measure or include `flagstat` alongside `sort` and `index`.

### 6. Self-check Answer 2 lists a `samtools → MultiQC` handoff not present in the exercise's workflow

**Medium priority.** [Self-check](../appendices/b-software.qmd#sec-software-check), lines 1140–1150 and 1165–1176.

The self-check explicitly frames its methods paragraph as a separate workflow from the cards, and the paragraph says only: *"the alignments were sorted and indexed with samtools."* Neither `samtools sort` nor `samtools index` writes a report or log that MultiQC reads (`samtools flagstat` is not run in the paragraph), yet Answer 2 includes `samtools` in *"the reports and logs of FastQC, fastp, STAR, samtools, and Salmon → MultiQC."*

In Answer 1 (which asks readers to fill in the columns *using the tables*):
- `Salmon` (`Taught in`) drops `@sec-probabilistic-methods`, which is listed in `@tbl-tools-quantification`.
- `MultiQC` (`Task`) says `reports` rather than `reports and viewers` (`@tbl-tools-reports-viewers`).

**Suggested correction:** Either add `samtools flagstat` to the methods paragraph (and Answer 1) or drop `samtools` from Answer 2's MultiQC handoff, and match Answer 1's cells to the generated tables.

### 7. Two minor SVG geometry defects in Figures B.1 and B.2

**Low priority.** [`figures/tools-on-pipeline.svg`](../figures/tools-on-pipeline.svg), lines 190–192; [`figures/tool-card-anatomy.svg`](../figures/tool-card-anatomy.svg), lines 42–46.

- **Zero-length arrow `<line>` in Figure B.1:** Line 192 draws `<line x1="483" y1="598" x2="483" y2="598" class="stroke-good" stroke-width="1.5" marker-end="url(#tools-on-pipeline-arrow-good)"/>` at the end of `<line x1="41" y1="598" x2="483" y2="598"/>` (line 190). Under SVG 1.1/2, a zero-length `<line>` with default `stroke-linecap="butt"` has no stroke geometry and undefined tangent direction, which makes `marker-end` rendering browser-dependent. Move `marker-end="url(#tools-on-pipeline-arrow-good)"` onto `<line x1="41" y1="598" x2="483" y2="598"/>` (outside the `<g>`, or shorten line 190 to `x2="470"` and span line 192 from `470` to `483`).
- **Right-edge overflow in Figure B.2:** In `tool-card-anatomy.svg`, the `Outputs` folder box (`<rect x="424" y="112" width="286" .../>`) ends at `x = 710`, while `<text x="628" y="158" font-size="12" font-weight="700">open this first</text>` starts at `x = 628`, leaving 82 units for 15 bold sans-serif characters (~85–95 units wide in common system fonts), so `"first"` touches or crosses the box border. Narrowing the inner file boxes from `width="182"` to `width="168"` (`lib_format_counts.json` needs ~160) and shifting the right-side labels from `x="628"` to `x="614"` keeps the text inside `x = 710`.

### 8. Lookup-table details in `tools.yml` and a `0.x` blind spot in `tests/check-tools.R`

**Low priority.** [`tools.yml`](../tools.yml), lines 508–510, 531, 608, 799–852, and 920; [`tests/check-tools.R`](../tests/check-tools.R), lines 88–95 and 125–143.

| Location | Suggestion |
|:--|:--|
| `variant-callers` (`tools.yml` lines 799–852) | Only `FreeBayes` specifies `coordinate-sorted BAM + reference FASTA`, while `GATK HaplotypeCaller`, `DeepVariant`, and `bcftools mpileup + call` say `BAM + reference FASTA`. Readers comparing the four rows may infer that only FreeBayes requires sorting, when all four require coordinate-sorted BAMs and GATK/DeepVariant also require an alignment index (`.bai`/`.csi`). |
| `quantification`, `Salmon` (`tools.yml` lines 508–510) | `use_when` notes that *"nf-core/rnaseq runs it after STAR by default"*, while `input` lists only `FASTQ + Salmon index (from a transcript FASTA)`. Adding `(or a transcriptome BAM + transcript FASTA)` matches §2, the Salmon card, and the `RSEM` row below it. |
| `quantification`, `kallisto` & `assemblers`, `Trinity` (`tools.yml` lines 531, 920) | Naming `` `abundance.tsv` `` in kallisto's output helps connect it to `tximport`'s *"`quant.sf` files (or similar)"*; noting `*.Trinity.fasta` (or `<out_dir>.Trinity.fasta`) on Trinity matches Trinity 2.16.5's Quick Guide (`plans/appendix_b_tool_facts.md`, line 1194). |
| `samtools` (`tools.yml` line 608) | `facts.release` is `"1.25"`, whereas `setup/pixi.lock` locks `samtools` at **1.24** across all three platforms (`linux-64`, `osx-64`, `osx-arm64`). None of the recorded facts differ between 1.24 and 1.25, so this is cosmetic, unlike `bcftools` (1.25 on `linux-64`, 1.24 on macOS). |
| `tests/check-tools.R` (line 125) | `major <- function(v) sub("^([0-9]+).*$", "\\1", v)` extracts only the leading integer, so any `0.x` breaking release (such as FastQC `0.12 → 0.13` moving from Perl to Python 3, or kallisto `0.48 → 0.50` changing its index format—the `0.x` rule taught in Chapter 2's `@tbl-semver`) passes silently because both return `"0"`. Comparing `0.<minor>` when the major version is `0`—and also checking `facts$source` URLs when HTTP(S)—closes that gap. |

## Small corrections

- **MultiQC card `Sanity check` ([`b-software.qmd`](../appendices/b-software.qmd#sec-software-card-multiqc), line 1050).** Says *"One \*Found\* line for each tool you expected (five here)"* immediately below a console block showing **seven** `Found` lines (Salmon emits three separate `Found` lines across the five tools). Change to *"At least one \*Found\* line for each tool you expected (five tools here)"*.
- **Keyboard shortcut markup ([`b-software.qmd`](../appendices/b-software.qmd#sec-software-how), lines 26–27).** Writes `**Ctrl + F**` and `**Cmd + F**` in bold rather than Quarto's `{{< kbd Ctrl-F >}}` and `{{< kbd Cmd-F >}}` shortcode required by `STYLE-GUIDE.md` §6 (line 194) and used for the same shortcut in Chapter 2 (`02-book-setup.qmd`, line 1186).
- **Links to unwritten chapters ([`b-software.qmd`](../appendices/b-software.qmd#sec-software-tasks), line 81).** Line 81 explains that *"("planned" books are not written yet)"*, while 13 of the 20 `@sec-` cross-references in Appendix B resolve to chapter stubs in this book that currently hold only an *Under construction* callout (including `@sec-language-landscape`, `@sec-fasta-fastq`, `@sec-sam-bam-cram`, `@sec-intervals-variants`, `@sec-environments`, and `@sec-nf-core`). Adding a brief parenthetical that some linked chapters in this book are also still under construction avoids surprising readers who click through now.

## Verification performed

- Checked the clean working tree at `1d1389a`. No book, registry, figure, or script files were modified; only this review file was added.
- Syntax-checked all **23 Bash blocks** in `appendices/b-software.qmd` with `bash -n` (substituting the two `_variables.yml` URLs), and ran both `bash -n` and `shellcheck` (0.11.0 from `setup/.pixi/envs/default`) on `scripts/appB_cards.sh`: all passed cleanly.
- Checked the installed binaries and man pages in `setup/.pixi/envs/tools` (`fastqc` 0.13.0, `fastp` 1.4.0, `STAR` 2.7.11b, `salmon` 2.12.0, `samtools` 1.24, `minimap2` 2.31-r1302, `bcftools` 1.24, `multiqc` 1.35) against `setup/pixi.lock`, `tools.yml`, and the generated `appendices/_tools/*.md` files.
- Re-ran the `bcftools` setup `printf` commands and `bcftools view -i 'QUAL>=20 && INFO/DP>=10'` in a temporary directory outside the workspace, confirming the 3 retained records and exact 559-byte output size (when invoked with relative paths).
- Inspected `_book/appendices/b-software.html` and `_book/references.html` to verify that all **20 `@sec-` cross-references**, all table/figure anchors, and all **9 bibliography keys** resolved, and checked how citeproc formatted each reference.
- Parsed `figures/tools-on-pipeline.svg` and `figures/tool-card-anatomy.svg` as XML, audited theme classes against `_extensions/bioinf/bioinf-rules.scss`, checked line/box/text coordinates against `viewBox` and container bounds, and verified `figures/multiqc-general-stats.png` dimensions and colour type (1940 × 410 RGB, opaque light background) against the MultiQC caption.
