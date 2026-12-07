---
title: "Appendix B — Tool facts and local checks"
subtitle: "Evidence record for appendix_b.md (checked 2026-11-30)"
date: 2026-11-30
---

The *Checks to capture* of `appendix_b.md` that could be done from the
Intel Mac. Two parts:

- **Local checks** (run here, 2026-11-30): test data at the pin, the
  `tools` environment, and the eight cards on osx-64.
- **Tool facts** (four groups, A–D): what each tool does, inputs and
  outputs, current release, language, licence, maintenance, docs, DOI,
  Bioconda package, each with its source URL. Gathered from official
  sources only (project sites, repos and release pages, Bioconda,
  CRAN/Bioconductor/PyPI, nf-co.re). DOIs checked with scite on
  2026-11-30 unless marked otherwise.

What still needs Austin's machines or a browser: `appendix_b_checks.md`.

## Local checks (2026-11-30)

### Transcript FASTA at the pin (check 5)

Commit `9dd6d01` of nf-core/test-datasets, `reference/`:

| File | Records | IDs shared with `genes.gtf` (124) | Extra |
|:--|--:|--:|:--|
| `transcriptome.fasta` | 125 | 124 | `Gfp_transgene_gene` |
| `transcriptome_match_gtf.fa` | 124 | 124 | none |

**Use `transcriptome_match_gtf.fa`**: exactly the GTF's 124
transcripts. MD5 `ddc1ca6e1207f2cecc7fd87b8cb861b7`, SHA-256
`1990f17eec8e7d7fd750b6de03426fafcfe9188c529c23f16971482e3910599f`,
154,846 bytes. (Sequences not compared base by base with `gffread`
output; IDs only.) Note: ID comparison needs `LC_ALL=C` sorting for
`comm` (IDs such as `tA(UGC)A`).

### STAR's `--genomeSAindexNbases` (check 6)

Chromosome I is 230,218 bp. STAR's formula
min(14, log2(GenomeLength)/2 − 1) = min(14, 17.81/2 − 1) = 7.9 → **7**.
(The whole yeast genome, ~12 Mb, would give about 10–11.) Verbatim
manual text in facts B, *Special questions*.

### Long-read fixture (check 8)

nf-core/test-datasets has no yeast long reads. Candidates looked at
(branch `modules`, commit `b0a0c57`):

| Candidate | What it is | Verdict |
|:--|:--|:--|
| `prokaryotes/bacteroides_fragilis/nanopore/fastq/test.fastq.gz` (10 MB) | 1,000 reads named `NC-006347.1_…_aligned` / `NC-000913.3_…` / `…_unaligned`: **simulated** reads from *B. fragilis* NCTC 9343 and *E. coli* K-12 mixed, while the folder's genome is another strain (FDAARGOS_1225) | no: simulated, mixed, mismatched reference |
| `eukaryotes/deilephila_porcellus/mito/` HiFi reads (14.5 Mb) | real HiFi reads; the folder's reference `MW539688.1` is a **different species** (*Theretra latreillii lucasii*, a seed for MitoHiFi) | no: mismatched reference |
| `eukaryotes/arabidopsis_thaliana/plastid/ddAraThal4.HiFi.reads.fasta` (1.8 MB) | **138 real PacBio HiFi reads** (Darwin Tree of Life specimen ddAraThal4), mean 13.3 kb, FASTA (no qualities); downsampled 2023-12-21 (`155793f`) | **chosen**, with the reference from NCBI |

Reference: *A. thaliana* chloroplast **NC_000932.1** (NCBI
E-utilities `efetch`, FASTA). On the card run, all 138 reads mapped
(`map-hifi`; 52 secondary, 18 supplementary alignments, as expected
for the chloroplast's inverted repeats; to confirm in the text).
MD5: reads `d6fb71572bd9ccaee51cf331679e9a79`, reference
`685ece807fb4701156b88034afb7aecb` (fetched 2026-11-30).
Licence: nf-core/test-datasets MIT for the subsample; DToL reads public
in ENA; NCBI RefSeq record public. To record in `data/README.md`.

### `tools` environment (check 9, solve part)

Added to `setup/pixi.toml` as `[feature.tools.dependencies]` +
`[environments] tools = ["tools"]` (includes the default feature).
`pixi lock` (pixi 0.84.2) solved all three platforms in 2 s; the
**default environment's locked packages are identical** to before on
linux-64, osx-64, and osx-arm64 (`pixi list` compared per platform).

| Package | linux-64 | osx-64 | osx-arm64 |
|:--|:--|:--|:--|
| fastqc | 0.13.0 (noarch) | 0.13.0 | 0.13.0 |
| fastp | 1.4.0 | 1.4.0 | 1.4.0 |
| multiqc | 1.35 (noarch) | 1.35 | 1.35 |
| star | 2.7.11b | 2.7.11b | 2.7.11b |
| salmon | 2.12.0 | 2.12.0 | 2.12.0 |
| samtools | 1.24 | 1.24 | 1.24 |
| minimap2 | 2.31 | 2.31 | 2.31 |
| bcftools | **1.25** | 1.24 | 1.24 |
| openjdk | **23.0.1** | 27.0.1.1 (lock); `java -version` printed 26.0.2.1 | 27.0.1.1 |

bcftools and Java differ by platform (so a card's *Facts* names its
capture platform). Installed size on osx-64: **2.3 GB** for `tools`
(default env 1.1 GB); `pixi install -e tools --locked` took 21 s with a
warm cache. The Java version mismatch on osx-64 (lock 27, runtime 26)
is to look into.

### Card run on Intel Mac (check 9, osx-64)

`scripts/appB_cards.sh`, 2 threads, macOS 15.7.9, x86_64, BSD `time`
(peak = maximum resident set size). Times are each tool's own wall
time, without pixi's ~4 s start-up per `pixi run`.

| Step | Wall time | Peak memory |
|:--|--:|--:|
| STAR index (chr I, SAindexNbases 7) | 0.2 s | 13 MB |
| Salmon index (124 transcripts) | 0.1 s | 17 MB |
| FastQC (2 files) | 4.5 s | 216 MB |
| fastp (pair) | 0.9 s | **1,118 MB** |
| STAR align (50,000 pairs) | 33.4 s | 219 MB |
| samtools sort / index | 0.2 / 0.0 s | 37 / 1 MB |
| Salmon quant | 0.2 s | 17 MB |
| minimap2 (138 HiFi reads) | 0.4 s | 122 MB |
| bcftools view (filter) | 0.0 s | 2 MB |
| MultiQC | 5.0 s | 199 MB |

Sanity checks: 2 FastQC reports; fastp 100,000 → 95,212 reads; STAR
50,000 input pairs, **81.79 % uniquely mapped**, 1.93 % multi-mapped,
8.04 % unmapped as too short; BAM index written; Salmon 124 rows in
`quant.sf`, **82.9 % mapped**, library type detected **ISR**
(stranded, read 1 reverse); bcftools kept 3 of 5 records; MultiQC
report built with FastQC, fastp, STAR, Salmon, and samtools sections.

**Finding that changes the plan:** the nf-core fixture's reads come
mostly from chromosome I, so mapping to chromosome I alone gives high
rates, not the low rates the Codex review predicted. STAR's 33 s
(2 threads) is the only step longer than a few seconds.


## Facts A: QC and trimming tools (checked 2026-11-30)

Sources: official sites, GitHub repos (via the GitHub API: repo metadata,
releases, tags, LICENSE, build files), and the Bioconda/anaconda.org API.
Release dates are GitHub release `published_at` (UTC) unless noted.
"GitHub API" = `https://api.github.com/repos/<owner>/<repo>[/releases|/tags|/license]`.

---

### FastQC

| Fact | Value | Source |
|---|---|---|
| What it does | Runs a set of QC checks on raw sequencing reads and writes a report flagging each check as pass, warn, or fail. | https://github.com/s-andrews/FastQC (README) |
| Input -> output | FASTQ (any variant), BAM, SAM -> HTML report (+ `_fastqc.zip` with data) | https://www.bioinformatics.babraham.ac.uk/projects/fastqc/ ("Import of data from BAM, SAM or FastQ files", "Export of results to an HTML based permanent report") |
| Current release | **v0.13.0, 2026-10-02** | https://github.com/s-andrews/FastQC/releases/tag/v0.13.0 |
| Language | Java (launcher script moved from Perl to **Python 3** in 0.13.0; needs Java >= 8) | GitHub API repo language; v0.13.0 release notes |
| License | GPL-3.0 (homepage: "GPL v3 or later") | https://github.com/s-andrews/FastQC/blob/master/LICENSE (GitHub API spdx GPL-3.0); homepage "Code Released: Yes, under GPL v3 or later" |
| Maintenance | Active (0.13.0 Oct 2026; repo pushed 2026-10-07). Homepage says "Code Maturity: Stable. Mature code". Note: the homepage changelog still ends at 0.12.x; 0.13.0 appears only on GitHub/Bioconda. | GitHub API; homepage |
| Docs | https://www.bioinformatics.babraham.ac.uk/projects/fastqc/ (Help pages under `/projects/fastqc/Help/`) | homepage |
| Repo | https://github.com/s-andrews/FastQC | |
| Paper DOI | **None stated.** Neither the README nor the homepage cites a paper. | README; homepage |
| Bioconda | `fastqc` (latest 0.13.0) | https://api.anaconda.org/package/bioconda/fastqc |

0.13.0 release notes, verbatim highlights: "the command line launch script moved
from perl to python3 so a python interpreter is now required to launch the
program"; "FastQC now requires java >= 8"; "The HTML reports now generate graphs
in SVG format by default"; "Autodetection of Phred encoding is now disabled and
all analysis defaults to Phred32. Analysis of legacy Phred64 files requires the
use of `--phred64`" ("Phred32" is their wording; presumably Phred+33 is meant);
"may not be a drop-in replacement for existing installations".

---

### fastp

| Fact | Value | Source |
|---|---|---|
| What it does | All-in-one FASTQ preprocessor: QC, adapter and quality trimming, filtering (and splitting/merging) in one pass. | GitHub repo description |
| Input -> output | FASTQ (SE/PE, gz) -> trimmed FASTQ + HTML and JSON reports | README (not re-quoted here; standard `-h/-j` outputs) |
| Current release | **v1.4.0, 2026-10-07** | https://github.com/OpenGene/fastp/releases |
| Language | C++ | GitHub API repo language |
| License | MIT | GitHub API license; Bioconda |
| Maintenance | Active (v1.3.6 Jun, v1.3.7 Sep, v1.4.0 Oct 2026). README: "maintained and sponsored by HaploX Biotechnology". | GitHub API; README |
| Docs | README is the documentation: https://github.com/OpenGene/fastp | |
| Repo | https://github.com/OpenGene/fastp | |
| Paper DOIs (README "citations") | Chen 2025, *iMeta*, "fastp 1.0…", **10.1002/imt2.70078** (the one README says to cite); Chen 2023 *iMeta* 10.1002/imt2.107; Chen et al. 2018 *Bioinformatics* 10.1093/bioinformatics/bty560 | README lines 16, 552-555 |
| Bioconda | `fastp` (1.4.0) | anaconda.org API |

Note: README line 553 links text "10.1002/imt2.107" to the 70078 URL (a typo on their side); line 16 is consistent: 10.1002/imt2.70078.

---

### MultiQC

| Fact | Value | Source |
|---|---|---|
| What it does | Collects the logs and reports of many bioinformatics tools across many samples into one interactive HTML report. | Repo description; docs overview |
| Input -> output | A folder (or files) containing outputs/logs of supported tools (e.g. `*_fastqc.zip`, fastp JSON, Cutadapt/Trim Galore reports, STAR logs) -> `multiqc_report.html` + `multiqc_data/` | https://docs.seqera.io/multiqc/getting_started/running_multiqc |
| Current release | **v1.35, 2026-05-13** (main branch is `1.36dev`) | GitHub releases; pyproject.toml |
| Language | Python (pyproject/setuptools). GitHub's repo language reads "JavaScript" because of report templates; the package is Python. | https://github.com/MultiQC/MultiQC/blob/main/pyproject.toml |
| License | GPL-3.0 (Bioconda: GPL-3.0-or-later) | GitHub API; anaconda.org |
| Maintenance | Active; developed under Seqera (repo pushed 2026-11-30). | GitHub API; README |
| Docs | **https://docs.seqera.io/multiqc** (confirmed; README: "Find documentation… at https://seqera.io/multiqc/"); tool list https://docs.seqera.io/multiqc/modules/ | README line 11, 27 |
| Repo | https://github.com/MultiQC/MultiQC | |
| Paper DOI | 10.1093/bioinformatics/btw354 | README DOI badge |
| Bioconda | `multiqc` (1.35) | anaconda.org API |

---

### SeqKit

| Fact | Value | Source |
|---|---|---|
| What it does | Toolkit of subcommands for FASTA/FASTQ manipulation (stats, subsetting, format conversion, searching, sorting, etc.). | Repo description ("A cross-platform and ultrafast toolkit for FASTA/Q file manipulation") |
| Input -> output | FASTA/FASTQ (plain or compressed) -> FASTA/FASTQ, or tables (e.g. `seqkit stats`) | Repo description / docs |
| Current release | **v2.14.0, 2026-09-24** | https://github.com/shenwei356/seqkit/releases |
| Language | Go | GitHub API |
| License | MIT | GitHub API; Bioconda |
| Maintenance | Active (repo pushed 2026-11-11). | GitHub API |
| Docs | https://bioinf.shenwei.me/seqkit | repo homepage field |
| Repo | https://github.com/shenwei356/seqkit | |
| Paper DOI | 10.1002/imt2.191 (Shen, Sipos, Zhao 2024, "SeqKit2…", *iMeta*) | README "Citation" |
| Bioconda | `seqkit` (2.14.0) | anaconda.org API |

---

### NanoPlot

| Fact | Value | Source |
|---|---|---|
| What it does | Makes plots and a summary statistics file (NanoStats) for long-read (Oxford Nanopore) data. | README |
| Input -> output | FASTQ/FASTA (gz/bz2), sorted BAM, `sequencing_summary.txt`, arrow files -> HTML report, plot images, `NanoStats.txt` | README (input list verbatim: "fastq files", "sorted bam files", "sequencing_summary.txt output table…", "fasta files", "arrow files") |
| Current release | **v1.48.0, 2026-09-05** | https://github.com/wdecoster/NanoPlot/releases |
| Language | Python (setup.py; deps biopython, pysam, pandas…). GitHub says "HTML" because of example reports. | https://github.com/wdecoster/NanoPlot/blob/master/setup.py |
| License | MIT | GitHub API; setup.py |
| Maintenance | Active (repo pushed 2026-11-10). | GitHub API |
| Docs | README: https://github.com/wdecoster/NanoPlot (web service http://nanoplot.bioinf.be) | README |
| Repo | https://github.com/wdecoster/NanoPlot | |
| Paper DOI | README links https://academic.oup.com/bioinformatics/article/39/5/btad311/7160911 -> DOI **10.1093/bioinformatics/btad311** (DOI derived from the article URL; README gives no DOI string; NOT independently verified) | README "CITATION" |
| Bioconda | `nanoplot` (1.48.0) | anaconda.org API |

---

### Cutadapt

| Fact | Value | Source |
|---|---|---|
| What it does | Finds and removes adapter sequences, primers and other unwanted sequence from reads; also quality-trims and filters. | Repo description ("Cutadapt removes adapter sequences from sequencing reads") |
| Input -> output | FASTQ/FASTA (SE/PE, compressed) -> trimmed FASTQ/FASTA + text report (stdout) / optional JSON report | docs (not re-quoted) |
| Current release | **v5.2, 2025-10-23** (tag + CHANGES.rst). GitHub "Releases" page is stale (last there: v4.0, 2022); use tags/CHANGES. Dev version notes "Dropped support for Python 3.10". | https://github.com/marcelm/cutadapt/blob/main/CHANGES.rst |
| Language | Python with Cython extensions | pyproject.toml ("Programming Language :: Cython", Cython build requirement) |
| License | MIT | GitHub API; pyproject.toml |
| Maintenance | Active (repo pushed 2026-11-09); last release 2025-10-23. | GitHub API |
| Docs | https://cutadapt.readthedocs.io | repo homepage field |
| Repo | https://github.com/marcelm/cutadapt | |
| Paper DOI | 10.14806/ej.17.1.200 (Martin 2011, EMBnet.journal) | README "please cite" |
| Bioconda | `cutadapt` (5.2) | anaconda.org API |

---

### Trim Galore

| Fact | Value | Source |
|---|---|---|
| What it does | Adapter and quality trimming of reads with automatic adapter detection, with special handling for RRBS (bisulfite) libraries. | README |
| Input -> output | FASTQ (SE/PE, gz) or unaligned BAM -> trimmed FASTQ (`*_trimmed.fq.gz`, `*_val_1/2.fq.gz`) + `*_trimming_report.txt` (+ JSON report; optional FastQC HTML/ZIP) | README; https://www.trimgalore.com/reference/migration/ |
| Current release | **v2.7.0, 2026-11-29** (v2.x line began with v2.1.0, 2026-05-04; last Perl release 0.6.11, 2026-02-24) | https://github.com/FelixKrueger/TrimGalore/releases |
| Language | **Rust** (Cargo.toml, edition 2024, rust-version 1.88). v0.6.x was Perl. | https://github.com/FelixKrueger/TrimGalore/blob/master/Cargo.toml |
| License | GPL-3.0 (Cargo.toml: GPL-3.0-only) | Cargo.toml; https://www.trimgalore.com/reference/credits/ |
| Maintenance | Very active (4 releases in Nov 2026). | GitHub releases |
| Docs | **https://www.trimgalore.com/** (new docs site) | README |
| Repo | https://github.com/FelixKrueger/TrimGalore | |
| Paper DOI | **No paper.** Credits page says cite the repository; Zenodo concept DOI 10.5281/zenodo.5127898 (v2.7.0: 10.5281/zenodo.24659883) | https://www.trimgalore.com/reference/credits/ |
| Bioconda | `trim-galore` (latest **2.7.0**; 0.6.x still available by pinning, e.g. 0.6.11) | anaconda.org API |

---

### Trimmomatic

| Fact | Value | Source |
|---|---|---|
| What it does | Java tool that trims adapters and low-quality bases from Illumina reads using a chain of user-chosen trimming steps. | README ("A Java-based processing and trimming tool for Illumina NGS sequencing data") |
| Input -> output | FASTQ (SE/PE, gz/bz2) -> trimmed FASTQ (PE: paired + unpaired files for each read) | README |
| Current release | **v0.41, 2026-07-03** (v0.40: 2025-08-20; v0.39: 2021-01-22) | https://github.com/usadellab/Trimmomatic/releases |
| Language | Java (Maven `pom.xml`). **v0.41 requires Java 25 or newer** ("Running v0.41 requires a Java 25 runtime or newer.") | v0.41 release notes; repo files |
| License | GPL-3.0 for software; Illumina adapter sequences excluded ("owned by and used with permission of Illumina"). GitHub shows NOASSERTION because of the prefix note. Bioconda: GPL-3.0-or-later | https://github.com/usadellab/Trimmomatic/blob/main/LICENSE; README "License Note" |
| Maintenance | **Revived and active**: development moved to github.com/usadellab/Trimmomatic; v0.40 (2025) and v0.41 (2026) after 4 years with no release. v0.41 adds a "Simplified Invocation Mode" (just give input files). | GitHub releases; README |
| Docs | README in repo; Bioconda homepage points to https://www.plabipd.de/trimmomatic_main.html (not checked) | README; anaconda.org |
| Repo | https://github.com/usadellab/Trimmomatic | |
| Paper DOIs | Original: Bolger, Lohse, Usadel 2014, 10.1093/bioinformatics/btu170. For v0.40+: Beier et al. 2026, "Trimmomatic: a decade of feature-rich, high-performance NGS read preprocessing", *Bioinformatics*, 10.1093/bioinformatics/btag331 (not independently verified) | README "Citation" |
| Bioconda | `trimmomatic` (0.41) | anaconda.org API |

---

### Special questions

#### 1. Trim Galore 2.x

- **Yes.** There is no "1.x": the Perl line ran up to **0.6.11** (2026-02-24);
  the Rust rewrite starts at **v2.1.0** (2026-05-04, after betas from
  2026-04-18) and is now at **v2.7.0** (2026-11-29).
- Credits page, verbatim: "For roughly a decade it shipped as a Perl wrapper
  around Cutadapt and was the de-facto standard for adapter trimming in many
  bisulfite sequencing pipelines. In 2026, Trim Galore was rewritten in Rust as
  a single static binary (v2.x). It keeps the v0.6.x command line and output
  filenames, and adds poly-G auto-detection, a generic poly-A trimmer, per-pair
  adapter detection, cleaner multi-adapter syntax, and a structured JSON
  report." Also: "Cutadapt. The adapter-trimming engine that the Perl Trim
  Galore wrapped. v2 has its own built-in adapter trimmer."
  (https://www.trimgalore.com/reference/credits/)
- README, verbatim: "**Trim Galore v2.x** is a single static binary with no
  external dependencies — no Java, Python, Cutadapt or FastQC install. …
  with optional FastQC reporting from a bundled library afterwards; input and
  output can be either FASTQ or unaligned BAM. Existing v0.6.x command lines and
  output filenames carry over, and CI checks the core flag paths byte-for-byte
  against Perl 0.6.11."
- Migration page table (https://www.trimgalore.com/reference/migration/):
  Architecture: v0.6.x "Wrapper around Cutadapt and pigz" vs v2 "Single process,
  single binary". Dependencies: v0.6.x "Perl, Python, Cutadapt, Java, igzip,
  pigz, external FastQC" vs v2 "None (FastQC bundled via fastqc-rust)".
- FastQC in v2 is the bundled `fastqc-rust` crate producing "FastQC
  0.13.0-compatible HTML + ZIP outputs" (README). New flag `--fastqc_raw`.
- Bioconda `trim-galore` latest = **2.7.0**; recipe summary: "Fast adapter and
  quality trimming for NGS data — Oxidized Edition (Rust)"
  (https://bioconda.github.io/recipes/trim-galore/README.html). Also on
  crates.io (`cargo install trim-galore`) and Homebrew.
- Behaviour changes to note: default `--compression` became 2 in v2.7.0
  (checksums of `.fq.gz` change); poly-G trimming is auto-detected and on by
  default (`--no_poly_g` to opt out).

#### 2. FastQC help pages, verbatim

Per Base Sequence Content
(https://www.bioinformatics.babraham.ac.uk/projects/fastqc/Help/3%20Analysis%20Modules/4%20Per%20Base%20Sequence%20Content.html):

> "It's worth noting that some types of library will always produce biased
> sequence composition, normally at the start of the read. Libraries produced
> by priming using random hexamers (including nearly all RNA-Seq libraries) and
> those which were fragmented using transposases inherit an intrinsic bias in
> the positions at which reads start. This bias does not concern an absolute
> sequence, but instead provides enrichement of a number of different K-mers at
> the 5' end of the reads. Whilst this is a true technical bias, it isn't
> something which can be corrected by trimming and in most cases doesn't seem
> to adversely affect the downstream analysis. It will however produce a
> warning or error in this module."

Under "Common reasons for warnings":

> "Biased fragmentation: Any library which is generated based on the ligation
> of random hexamers or through tagmentation should theoretically have good
> diversity through the sequence, but experience has shown that these
> libraries always have a selection bias in around the first 12bp of each run.
> This is due to a biased selection of random primers, but doesn't represent
> any individually biased sequences. Nearly all RNA-Seq libraries will fail
> this module because of this bias, but this is not a problem which can be
> fixed by processing, and it doesn't seem to adversely affect the ablity to
> measure expression."

(Spelling "enrichement", "ablity" is theirs.) Thresholds: warn if A–T or G–C
difference > 10% at any position; fail if > 20%.

Duplicate Sequences
(https://www.bioinformatics.babraham.ac.uk/projects/fastqc/Help/3%20Analysis%20Modules/8%20Duplicate%20Sequences.html):

> "In RNA-Seq libraries sequences from different transcripts will be present
> at wildly different levels in the starting population. In order to be able
> to observe lowly expressed transcripts it is therefore common to greatly
> over-sequence high expressed transcripts, and this will potentially create
> large set of duplicates. This will result in high overall duplication in
> this test, and will often produce peaks in the higher duplication bins. This
> duplication will come from physically connected regions, and an examination
> of the distribution of duplicates in a specific genomic region will allow
> the distinction between over-sequencing and general technical duplication,
> but these distinctions are not possible from raw fastq files."

Also useful from that page: "From a sequence level there is no way to
distinguish between these two types and both will be reported as duplicates
here." Thresholds: warn if non-unique sequences > 20% of total; fail > 50%.
Only sequences first seen in the first 100,000 are tracked; reads over 75 bp
are truncated to 50 bp for this analysis.

Caveat: these help pages are not versioned; they may predate 0.13.0.

#### 3. FastQC paper and license

- **No paper DOI** is given by the project (README and homepage cite none).
  Cite as software (Andrews, FastQC, URL). Not checked: whether a Zenodo DOI
  exists (the repo has no CITATION file in its root listing).
- License: **GPL-3.0** (repo LICENSE, GitHub spdx `GPL-3.0`); homepage says
  "GPL v3 or later"; Bioconda "GPL >=3". Repo also ships `LICENSE_JHDF5.txt`
  for a bundled library.

#### 4. MultiQC

- Docs: **https://docs.seqera.io/multiqc** (confirmed; README links it).
- Inputs, verbatim from docs overview: "MultiQC is a reporting tool that parses
  results and statistics from bioinformatics tool outputs, such as log files
  and console outputs." Running page: "just go to your analysis directory and
  run `multiqc`, followed by a list of directories to search … `multiqc .` …
  MultiQC will scan the specified directories and produce a report based on
  details found in any log files that it recognises." Files can also be given
  directly (e.g. `multiqc data/*_fastqc.zip`); `-x/--ignore` skips paths.
- Supported tools list: https://docs.seqera.io/multiqc/modules/ ; "Custom
  Content" for own scripts.

### Could not verify / gaps

- NanoPlot DOI string (derived from the article URL, not stated as a DOI).
- Trimmomatic 2026 paper DOI 10.1093/bioinformatics/btag331 (README only; not
  resolved).
- fastp/Cutadapt exact output list not quoted from docs here (standard
  knowledge; check docs before printing specifics).
- Trimmomatic plabipd.de homepage not checked.
- FastQC help pages may not reflect 0.13.0 changes.

## Facts B: aligners and RNA-seq assemblers (checked 2026-11-30)

Sources were fetched on 2026-11-30 with `curl`: GitHub REST API (releases, tags, languages,
repo metadata), raw files from each repo's default branch, project web pages, and the
Bioconda channel API (`api.anaconda.org/package/bioconda/<name>`). "Language" comes from
the GitHub language breakdown plus the source file extensions. Release dates are GitHub
`published_at` in UTC. Anything I did not verify is marked **UNVERIFIED** or "not stated".

Shorthand used in the source column:
- `REL(x)` = `https://github.com/<repo>/releases` (and `api.github.com/repos/<repo>/releases`)
- `BC(x)` = `https://anaconda.org/bioconda/<x>` (checked via `https://api.anaconda.org/package/bioconda/<x>`)

---

### 1. BWA (`bwa mem`)

| Fact | Value | Source |
|---|---|---|
| What it does | Aligns DNA sequencing reads to a reference genome using a Burrows-Wheeler index; `bwa mem` is the algorithm the README "generally recommended" for reads of about 70 bp or longer. | https://github.com/lh3/bwa/blob/master/README.md |
| Input → output | `bwa index ref.fa` builds the index; `bwa mem ref.fa read1.fq read2.fq > aln.sam` takes FASTA/FASTQ (gzip OK) and writes **SAM** | README "Getting started" + FAQ 1 |
| Current release | **v0.7.19**, 2025-03-22 (`PACKAGE_VERSION "0.7.19-r1273"` in `main.c`) | https://github.com/lh3/bwa/releases ; https://github.com/lh3/bwa/blob/master/main.c |
| Language | C | GitHub languages API (C 559 kB, the rest small) |
| License | GPL-3.0 (`COPYING`) | https://github.com/lh3/bwa/blob/master/COPYING |
| Maintenance | **The README now has a note (see quote below).** Last repo commit 2026-08-07 ("recommend bwa-mem3"). | README lines 6-9 |
| Docs | http://bio-bwa.sourceforge.net/bwa.shtml (man page, linked from README) | README link [4] |
| Repo | https://github.com/lh3/bwa | |
| Paper | BWA-MEM: Li H. (2013) arXiv:1303.3997 (preprint; README says "I do not have plan to submit it to a peer-reviewed journal"). BWA-backtrack: Li & Durbin 2009, PMID 19451168 → DOI 10.1093/bioinformatics/btp324. BWA-SW: Li & Durbin 2010, PMID 20080505 → DOI 10.1093/bioinformatics/btp698. | README "Citing BWA"; DOIs from PubMed esummary (README gives PMIDs only) |
| Bioconda | `bwa` (latest 0.7.19) | BC(bwa) |

README note, verbatim:

> BWA-MEM has been replaced by [minimap2] for long reads
> and will be replaced by [minibwa] for short reads.
> If you still prefer the exact legacy output of BWA-MEM, try [BWA-MEM2] or the compatibility mode of [BWA-MEM3].

(minibwa: https://github.com/lh3/minibwa, description "Successor of bwa-mem for short-read
alignment", created 2025-10-13, releases v0.6 2026-07-30 and v0.7 2026-08-06. BWA-MEM3:
https://github.com/fg-labs/bwa-mem3, not checked further.)

---

### 2. bwa-mem2

| Fact | Value | Source |
|---|---|---|
| What it does | A faster re-implementation of `bwa mem`; README: "It produces alignment identical to bwa and is ~1.3-3.1x faster depending on the use-case, dataset and the running machine." | https://github.com/bwa-mem2/bwa-mem2/blob/master/README.md |
| Input → output | Same as `bwa mem`: FASTA reference → `bwa-mem2 index`; FASTQ reads → **SAM**. "The usage is exactly same as the original BWA MEM tool." | README |
| Index memory | "Indexing the reference sequence (Requires 28N GB memory where N is the size of the reference sequence)"; human index "~10GB" on disk and in memory (after the 2020 change). | README lines 8, 70 |
| Current release | **v2.3**, 2025-06-30 (previous v2.2.1, 2021-03-17) | https://github.com/bwa-mem2/bwa-mem2/releases |
| Language | C++ (some C) | GitHub languages API |
| License | MIT (`LICENSE`: "The MIT License … Copyright (C) 2019 Intel Corporation, Heng Li") | https://github.com/bwa-mem2/bwa-mem2/blob/master/LICENSE |
| Maintenance | No deprecation statement. Last release 2025-06-30; last push 2025-10-15. | REL |
| Docs | README only (no separate docs site found) | |
| Repo | https://github.com/bwa-mem2/bwa-mem2 | |
| Paper | Vasimuddin Md, Misra S, Li H, Aluru S. IPDPS 2019. DOI 10.1109/IPDPS.2019.00041 | README "Citation" |
| Bioconda | `bwa-mem2` (latest 2.3) | BC(bwa-mem2) |

---

### 3. Bowtie2

| Fact | Value | Source |
|---|---|---|
| What it does | Aligns short DNA reads to a reference with an FM index (gapped, local or end-to-end). | https://github.com/BenLangmead/bowtie2/blob/master/README.md |
| Input → output | `bowtie2-build ref.fa prefix` → index files; FASTQ/FASTA reads → **SAM** ("set of alignments in SAM format") | README line 45 |
| Current release | **v2.5.5**, 2026-02-17 (notes dated "Feb 16, 2026") | https://github.com/BenLangmead/bowtie2/releases |
| Language | C++ | GitHub languages API |
| License | GPL-3.0 (`LICENSE`) | https://github.com/BenLangmead/bowtie2/blob/master/LICENSE |
| Maintenance | Active; no deprecation statement. Last push 2026-11-28. | repo API |
| Docs | http://bowtie-bio.sourceforge.net/bowtie2/manual.shtml | README link |
| Repo | https://github.com/BenLangmead/bowtie2 | |
| Paper | Langmead & Salzberg 2012, *Nature Methods* 9:357-359 (README links nature.com URL `nmeth.1923`; DOI 10.1038/nmeth.1923 inferred from that URL, **not written as a DOI in README**). Also Langmead et al. 2018, DOI 10.1093/bioinformatics/bty648. | README "Publications" |
| Bioconda | `bowtie2` (latest 2.5.5) | BC(bowtie2) |

---

### 4. Bowtie (1)

| Fact | Value | Source |
|---|---|---|
| What it does | Ultrafast, memory-efficient short read aligner (ungapped; aimed at short reads such as 35 bp). | http://bowtie-bio.sourceforge.net/index.shtml |
| Input → output | `bowtie-build` → index; FASTQ/FASTA reads → Bowtie's own tab-delimited "default bowtie output", or **SAM with `-S/--sam`**. "bowtie does not write BAM files directly." | http://bowtie-bio.sourceforge.net/manual.shtml |
| Current release | **v1.3.1**, 2021-09-14 (NEWS: "Version 1.3.1 - Sep 13, 2021"). No release since. | https://github.com/BenLangmead/bowtie/releases ; https://github.com/BenLangmead/bowtie/blob/master/NEWS |
| Language | C++ | GitHub languages API |
| License | Artistic License 2.0 (`LICENSE`) | https://github.com/BenLangmead/bowtie/blob/master/LICENSE |
| Maintenance | No deprecation statement found. Last release 2021-09-14; last push 2022-05-11. | repo API |
| Docs | http://bowtie-bio.sourceforge.net/manual.shtml | |
| Repo | https://github.com/BenLangmead/bowtie | |
| Paper | Langmead B, Trapnell C, Pop M, Salzberg SL. Genome Biol 10:R25 (DOI 10.1186/gb-2009-10-3-r25, from the Bowtie2 README link). | bowtie-bio home page "Please cite" |
| Bioconda | `bowtie` (latest 1.3.1) | BC(bowtie) |

---

### 5. minimap2

| Fact | Value | Source |
|---|---|---|
| What it does | "A versatile sequence alignment program that aligns DNA or mRNA sequences against a large reference database." | https://github.com/lh3/minimap2/blob/master/README.md |
| Input → output | FASTA/FASTQ reference (or prebuilt `.mmi` index) + FASTA/FASTQ queries. **Default output is PAF** (approximate, no CIGAR); `-c` adds CIGAR to PAF; **`-a` outputs SAM**. | README "General usage" |
| Presets (`-x`) | `sr` = short genomic reads (man: "Short-read alignment without splicing"); `splice` = spliced long reads; `splice:hq` = PacBio Iso-seq/Kinnex; `splice:sr` = short-read RNA-seq (added v2.29); `map-ont` = Nanopore genomic (also the default); `map-hifi` = PacBio HiFi (v2.19+); `map-pb` = PacBio CLR; `lr:hq` = Nanopore Q20 (v2.27+); `asm5` etc. = assembly; `ava-pb`/`ava-ont` = read overlaps | README "Getting started" + "Use cases"; https://github.com/lh3/minimap2/blob/master/minimap2.1 |
| Current release | **v2.31**, 2026-05-19 (`MM_VERSION "2.31-r1302"`) | https://github.com/lh3/minimap2/releases ; minimap.h |
| Language | C | GitHub languages API |
| License | MIT (`LICENSE.txt`) | https://github.com/lh3/minimap2/blob/master/LICENSE.txt |
| Maintenance | Active; last push 2026-11-29. | repo API |
| Docs | README + man page (https://lh3.github.io/minimap2/minimap2.html, **URL not re-fetched**) | |
| Repo | https://github.com/lh3/minimap2 | |
| Paper | Li H. (2018) Bioinformatics, DOI 10.1093/bioinformatics/bty191; second paper DOI 10.1093/bioinformatics/btab705 | README link refs `[doi]`, `[doi2]` |
| Bioconda | `minimap2` (latest 2.31) | BC(minimap2) |

---

### 6. STAR

| Fact | Value | Source |
|---|---|---|
| What it does | Spliced Transcripts Alignment to a Reference: aligns RNA-seq reads to a genome, detecting splice junctions. | https://github.com/alexdobin/STAR/blob/master/README.md |
| Input → output | `--runMode genomeGenerate` with FASTA genome (+ optional GTF) → genome directory; FASTQ reads → `Aligned.out.sam` (or `Aligned.sortedByCoord.out.bam` with `--outSAMtype BAM SortedByCoordinate`), `SJ.out.tab` (splice junctions), `Log.final.out`; `ReadsPerGene.out.tab` with `--quantMode GeneCounts` | doc/STARmanual.pdf §2, §5 |
| Current release | **2.7.11b**, 2024-01-26 (manual dated "January 25, 2024"). Last commit 2024-01-25. | https://github.com/alexdobin/STAR/releases |
| Language | C++ (`source/` = 159 `.cpp` files; GitHub reports "C" first because of bundled htslib) | https://github.com/alexdobin/STAR/tree/master/source |
| License | MIT (`LICENSE`: "MIT License, Copyright (c) 2019 Alexander Dobin") | https://github.com/alexdobin/STAR/blob/master/LICENSE |
| Maintenance | No deprecation statement. Last release 2024-01-26; last push 2025-03-18. | repo API |
| Docs | https://github.com/alexdobin/STAR/blob/master/doc/STARmanual.pdf | README "MANUAL" |
| Repo | https://github.com/alexdobin/STAR | |
| Paper | README cites PMID 23104886 (no DOI); PubMed gives DOI 10.1093/bioinformatics/bts635 (Dobin et al. 2013, "STAR: ultrafast universal RNA-seq aligner") | README; PubMed esummary |
| Bioconda | `star` (latest 2.7.11b). **Note:** Bioconda lists the license as "GPLv3", but the repo `LICENSE` is MIT. | BC(star) |

---

### 7. HISAT2

| Fact | Value | Source |
|---|---|---|
| What it does | "A fast and sensitive alignment program for mapping next-generation sequencing reads (both DNA and RNA) to a population of human genomes as well as to a single reference genome" (graph FM index). | https://daehwankimlab.github.io/hisat2/ |
| Input → output | `hisat2-build genome.fa genome` → `.ht2` index files (`.ht2l` for large); FASTQ/FASTA reads → **SAM** | https://github.com/DaehwanKimLab/hisat2/blob/master/README.md |
| RAM | README: "requires a 64-bit computer running either Linux or Mac OS X and at least 8 GB of RAM"; "memory footprint … 6.7 GB" (human + SNPs index) | Index building, MANUAL.markdown (checked 2026-12-06): "If you use --snp, --ss, and/or --exon, hisat2-build will need about 200GB RAM for the human genome size as index building involves a graph construction. Otherwise, you will be able to build an index on your desktop with 8GB RAM." | README; MANUAL.markdown |
| Current release | **v2.2.3**, 2026-07-31 (ARM build support). Previous **v2.2.2**, 2026-01-27 ("Contains various updates across these years. Mainly motivated by the --temp-directory option need to be used by nf-core."). Before that v2.2.1, 2020-07-24. | https://github.com/DaehwanKimLab/hisat2/releases |
| Language | C++ | GitHub languages API |
| License | GPL-3.0 (`LICENSE`) | https://github.com/DaehwanKimLab/hisat2/blob/master/LICENSE |
| Maintenance | No deprecation statement. **The maintainer site's news stops at "HISAT 2.2.1 release 7/24/2020"; it does not mention 2.2.2 or 2.2.3.** | daehwankimlab.github.io/hisat2 |
| Docs | https://daehwankimlab.github.io/hisat2/ (manual at `/manual/`, **subpage not fetched**) | |
| Repo | https://github.com/DaehwanKimLab/hisat2 | |
| Paper | Kim D et al. 2019, *Nature Biotechnology*, DOI 10.1038/s41587-019-0201-4 (also HISAT 2015 DOI 10.1038/nmeth.3317; protocol 10.1038/nprot.2016.095) | site links |
| Bioconda | `hisat2` (latest 2.2.3) | BC(hisat2) |

---

### 8. TopHat / TopHat2

| Fact | Value | Source |
|---|---|---|
| What it does | "A fast splice junction mapper for RNA-Seq reads. It aligns RNA-Seq reads to mammalian-sized genomes using … Bowtie, and then analyzes the mapping results to identify splice junctions between exons." | https://ccb.jhu.edu/software/tophat/index.shtml |
| Input → output | Bowtie/Bowtie2 index + FASTQ reads → `accepted_hits.bam` (alignments), `junctions.bed` | https://ccb.jhu.edu/software/tophat/manual.shtml |
| Current release | Project page: **2.1.1, 2/23/2016**. GitHub has a later tag **v2.1.2** (annotated "release 2.1.2", 2018-05-24) with no GitHub release and no mention on the project page. Bioconda ships 2.1.2. | project page; https://github.com/infphilo/tophat/tags |
| Language | C++ programs driven by a Python script (`src/tophat.py`, `#!/usr/bin/env python`; Python 2 era, **version not verified**) | GitHub languages API; src/tophat.py |
| License | Boost Software License 1.0 (`LICENSE`) | https://github.com/infphilo/tophat/blob/master/LICENSE |
| Maintenance | **Superseded by HISAT2** (quote in Special questions §3). Last push 2018-05-24. | project page |
| Docs | https://ccb.jhu.edu/software/tophat/manual.shtml | |
| Repo | https://github.com/infphilo/tophat | |
| Paper | TopHat: Trapnell, Pachter, Salzberg 2009, doi:10.1093/bioinformatics/btp120 (DOI printed on page). TopHat2: Kim et al. 2013, Genome Biology 14:R36 (page links genomebiology.com/2013/14/4/R36; DOI 10.1186/gb-2013-14-4-r36 **inferred, not printed**). | project page "Publications" |
| Bioconda | `tophat` (latest 2.1.2) | BC(tophat) |

---

### 9. Cufflinks

| Fact | Value | Source |
|---|---|---|
| What it does | "Cufflinks assembles transcripts, estimates their abundances, and tests for differential expression and regulation in RNA-Seq samples." | https://cole-trapnell-lab.github.io/cufflinks/ |
| Input → output | Coordinate-sorted SAM/BAM of RNA-seq alignments → `transcripts.gtf` (assembly), `isoforms.fpkm_tracking`, `genes.fpkm_tracking`; Cuffdiff for differential expression | https://cole-trapnell-lab.github.io/cufflinks/cufflinks/ |
| Current release | **2.2.1**, released May 05, 2014 (site news). GitHub tag v2.2.1 (commit 2014-05-06), no GitHub release. | project page; https://github.com/cole-trapnell-lab/cufflinks/tags |
| Language | C++ | GitHub languages API |
| License | Boost Software License 1.0 (`LICENSE`); site: "provided under the OSI-approved Boost License" | https://github.com/cole-trapnell-lab/cufflinks/blob/master/LICENSE |
| Maintenance | **The project page has no deprecated/superseded statement** and names no replacement. It says "The project is now maintained by Cole Trapnell's lab at the University of Washington." Last news item: "Cufflinks has moved to GitHub December 10, 2014". Last repo push 2020-03-31. README warns it "currently can only be built with Boost version 1.55 or lower". | project page; README.md |
| Docs | https://cole-trapnell-lab.github.io/cufflinks/ | |
| Repo | https://github.com/cole-trapnell-lab/cufflinks | |
| Paper | Trapnell et al. 2010, DOI 10.1038/nbt.1621; Cuffdiff 2: DOI 10.1038/nbt.2450; protocol: Nature Protocols 7(3) (nprot.2012.016) | https://cole-trapnell-lab.github.io/cufflinks/papers/ |
| Bioconda | `cufflinks` (latest 2.2.1) | BC(cufflinks) |

---

### 10. StringTie

| Fact | Value | Source |
|---|---|---|
| What it does | "A fast and highly efficient assembler of RNA-Seq alignments into potential transcripts", which also quantifies them; works with short and long reads (`-L`, `--mix`). | https://ccb.jhu.edu/software/stringtie/ |
| Input → output | Coordinate-sorted **SAM/BAM/CRAM** of spliced alignments (optional `-G` reference GTF/GFF) → **GTF** of assembled transcripts (`-o`); `-e` for expression estimation; `--merge` to merge GTFs | https://github.com/gpertea/stringtie/blob/master/README.md |
| Current release | **v3.0.3**, 2025-11-13 (site news "11/13/2025 - v3.0.3 release"). The master branch source already says `VERSION "3.0.4"` (unreleased). | https://github.com/gpertea/stringtie/releases ; site |
| Language | C++ | GitHub languages API |
| License | MIT (`LICENSE`, Copyright 2019 Mihaela Pertea, Geo Pertea) | https://github.com/gpertea/stringtie/blob/master/LICENSE |
| Maintenance | Active; last push 2026-11-23. | repo API |
| Docs | https://ccb.jhu.edu/software/stringtie/ (manual tab) | README |
| Repo | https://github.com/gpertea/stringtie | |
| Paper | Original: Pertea et al. 2015 *Nat Biotechnol* (site links nature.com `nbt.3122`; DOI 10.1038/nbt.3122 **inferred from URL**). StringTie2: DOI 10.1186/s13059-019-1910-1. **New: StringTie3, Shinder et al. 2026, *Nature Methods*, DOI 10.1038/s41592-026-03080-3** (listed first in the README). Hybrid mode: 10.1371/journal.pcbi.1009730. | site; README "Publications" |
| Bioconda | `stringtie` (latest 3.0.3) | BC(stringtie) |

---

### Special questions (verbatim quotes)

#### 1. STAR: `--genomeSAindexNbases` and RAM

Manual (doc/STARmanual.pdf, "STAR manual 2.7.11b", January 25, 2024), §2.2.5 "Very small genome.":

> For small genomes, the parameter --genomeSAindexNbases must to be scaled down, with a typical
> value of min(14, log2(GenomeLength)/2 - 1). For example, for 1 megaBase genome, this is equal
> to 9, for 100 kiloBase genome, this is equal to 7.

(Sic: "must to be".) The option reference in the same manual and in `source/parametersDefault`:

> genomeSAindexNbases 14
> int: length (bases) of the SA pre-indexing string. Typically between 10 and 15. Longer strings will use much more memory, but allow faster searches. For small genomes, the parameter --genomeSAindexNbases must be scaled down to min(14, log2(GenomeLength)/2 - 1).

Source: https://github.com/alexdobin/STAR/blob/master/doc/STARmanual.pdf ;
https://github.com/alexdobin/STAR/blob/master/source/parametersDefault

(Worked example for the book's yeast genome, ~12 Mb: log2(12e6)/2 - 1 ≈ 10.8, so 10 or 11.
My arithmetic, not STAR's text.)

**RAM.** The manual has no single "you need X GB to index a human genome" sentence. What
the official sources say:

- README "LIMITATIONS" (https://github.com/alexdobin/STAR/blob/master/README.md):
  > This release was tested with the default parameters for human and mouse genomes.
  > Mammal genomes require at least 16GB of RAM, ideally 32GB.
- `source/parametersDefault`: `limitGenomeGenerateRAM 31000000000` — "int>0: maximum available RAM (bytes) for genome generation" (default ≈ 31 GB).
- Manual, shared-memory section: "N max > GenomeIndexSize = Genome + SA + SAindex ( 31000000000 for human genome)" and "This will increase the allowed shared memory blocks to 31GB, enough for human or mouse genome."
- Manual §2.1 (disk, not RAM): "The file system needs to have at least 100GB of disk space available for a typical mammalian genome."

#### 2. Bowtie 1 releases

No recent releases. Latest: **v1.3.1, published 2021-09-14** on GitHub (NEWS: "Version 1.3.1 - Sep 13, 2021"; site: "Latest Release Bowtie 1.3.1 09/13/21"). Before it: v1.3.0 (2020-07-23), v1.2.3 (2019-07-06). Last push to the repo 2022-05-11. No deprecation notice.
Sources: https://github.com/BenLangmead/bowtie/releases ; http://bowtie-bio.sourceforge.net/index.shtml

#### 3. TopHat and Cufflinks status

**TopHat** (https://ccb.jhu.edu/software/tophat/index.shtml, under "TopHat 2.1.1 release 2/23/2016"):

> Please note that TopHat has entered a low maintenance, low support stage as it is now largely superseded by HISAT2 which provides the same core functionality (i.e. spliced alignment of RNA-Seq reads), in a more accurate and much more efficient way.

**Cufflinks** (https://cole-trapnell-lab.github.io/cufflinks/ and repo README.md): **no
status statement and no recommended replacement.** I searched the page and README for
"deprecat", "no longer", "supersed", "StringTie", "HISAT": no hits. The only status text:

> The project is now maintained by Cole Trapnell's lab at the University of Washington.

Last news item: "Cufflinks has moved to GitHub December 10, 2014"; last release 2.2.1 (May 05, 2014).
So any statement that Cufflinks is superseded by StringTie must come from elsewhere (e.g. the
StringTie paper), not from the Cufflinks project. The StringTie page only says its output
"can be processed by specialized software like Ballgown, Cuffdiff or other programs (DESeq2, edgeR, etc.)".

#### 4. minimap2 and short genomic reads (`-ax sr`)

The README lists short reads as a supported use case and gives commands, but **does not
recommend minimap2 over BWA-MEM for short reads**, and has no caveat on `sr` accuracy beyond
the general claim. Verbatim (README intro):

> Typical use cases include: … (4) aligning Illumina single- or paired-end reads; …

> For >100bp Illumina short reads, minimap2 is three times as fast as BWA-MEM and Bowtie2, and as accurate on simulated data. Detailed evaluations are available from the minimap2 paper or the preprint.

Usage section "Map short genomic reads":

> minimap2 -ax sr ref.fa read1.fq read2.fq > aln.sam     # paired-end alignment

Man page: "sr  Short-read alignment without splicing".
Source: https://github.com/lh3/minimap2/blob/master/README.md ; minimap2.1.

Related: the **BWA** README (same author) now says BWA-MEM "will be replaced by minibwa for
short reads", not by minimap2 (quote in §1 above).

#### 5. HISAT2 current release and site

- GitHub: **v2.2.3, 2026-07-31**; v2.2.2, 2026-01-27; v2.2.1, 2020-07-24.
  https://github.com/DaehwanKimLab/hisat2/releases
- Maintainer site https://daehwankimlab.github.io/hisat2/ is live, but its newest news item is
  "HISAT 2.2.1 release 7/24/2020" (newer items are about HISAT-3N, 2020-2021). The site
  does not list 2.2.2 or 2.2.3.
- README contact: Daehwan Kim and Chanhee Park.
- Bioconda `hisat2` = 2.2.3.

---

### Unverified / not checked

- minimap2 HTML man page URL (lh3.github.io/minimap2) not fetched.
- HISAT2 and StringTie manual subpages not fetched; formats taken from READMEs.
- DOIs marked "inferred" (Bowtie2 nmeth.1923, TopHat2 gb-2013-14-4-r36, StringTie nbt.3122) come from the publisher URL the project links, not a DOI the project prints.
- TopHat's Python version (2 vs 3) not verified.
- BWA-MEM3 (fg-labs) not examined.

## Facts C: quantifiers and utilities (checked 2026-11-30)

Method: GitHub API (`gh api repos/.../releases`, `/contents/...`), project
websites, PyPI JSON, the anaconda.org API for Bioconda (`api.anaconda.org/package/bioconda/<pkg>`),
Bioconda recipe `meta.yaml` files, and `scite verify_papers` for every DOI
(all 11 DOIs verified as existing and matching the paper title).
"GH release" dates are GitHub `published_at` (UTC).
Raw downloads kept in `scratchpad/src/`.

Legend: **[unverified]** = not confirmed from an official source; "not stated" = the source does not say.

---

### Salmon

| Fact | Value | Source |
|---|---|---|
| What it does | Transcript-level quantification from RNA-seq reads (or from a transcriptome / genome BAM), "pairs a fast mapping stage — *selective alignment*, or alignment-free *sketch* mode (`--sketch`) — with a massively-parallel statistical model (EM/VBEM over equivalence classes)" | https://github.com/COMBINE-lab/salmon/blob/master/README.md |
| Input → output | `salmon index`: transcript FASTA (+ decoys) → index directory. `salmon quant`: FASTQ (or name-grouped transcriptome SAM/BAM with `-a`; genome BAM + GTF with `-a … --annotation`) → `quant.sf` (TSV), `quant.genes.sf` with `-g`, `aux_info/`, `cmd_info.json`, `lib_format_counts.json` | README; https://combine-lab.github.io/salmon/ (source: repo `website/src/content/docs/reference/cli.mdx`, `guides/genome-projection.mdx`) |
| Current release | **v2.12.0, 2026-11-19** (2.x series began with v2.0.0 on 2026-06-13; last C++ = v1.12.0 2026-06-12, plus v1.12.1 2026-06-23) | https://github.com/COMBINE-lab/salmon/releases |
| Language | **Rust** (2.x): repo root has `Cargo.toml`, `Cargo.lock`, `crates/`; Bioconda recipe builds with `compiler('rust')`. C++ ≤ 1.12.x (on `cpp` branch) | repo tree; https://github.com/bioconda/bioconda-recipes/blob/master/recipes/salmon/meta.yaml |
| License | **BSD-3-Clause** (LICENSE: "BSD 3-Clause License, Copyright (c) 2026, COMBINE lab"). Release notes: "Now BSD-3-Clause licensed (was GPL-3.0)." | https://github.com/COMBINE-lab/salmon/blob/master/LICENSE; v2.0.0 release notes |
| Maintenance | Very active: 20+ releases between June and Nov 2026 | releases page |
| Docs | https://combine-lab.github.io/salmon (new Astro site). Old https://salmon.readthedocs.io still resolves (HTTP 200) and is what nf-core/rnaseq docs still link; it describes C++ salmon **[content not checked]** | README "Documentation" |
| Repo | https://github.com/COMBINE-lab/salmon | |
| Paper DOI (as cited by project) | 10.1038/nmeth.4197 (README DOI badge) | README |
| Bioconda | `salmon` = **2.12.0**, platforms linux-64, linux-aarch64, osx-64, osx-arm64 (first upload 2026-11-19). C++ versions 1.10.3, 1.11.4, 1.12.0, 1.12.1 also in `salmon` on all four platforms (`recipes/salmon/1.12` subrecipe, PR #66337 merged 2026-06-15) | https://api.anaconda.org/package/bioconda/salmon ; https://bioconda.github.io/recipes/salmon/README.html |

Surprise: README says the final C++ release "remains installable as the `salmon-cpp` conda package", but **no `salmon-cpp` package exists** on bioconda or conda-forge (anaconda.org 404); the Bioconda PR adding `salmon-cpp` (#66284) was closed unmerged. Pin `salmon=1.12` instead.

### kallisto

| Fact | Value | Source |
|---|---|---|
| What it does | "a program for quantifying abundances of transcripts from RNA-Seq data … based on the novel idea of _pseudoalignment_ for rapidly determining the compatibility of reads with targets, without the need for alignment" | https://github.com/pachterlab/kallisto/blob/master/README.md |
| Input → output | `kallisto index`: transcript FASTA → index; `kallisto quant`: FASTQ → `abundance.tsv`, `abundance.h5`, `run_info.json` (`abundance.tsv` and `abundance.h5` confirmed 2026-12-07 in the manual, pachterlab.github.io/kallisto/manual, and `src/main.cpp`; `run_info.json` not re-checked); `kallisto bus`: FASTQ → BUS file (single-cell/bulk) | README; `src/main.cpp` usage at v0.52.0 |
| Current release | **v0.52.0, 2026-02-25** ("Genomebam and pseudobam are back") | https://github.com/pachterlab/kallisto/releases |
| Language | **C++** (own `src/` = 16 .cpp, 19 .h, 5 .hpp; CMake with `CMAKE_CXX_STANDARD 17`). GitHub labels repo "C" only because vendored htslib/zlib-ng in `ext/` | CMakeLists.txt; repo languages API |
| License | BSD-2-Clause (`license.txt`) | https://github.com/pachterlab/kallisto/blob/master/license.txt |
| Maintenance | Active; last release 2026-02-25, pushes Nov 2026 | releases page |
| Docs | https://pachterlab.github.io/kallisto/manual.html | README |
| Repo | https://github.com/pachterlab/kallisto | |
| Paper DOI | 10.1038/nbt.3519 (README links nature.com/nbt/journal/v34/n5/abs/nbt.3519) | README |
| Bioconda | `kallisto` 0.52.0; linux-64, linux-aarch64, osx-64, osx-arm64 | anaconda.org API |

Pseudobam: v0.50.0 (2023-06-27) introduced a new, incompatible index; pseudobam was missing after that. v0.52.0 release notes: "This release has brings features from previous versions of kallisto that were missing when the new index structure was created … pseudobam creation, recording pseudoalignment on a transcript/target level to bam files; genomebam creation, same as above, but projected to genome coordinates; fusion, generating output necessary for working with pizzly". `kallisto quant` usage in v0.52.0 `src/main.cpp`: `--pseudobam  Save pseudoalignments to transcriptome to BAM file`; `--genomebam  Project pseudoalignments to genome sorted BAM file`. **So yes, current kallisto outputs BAM again (opt-in).**

### featureCounts (Subread package)

| Fact | Value | Source |
|---|---|---|
| What it does | "a highly efficient general-purpose read summarization program that counts mapped reads for genomic features such as genes, exons, promoter, gene bodies, genomic bins and chromosomal locations" | https://subread.sourceforge.net/featureCounts.html |
| Input → output | "takes as input SAM/BAM files and an annotation file" (GTF or SAF) → table of counts per feature/meta-feature + `.summary` stat file | same |
| Current release | **Subread 2.1.1, 17 April 2025** ("Added support to SAF annotations for reporting of junctions in featureCounts") | https://subread.sourceforge.net/ (changelog); https://sourceforge.net/projects/subread/files/ |
| Language | C **[from GitHub mirror ShiLab-Bioinformatics/subread language stats; that repo is not linked from the official site and its last release tag is 2.0.2 (2021)]** | https://github.com/ShiLab-Bioinformatics/subread |
| License | GPLv3 (SourceForge project page: "GNU General Public License version 3.0 (GPLv3)"; Bioconda: GPL-3.0-only) | https://sourceforge.net/projects/subread/ |
| Maintenance | Last release 2025-04-17 | homepage changelog |
| Docs | https://subread.sourceforge.net/ ; User's Guide https://subread.sourceforge.net/SubreadUsersGuide.pdf | |
| Repo | SourceForge: https://sourceforge.net/projects/subread (official); also Bioconductor Rsubread | |
| Paper DOI | Homepage cites "Liao Y, Smyth GK and Shi W. featureCounts … Bioinformatics, 30(7):923-30, 2014" with PubMed 24227677 link (no DOI printed). DOI 10.1093/bioinformatics/btt656 verified by scite (record year 2013, online date). Bioconda recipe lists the Subread aligner paper 10.1093/nar/gkt214 | homepage; scite |
| Bioconda | **`subread`** 2.1.1; linux-64, linux-aarch64, osx-64, osx-arm64 | anaconda.org API |

### HTSeq (htseq-count)

| Fact | Value | Source |
|---|---|---|
| What it does | HTSeq is "A Python library to facilitate programmatic analysis of data from high-throughput sequencing"; `htseq-count` counts aligned reads per genomic feature ("Given a file with aligned sequencing reads and a list of genomic features…") | README; https://htseq.readthedocs.io/en/latest/htseqcount.html |
| Input → output | SAM/BAM/CRAM + GTF/GFF → tab-separated table of counts per feature (plus `__no_feature`, `__ambiguous` … rows **[special rows from memory]**) | htseqcount docs |
| Current release | **2.1.2**, PyPI upload 2026-02-04 (no GitHub "release" objects; git tag `release_2.1.2`) | https://pypi.org/project/HTSeq/ ; https://github.com/htseq/htseq/tags |
| Language | Python (+ Cython, SWIG); `setup.py`/`pyproject.toml`; requires Python ≥ 3.10 | repo |
| License | GPL-3.0 | https://github.com/htseq/htseq/blob/main/LICENSE |
| Maintenance | Last release 2026-02-04; last push 2026-02-04 | GitHub API |
| Docs | https://htseq.readthedocs.io | README |
| Repo | https://github.com/htseq/htseq | |
| Paper DOI | README: "please cite this new paper!: Putri et al. … HTSeq 2.0. Bioinformatics … https://doi.org/10.1093/bioinformatics/btac166 (2022)". Original 2015 paper 10.1093/bioinformatics/btu638 (in Bioconda recipe) | README |
| Bioconda | `htseq` 2.1.2; linux-64, linux-aarch64, osx-64, osx-arm64 | anaconda.org API |

### RSEM

| Fact | Value | Source |
|---|---|---|
| What it does | "a software package for estimating gene and isoform expression levels from RNA-Seq data" (EM; credibility intervals; BAM/Wiggle output) | https://github.com/deweylab/RSEM/blob/master/README.md |
| Input → output | `rsem-prepare-reference`: genome FASTA + GTF (or transcripts) → reference; `rsem-calculate-expression`: FASTQ (runs Bowtie/Bowtie2/STAR/HISAT2) or transcriptome BAM → `.genes.results`, `.isoforms.results`, optional transcript/genome BAM | README |
| Current release | **v1.3.3, 2020-02-14** | https://github.com/deweylab/RSEM/releases ; https://deweylab.github.io/RSEM/ |
| Language | C++ (core `.cpp`/`.h`, `Makefile`) with Perl driver scripts (`rsem-calculate-expression`, `rsem_perl_utils.pm`) | repo tree |
| License | GPL v3 ("RSEM is licensed under the GNU General Public License v3") | README; `COPYING` |
| Maintenance | No release since 2020-02-14; but PRs merged and a test suite added 2026-08-03 (unreleased) | commits API |
| Docs | https://deweylab.github.io/RSEM/ (README + per-command pages) | |
| Repo | https://github.com/deweylab/RSEM | |
| Paper DOI | **Not stated** on README or website. Bioconda recipe lists 10.1186/1471-2105-12-323 (scite-verified: "RSEM: accurate transcript quantification…", 2011) | recipe meta.yaml |
| Bioconda | `rsem` 1.3.3; linux-64, linux-aarch64, osx-64, osx-arm64 | anaconda.org API |

### samtools

| Fact | Value | Source |
|---|---|---|
| What it does | "Utilities for the Sequence Alignment/Map (SAM) format" (view, sort, index, stats … on SAM/BAM/CRAM) | https://www.htslib.org/doc/samtools.html |
| Input → output | SAM/BAM/CRAM → SAM/BAM/CRAM, indexes (.bai/.csi/.crai), text stats | man pages |
| Current release | **1.25, 2026-10-27** (also 1.24.1 and 1.23.3 patch releases the same day) | https://github.com/samtools/samtools/releases ; man page header "samtools-1.25 released on 27 October 2026" |
| Language | C (autotools/Makefile) | repo |
| License | MIT/Expat ("Copyright (C) 2008-2026 Genome Research Ltd.") | https://github.com/samtools/samtools/blob/develop/LICENSE |
| Maintenance | Active | |
| Docs | https://www.htslib.org/doc/samtools.html | |
| Repo | https://github.com/samtools/samtools | |
| Paper DOI | htslib.org/doc lists "Danecek P … Twelve years of SAMtools and BCFtools, GigaScience (2021) 10(2) giab008" → 10.1093/gigascience/giab008 (scite verified) | https://www.htslib.org/doc/ |
| Bioconda | `samtools` 1.25; linux-64, linux-aarch64, osx-64, osx-arm64 | anaconda.org API |

### bcftools

| Fact | Value | Source |
|---|---|---|
| What it does | "utilities for manipulating variant calls in VCF and BCF formats" (call, filter, view, merge, norm…) | recipe summary; https://www.htslib.org/doc/bcftools.html |
| Input → output | VCF/BCF (and BAM for `mpileup`/`call`) → VCF/BCF | man page |
| Current release | **1.25, 2026-10-27** | https://github.com/samtools/bcftools/releases ; htslib.org man page "refers to bcftools git version 1.25" |
| Language | C | repo |
| License | **Dual**: "a choice of one of two licenses … MIT/Expat license or the GNU General Public License (GPL) … If compiled with the GNU Scientific Library (which is optional and disabled by default …), the use of this software is governed by the GPL license." (Bioconda labels it GPL-3.0-or-later) | https://github.com/samtools/bcftools/blob/develop/LICENSE |
| Maintenance | Active | |
| Docs | https://www.htslib.org/doc/bcftools.html (current, 1.25). Note https://samtools.github.io/bcftools/bcftools.html is stale (refers to 1.22) | |
| Repo | https://github.com/samtools/bcftools | |
| Paper DOI | 10.1093/gigascience/giab008 (Twelve years of SAMtools and BCFtools) | htslib.org/doc |
| Bioconda | `bcftools` 1.25; linux-64, linux-aarch64, osx-64, osx-arm64 | anaconda.org API |

### bedtools

| Fact | Value | Source |
|---|---|---|
| What it does | "a powerful toolset for genome arithmetic … a swiss-army knife of tools" for intersecting, merging, counting, complementing genomic intervals | https://bedtools.readthedocs.io/en/latest/ |
| Input → output | BED/GFF/GTF/VCF/BAM intervals → BED/text (also FASTA via `getfasta`) | docs |
| Current release | **v2.31.1, 2023-11-07** | https://github.com/arq5x/bedtools2/releases |
| Language | C++ (src: 162 .cpp files; Makefile `CXX = g++`); GitHub labels "C" because of vendored htslib | repo tree |
| License | MIT ("Copyright (c) 2009-2019 Aaron Quinlan") | https://github.com/arq5x/bedtools2/blob/master/LICENSE |
| Maintenance | No release since 2023-11-07; commits as recent as 2026-06-10 | commits API |
| Docs | https://bedtools.readthedocs.io (header says "bedtools 2.31.0 documentation") | |
| Repo | https://github.com/arq5x/bedtools2 | |
| Paper DOI | README cites "Quinlan AR and Hall IM, 2010 … Bioinformatics. 26, 6, pp. 841–842" (no DOI printed); DOI 10.1093/bioinformatics/btq033 scite-verified | README |
| Bioconda | `bedtools` 2.31.1; linux-64, linux-aarch64, osx-64, osx-arm64 | anaconda.org API |

### htslib (bgzip, tabix)

| Fact | Value | Source |
|---|---|---|
| What it does | C library for reading/writing HTS formats; ships `bgzip` ("Block compression/decompression utility") and `tabix` ("Generic indexer for TAB-delimited genome position files") | https://www.htslib.org/doc/bgzip.html ; https://www.htslib.org/doc/tabix.html |
| Input → output | bgzip: text file (VCF/BED/GFF…) → BGZF `.gz`; tabix: coordinate-sorted BGZF file → `.tbi`/`.csi` index | man pages |
| Current release | **1.25, 2026-10-27** | https://github.com/samtools/htslib/releases ; man page header |
| Language | C | repo |
| License | MIT/Expat for files outside `cram/`; "Modified 3-Clause BSD" for files in `cram/` | https://github.com/samtools/htslib/blob/develop/LICENSE |
| Docs | https://www.htslib.org/ | |
| Repo | https://github.com/samtools/htslib | |
| Paper DOI | "Bonfield JK … HTSlib: C library for reading/writing high-throughput sequencing data, GigaScience (2021) 10(2) giab007" → 10.1093/gigascience/giab007 | htslib.org/doc |
| Bioconda | **`htslib`** 1.25 (all four platforms) provides bgzip/tabix. Note: a separate Bioconda package `tabix` exists but is stuck at 1.11 (2021, noarch) — avoid it | anaconda.org API |

### Picard

| Fact | Value | Source |
|---|---|---|
| What it does | "A set of Java command line tools for manipulating high-throughput sequencing (HTS) data and formats" (e.g. MarkDuplicates, CollectRnaSeqMetrics) | https://github.com/broadinstitute/picard/blob/master/README.md |
| Input → output | SAM/BAM/CRAM (+ VCF for some tools) → SAM/BAM/CRAM and metrics text files | README |
| Current release | **3.5.0, 2026-07-31** ("upgrades to HTSJDK 5.0.0"; "CRAM output now defaults to CRAM 3.1"; "Requires Java 17") | https://github.com/broadinstitute/picard/releases/tag/3.5.0 |
| Language | Java (Gradle; HTSJDK) | README |
| License | MIT ("Copyright (c) 2017-2021 Broad Institute") | https://github.com/broadinstitute/picard/blob/master/LICENSE.txt |
| Maintenance | Active; previous release 3.4.0 on 2025-04-13 | releases |
| Docs | https://broadinstitute.github.io/picard/ | |
| Repo | https://github.com/broadinstitute/picard | |
| Paper DOI | None. Project asks to cite "“Picard Toolkit.” 2019. Broad Institute, GitHub Repository. https://broadinstitute.github.io/picard/" | README |
| Bioconda | `picard` 3.5.0 (noarch) | anaconda.org API |

### Qualimap

| Fact | Value | Source |
|---|---|---|
| What it does | "a platform-independent application written in Java and R that provides both a Graphical User Inteface (GUI) and a command-line interface to facilitate the quality control of alignment sequencing data and its derivatives like feature counts" | http://qualimap.conesalab.org/ |
| Input → output | SAM/BAM (+ GTF/GFF for `rnaseq`) → HTML/PDF QC report with plots and text summary | homepage |
| Current release | **2.3**; `qualimap_v2.3.zip` uploaded 2023-05-19 (commit "Update for release to version 2.3", 2023-05-19). Dev build 2023-09-21 | https://bitbucket.org/kokonech/qualimap/downloads |
| Language | Java (+ R) | homepage; Bitbucket repo language "java" |
| License | GPL v2 (LICENSE: "GNU GENERAL PUBLIC LICENSE Version 2, June 1991"); Bioconda: GPL-2.0-or-later | https://bitbucket.org/kokonech/qualimap/raw/master/LICENSE |
| Maintenance | **Effectively inactive**: last commit 2023-09-08, last release 2023-05-19. Not declared deprecated (no statement found) | Bitbucket API |
| Docs | http://qualimap.conesalab.org/doc_html/index.html (old host qualimap.bioinfo.cipf.es redirects here; site is http only) | |
| Repo | https://bitbucket.org/kokonech/qualimap | |
| Paper DOI | Homepage cites "Okonechnikov K, Conesa A, García-Alcalde F. Qualimap 2 … Bioinformatics (2015) btv566" → 10.1093/bioinformatics/btv566 (scite verified). Also original 2012 paper (bioinformatics 28/20/2678) | homepage |
| Bioconda | `qualimap` 2.3 (noarch) | anaconda.org API |

### RSeQC

| Fact | Value | Source |
|---|---|---|
| What it does | "Quality control package for RNA-seq data" (infer_experiment, read_distribution, gene body coverage, TIN …) | recipe summary; https://rseqc.sourceforge.net/ |
| Input → output | BAM/SAM + BED12 gene model → text tables, R scripts, PDF plots | homepage |
| Current release | **5.0.6**, PyPI 2026-10-19 (tag v5.0.6; no GitHub release object). Homepage "Release history" lists only up to v5.0.5 (Jul. 26, 2026), which "Modernized the entire RSeQC codebase … Replaced the legacy optparse interface with argparse … Published the project on GitHub and PyPI" | https://pypi.org/project/RSeQC/ ; https://rseqc.sourceforge.net/ ; https://github.com/liguowang/RSeQC/releases |
| Language | Python (`pyproject.toml`, requires Python ≥ 3.9) | https://github.com/liguowang/RSeQC |
| License | GPLv3 ("RSeQC is distributed under GNU General Public License (GPLv3)") | homepage; GitHub LICENSE |
| Maintenance | Active again in 2026 | above |
| Docs | https://rseqc.sourceforge.net/ | |
| Repo | https://github.com/liguowang/RSeQC (linked from homepage; new in 2026) | |
| Paper DOI | 10.1093/bioinformatics/bts356 (homepage link); also TIN paper 10.1186/s12859-016-0922-z | homepage |
| Bioconda | `rseqc` 5.0.6 (noarch) | anaconda.org API |

---

### Special questions

#### 1. Salmon 2.x and Rust

**Yes.** v2.0.0 was released 2026-06-13; latest is v2.12.0 (2026-11-19).

MIGRATION.md (https://github.com/COMBINE-lab/salmon/blob/master/MIGRATION.md), verbatim:

> # Migrating from C++ salmon (≤ 1.12.0) to salmon 2.0 (Rust)
>
> salmon 2.0 is a from-scratch Rust rewrite. It keeps the same core workflow
> (`salmon index` → `salmon quant` → `quant.sf`) and the same output formats that
> downstream tools consume, but it is a new major version and makes some breaking
> changes.

> ## Breaking change: rebuild your index
>
> **2.0 uses a new index format and cannot read C++ (pufferfish) indices.** Rebuild
> with `salmon index` from 2.0; loading a C++ index (or pointing C++ salmon at a
> 2.0 index) is detected and rejected with a clear error.
>
> `quant.sf` is unchanged (drop-in for tximport/tximeta).

CLI changes (verbatim from MIGRATION.md):

> | `salmon alevin` | Removed. Use the [alevin-fry](https://github.com/COMBINE-lab/alevin-fry) ecosystem for single-cell. `salmon alevin …` prints this redirect and exits. |

> | `--mimicBT2`, `--mimicStrictBT2` | quant | bowtie2-mimicking presets removed; 2.0's selective alignment is the single supported mode. |
> | `--minAssignedFrags` | quant | The "zero the output below N assigned fragments" guard was removed; … |

Also removed: `--features` (index), `--alternativeInitMode`, `--bootstrapReproject`, `--noGammaDraw`, `--numBiasSamples`, `--auxTargetFile`, `--writeOrphanLinks`. Accepted-but-ignored: `--validateMappings` "(selective alignment is the default)", `--eqclasses`, `--noFragLengthDist`, `-f/--forgettingFactor` and others.

> ## New in 2.0
> - `--sketch` — alignment-free pseudoalignment mode (faster; quantifies directly
>   from k-mer/equivalence-class hits).

> ## Unchanged
> Index/quant basics, `quant.sf`, `cmd_info.json`, `lib_format_counts.json`,
> `aux_info/meta_info.json`, `--libType/-l`, `--threads/-p`, `-k/--kmerLen`, … `--seqBias`, `--gcBias`, … decoys, and `salmon quantmerge`.

v2.0.0 release notes (https://github.com/COMBINE-lab/salmon/releases/tag/v2.0.0): "salmon 2.0.0 is the first release of a **from-scratch Rust reimplementation** of salmon"; "Single portable binary. No Boost, no CMake, no system libraries to install."; "Now BSD-3-Clause licensed (was GPL-3.0)."; "Based on sshash-rs and piscem-rs".

README: "The final **C++** release (salmon `1.12.0`) lives on the `cpp` branch and remains installable as the `salmon-cpp` conda package." — **the `salmon-cpp` package could not be found** (see Salmon section); C++ versions are available as `salmon=1.12` on Bioconda.

Later 2.x changes worth knowing: 2.12.0 notes: "**The one-pass `--online` path is removed.** It was deprecated in 2.6.0." and "No index rebuild is needed: the index format is unchanged." CLI reference: `--deterministic` is "The default since 2.6.0, and the only path since 2.12.0".

**Default mode when quantifying reads** (https://combine-lab.github.io/salmon/guides/mapping-modes/, source `website/src/content/docs/guides/mapping-modes.mdx`):

> ## Selective alignment (default)
>
> The default mode. salmon finds maximal exact matches (MEMs) between each read and
> the index, chains them with the chaining algorithm introduced in minimap2, and then computes a fast banded alignment score for each candidate placement using a native-Rust port of the ksw2 extension aligner, accepting a mapping only if its score clears a fraction of the perfect score (`--minScoreFraction`, default `0.65`). This rejects spurious mappings that share k-mers with a transcript but do not actually align well — the key accuracy advantage of selective alignment over plain pseudoalignment.

**Does `salmon quant` write a genomic BAM?** No, not by default and not genomic. CLI reference (https://combine-lab.github.io/salmon/reference/cli/):

> | `-z, --writeMappings <FILE>` | Write per-mapping SAM records. `--writeSam` is an alias. |
> | `--writeBam <FILE>` | Write the same per-mapping records as BGZF-compressed BAM. … records for a fragment are contiguous, but no other order is imposed. |

Output-formats page: "This output is a **diagnostic view of salmon's mappings**, not a general-purpose aligner output … **`CIGAR`** is synthesized from the read length … If you need true base-level alignments, run a general-purpose aligner". These are mappings to the index targets (transcripts), unsorted. (That they are in transcript coordinates follows from the index being transcripts + decoys; the page does not say "transcriptome coordinates" in those words.) Genome BAM is an *input* option only (`-a genome.bam --annotation anno.gtf`, "A coordinate-sorted BAM is rejected"; needs name-grouped BAM).

**Bioconda now:** `salmon` 2.12.0 on linux-64, linux-aarch64, osx-64, osx-arm64 (uploaded 2026-11-19). Installation docs: "Prebuilt binaries are provided for Linux and macOS on both x86-64 and aarch64."

#### 2. kallisto

Pseudoalignment: README quote above. Current version **0.52.0 (2026-02-25)**. **BAM output: yes again** — `kallisto quant --pseudobam` ("Save pseudoalignments to transcriptome to BAM file") and `--genomebam` ("Project pseudoalignments to genome sorted BAM file"), restored in 0.52.0 after being absent since the 0.50.0 index rewrite. In `kallisto bus` (some modes) the code still errors "Pseudobam not supported yet in this mode".

#### 3. nf-core/rnaseq

Latest release: **3.28.0 "Nickel Narwhal"**, GitHub release published **2026-11-12**; CHANGELOG heading dates it **2026-11-10**. Previous: 3.27.0 (2026-09-23), **3.26.0 "Chromium Cuttlefish" (2026-05-07)**. Both https://nf-co.re/rnaseq/3.28.0/docs/usage/ and https://nf-co.re/rnaseq/3.26.0/docs/usage/ exist (HTTP 200) and contain the quotes below. Defaults from `nextflow.config` at each tag (identical in 3.26.0 and 3.28.0):

```
trimmer                    = 'trimgalore'
aligner                    = 'star_salmon'
pseudo_aligner             = null
featurecounts_feature_type = 'exon'
featurecounts_group_type   = 'gene_biotype'
skip_biotype_qc            = false
```

Verbatim, usage docs (same in both versions unless noted):

- Trimmer (3.26.0): "[Trim Galore!] is a wrapper tool around Cutadapt and FastQC to peform quality and adapter trimming on FastQ files. Trim Galore! will automatically detect and trim the appropriate adapter sequence. It is the default trimming tool used by this pipeline, however you can use fastp instead by specifying the `--trimmer fastp` parameter."
- Trimmer (3.28.0): "[Trim Galore!] v2.0+ … is a faithful Rust rewrite of the original wrapper around Cutadapt and FastQC for quality and adapter trimming on FastQ files. … It is the default trimming tool used by this pipeline, however you can use fastp instead by specifying the `--trimmer fastp` parameter."
- Aligner: "By default, the pipeline uses [STAR] (i.e. `--aligner star_salmon`) to map the raw FastQ reads to the reference genome, project the alignments onto the transcriptome and to perform the downstream BAM-level quantification with [Salmon]. … you should use the [HISAT2] aligner (i.e. `--aligner hisat2`) if you have memory limitations."
- Pseudo-aligner (no default; `null`): "You also have the option to pseudoalign and quantify your data directly with [Salmon] or [Kallisto] by specifying `salmon` or `kallisto` to the `--pseudo_aligner` parameter. The selected pseudoaligner will then be run in addition to the standard alignment workflow defined by `--aligner` … However, you can provide the `--skip_alignment` parameter if you would like to run Salmon or Kallisto in isolation."
- featureCounts: "Since v3.0 of the pipeline, featureCounts is no longer used to perform gene/transcript quantification, however it is still used to generate QC metrics based on [biotype] information available within GFF/GTF genome annotation files."
- Also (both): "please set the `--skip_biotype_qc` option to avoid running the steps that rely on it" if the annotation lacks `gene_biotype`.

Tool versions pinned in modules (`modules/nf-core/*/environment.yml`):

| Module | 3.26.0 | 3.28.0 |
|---|---|---|
| salmon/quant | salmon=1.10.3 (C++) | **salmon=2.11.0 (Rust)** |
| kallisto/quant | kallisto=0.51.1 | kallisto=0.52.0 |
| trimgalore | trim-galore=2.1.0 | trim-galore=2.3.0 |
| subread/featurecounts | subread=2.0.6 | subread=2.1.1 |

3.28.0 release notes: "Update Salmon to 2.11.0, restoring `--noLengthCorrection` for 3' tag data such as QuantSeq"; "samtools 1.25". Note nf-core docs still link the old `salmon.readthedocs.io` pages. 3.28.0 usage also documents an experimental `--use_rustqc` that "replaces … dupRadar, featureCounts (biotype QC), RSeQC (…), Preseq, Qualimap, and SAMtools stats/flagstat/idxstats".

#### 4. samtools index

https://www.htslib.org/doc/samtools-index.html ("Manual page from samtools-1.25 released on 27 October 2026"), DESCRIPTION, verbatim:

> Index coordinate-sorted BGZIP-compressed SAM, BAM or CRAM files for fast random access. Note for SAM this only works if the file has been BGZF compressed first.

> This index is needed when region arguments are used to limit samtools view and similar commands to particular regions of interest.

> The BAI index format can handle individual chromosomes up to 512 Mbp (2^29 bases) in length. If your input file might contain reads mapped to positions greater than that, you will need to use a CSI index.

### Unverified / gaps

- Subread's language (C) comes from an unofficial-looking GitHub mirror, not the SourceForge tarball.
- RSEM paper DOI is not stated by the project; taken from the Bioconda recipe (scite-verified).
- kallisto `quant` output file names and htseq-count `__` summary rows: from memory, not re-checked.
- Whether Salmon `--writeBam` header lists transcripts (and decoys): inferred, not quoted.
- Qualimap: no explicit deprecation notice found; inactivity is inferred from dates.

## Facts D: variant callers, assemblers, search tools, IGV, analysis packages

Checked 2026-11-30 against official sources only (project GitHub repo via
GitHub API / `gh api`, project docs sites, Bioconductor/CRAN/PyPI pages,
anaconda.org API for Bioconda/conda-forge builds). "not stated" = the
official source did not say it. **UNVERIFIED** = could not confirm from an
official page (reason given).

Access problems during checking:

- `gatk.broadinstitute.org` (Zendesk) is behind a Cloudflare challenge / 403:
  could not read the HaplotypeCaller doc page or the "How should I cite GATK"
  article. HaplotypeCaller facts below come from the tool's own javadoc in the
  repo (the same text the doc page is generated from).
- `www.ncbi.nlm.nih.gov/books/...` (BLAST+ manual and release notes) returned a
  reCAPTCHA page. BLAST+ facts come from the NCBI FTP site and
  `blast.ncbi.nlm.nih.gov/doc/...` instead.

"osx-arm64" = whether anaconda.org lists an osx-arm64 build of the newest
version in that channel. `noarch` packages install on any platform (incl.
Apple Silicon) as long as their dependencies exist there; not tested.

Common sources (abbreviated in tables):

- [GH-rel] = `https://api.github.com/repos/<owner>/<repo>/releases` (and `/releases/latest`)
- [AC] = `https://api.anaconda.org/package/<channel>/<name>` (file list with `subdir`)
- [BIOC-VIEWS] = https://bioconductor.org/packages/3.24/bioc/VIEWS
- [BIOC-3.24] = https://bioconductor.org/news/bioc_3_24_release/ (Bioconductor 3.24 released **November 25, 2026**, for R 4.6)

---

### GATK (HaplotypeCaller)

| Field | Value | Source |
|---|---|---|
| What it does | Calls germline SNPs and indels by locally re-assembling haplotypes in "active regions" (De Bruijn-like graph, PairHMM read likelihoods, Bayes' rule for genotypes). | HaplotypeCaller javadoc: https://github.com/broadinstitute/gatk/blob/master/src/main/java/org/broadinstitute/hellbender/tools/walkers/haplotypecaller/HaplotypeCaller.java |
| Input -> output | Reference FASTA + BAM ("Input bam file(s)") -> VCF, or GVCF with `-ERC GVCF` ("raw, unfiltered SNP and indel calls"; GVCF must go through GenotypeGVCFs, then filtering) | same javadoc |
| Current release | **4.7.0.0**, 2026-08-18 | [GH-rel] broadinstitute/gatk; https://github.com/broadinstitute/gatk/releases/tag/4.7.0.0 |
| Language | Java; README: "Java 17 is needed to run or build GATK" | https://github.com/broadinstitute/gatk/blob/master/README.md#requirements |
| License | Apache License 2.0 ("Copyright 2021 Broad Institute, Inc. Licensed under the Apache License, Version 2.0") | https://github.com/broadinstitute/gatk/blob/master/LICENSE.TXT |
| Maintenance | Active; last release 2026-08-18, repo pushed 2026-11-29 | [GH-rel]; https://api.github.com/repos/broadinstitute/gatk |
| Docs | https://gatk.broadinstitute.org (tool page https://gatk.broadinstitute.org/hc/en-us/articles/360037225632-HaplotypeCaller; Cloudflare blocks scripts; **read in a browser 2026-12-06**: "4.7.0.0 - Current", same one-line description, `-Xmx4g` in every example; `appendix_b_checks.md` Part 4) | README; browser |
| Repo | https://github.com/broadinstitute/gatk | — |
| Paper / citation | "How should I cite GATK" (read in a browser 2026-12-06): cite the book Van der Auwera & O'Connor 2020, *Genomics in the Cloud* (O'Reilly, no DOI) for work using GATK; Poplin et al. 2017, bioRxiv, **10.1101/201178** for HaplotypeCaller / joint calling (scite: verified); older McKenna 2010 10.1101/gr.107524.110, DePristo 2011 10.1038/ng.806 | https://gatk.broadinstitute.org/hc/en-us/articles/360035530852-How-should-I-cite-GATK-in-my-own-publications |
| Install | Bioconda `gatk4` (newest there **4.6.2.0**, uploaded 2025-09-29: lags GitHub's 4.7.0.0); official Docker `broadinstitute/gatk` | [AC] bioconda/gatk4; release notes 4.7.0.0 |
| osx-arm64 | `noarch` only (Java) | [AC] |

**Memory guidance (quoted).** README, "Passing JVM options to gatk":

> To pass JVM arguments to GATK, run `gatk` with the `--java-options` argument:
> `./gatk --java-options "-Xmx4G" <rest of command>`
> `./gatk --java-options "-Xmx4G -XX:+PrintGCDetails" <rest of command>`

Every HaplotypeCaller usage example in the javadoc uses
`gatk --java-options "-Xmx4g" HaplotypeCaller -R … -I input.bam -O output.g.vcf.gz -ERC GVCF`.
No sizing rule beyond these examples is stated in either source. README also
warns: "running with `java -jar` directly and bypassing `gatk` causes several
important system properties to not get set".
Sources: https://github.com/broadinstitute/gatk/blob/master/README.md#jvmoptions ; javadoc above.

4.7.0.0 highlights relevant to the book: HTSJDK 5.0.0 / CRAM 3.1 write support
(default CRAM output now 3.1), HaplotypeCaller option to upweight ALT-supporting reads.

---

### DeepVariant

| Field | Value | Source |
|---|---|---|
| What it does | Calls germline SNPs and small indels with a deep neural network (image-like pileups); diploid organisms. | https://github.com/google/deepvariant/blob/r1.10/README.md (README lines "DeepVariant supports germline variant-calling in diploid organisms") |
| Input -> output | Reference FASTA + BAM -> VCF (and optional gVCF); `--model_type` one of WGS, WES, PACBIO, ONT_R104, HYBRID_PACBIO_ILLUMINA | README "How to run DeepVariant" |
| Current release | **v1.10.0**, 2026-03-05 | [GH-rel] google/deepvariant |
| Language | Python (+ C++); README requirements: "Unix-like operating system (cannot run on Windows)", "Python 3.10" | README; GitHub language = Python |
| License | BSD-3-Clause | https://api.github.com/repos/google/deepvariant (license field) |
| Maintenance | Active; last release 2026-03-05, repo pushed 2026-10-26 | [GH-rel] |
| Docs | https://github.com/google/deepvariant/tree/r1.10/docs (quick start: docs/deepvariant-quick-start.md) | README |
| Repo | https://github.com/google/deepvariant | — |
| Paper DOI | 10.1038/nbt.4235 (Poplin et al. 2018, Nat Biotechnol); cohort calling with GLnexus: 10.1093/bioinformatics/btaa1081 | README citation section |
| Install | Official: Docker `google/deepvariant:1.10.0`; Bioconda `deepvariant` 1.10.0 exists (community recipe, `noarch`) | README; [AC] bioconda/deepvariant |
| osx-arm64 | Bioconda build is `noarch`, but recipe pins `python <3.11`, `tensorflow 2.11.*`, `openjdk 11` and notes "Uses pre-built binaries… Need recent kernel with GLIBC > 2.23": effectively Linux. Not tested. | https://github.com/bioconda/bioconda-recipes/blob/master/recipes/deepvariant/meta.yaml |

**Officially supported way to run.** README table "Official Solutions":
Docker = **"This is the recommended method."**; Build from source ("scripts to
build it on Ubuntu 20.04"); Prebuilt binaries at `gs://deepvariant/` (need
SSE4/AVX). README: "We recommend using our Docker solution." and "If you're
using GPUs, or want to use Singularity instead, see Quick Start". Quick Start
has a "Notes on Singularity" section: `singularity pull docker://google/deepvariant:"${BIN_VERSION}"`
then `singularity run -B /usr/lib/locale/:/usr/lib/locale/ …` (GPU: `-gpu`
image + `--nv`). **Conda is not mentioned anywhere in the official README or
Quick Start**; the Bioconda package is a third-party recipe.
Sources: README (above); https://github.com/google/deepvariant/blob/r1.10/docs/deepvariant-quick-start.md

---

### FreeBayes

| Field | Value | Source |
|---|---|---|
| What it does | Bayesian haplotype-based caller for SNPs, indels, MNPs and complex variants from short-read alignments. | https://github.com/freebayes/freebayes/blob/master/README.md ("Overview") |
| Input -> output | Reference FASTA + coordinate-sorted BAM (or CRAM) -> VCF (`freebayes -f ref.fa aln.bam >var.vcf`); `--gvcf` option | README "Usage" |
| Current release | **v1.3.10**, 2025-05-31 | [GH-rel] freebayes/freebayes |
| Language | C++ | GitHub repo language |
| License | MIT | https://api.github.com/repos/freebayes/freebayes |
| Maintenance | "freebayes is maintained by Erik Garrison and Pjotr Prins." Last release 2025-05-31; repo pushed 2026-09-03 | README |
| Docs | README is the user manual ("user manual and guide") | README |
| Repo | https://github.com/freebayes/freebayes | — |
| Paper | Preprint only: arXiv:1207.3907 (Garrison & Marth 2012, "Haplotype-based variant detection from short-read sequencing"); README: "We ask that you cite this paper". No journal DOI. | README "Citing freebayes" |
| Install | Bioconda `freebayes` 1.3.10 | [AC] |
| osx-arm64 | Yes (1.3.10) | [AC] |

---

### SPAdes

| Field | Value | Source |
|---|---|---|
| What it does | Toolkit for de novo assembly (isolate, single-cell, metagenome, transcriptome, plasmid, viral) mainly from Illumina reads; long reads as supplementary data only. | https://github.com/ablab/spades/blob/main/README.md |
| Input -> output | FASTQ/FASTA reads -> contigs/scaffolds FASTA (+ assembly graph) | README; output file names **not checked** in manual |
| Current release | **v4.3.0**, 2026-06-14 (adds `--frugal` memory-saving mode, SPlitteR module) | [GH-rel] ablab/spades |
| Language | C++ (with Python 3.8+ wrapper; "SPAdes requires only Python 3.8+ to be installed") | README; GitHub languages |
| License | GPL v2 ("GNU General Public License, Version 2") | https://github.com/ablab/spades/blob/main/LICENSE |
| Maintenance | Active; last release 2026-06-14, repo pushed 2026-10-22 | [GH-rel] |
| Docs | https://ablab.github.io/spades/ | README |
| Repo | https://github.com/ablab/spades | — |
| Paper | README "Latest SPAdes publication": 10.1002/cpbi.102 (Current Protocols in Bioinformatics). SPlitteR: 10.7717/peerj.18050 | README |
| Install | Bioconda `spades` 4.3.0; also prebuilt Linux/macOS binaries on GitHub releases | [AC]; README |
| osx-arm64 | Yes (4.3.0) | [AC] |

---

### MEGAHIT

| Field | Value | Source |
|---|---|---|
| What it does | "ultra-fast and memory-efficient NGS assembler… optimized for metagenomes, but also works well on generic single genome assembly… and single-cell assembly." | https://github.com/voutcn/megahit/blob/master/README.md |
| Input -> output | Short-read FASTQ (paired, interleaved, single) -> `final.contigs.fa` | README "Basic usage" |
| Current release | Last numbered release **v1.2.9, 2019-10-15**. New GitHub release **r20261126** (2026-11-26): "includes PRs and fixes proposed by the community since v1.2.9." No binary assets attached. README still points to the v1.2.9 binaries. | [GH-rel] voutcn/megahit; https://github.com/voutcn/megahit/releases/tag/r20261126 |
| Language | C++ | GitHub repo language |
| License | GPL v3 ("licensed under the GPLv3 License") | README; repo license GPL-3.0 |
| Maintenance | **No deprecation or "unmaintained" statement** in README. Low activity: commits merged 2025-05, 2025-10, 2025-11, 2026-11 (mostly community PRs merged by Ruibang Luo). README build badge still points at travis-ci.org (defunct service). | https://api.github.com/repos/voutcn/megahit/commits |
| Docs | README + wiki https://github.com/voutcn/megahit/wiki | README |
| Repo | https://github.com/voutcn/megahit | — |
| Paper DOI | 10.1093/bioinformatics/btv033 (Li et al. 2015) | README |
| Install | Bioconda `megahit` 1.2.9 (rebuilt 2025-08-10); r20261126 **not** on Bioconda yet | [AC] |
| osx-arm64 | Yes (1.2.9) | [AC] |

---

### Flye

| Field | Value | Source |
|---|---|---|
| What it does | De novo assembler for long reads; "takes raw PacBio / ONT reads as input and outputs polished contigs." | https://github.com/mikolmogorov/Flye/blob/flye/README.md |
| Input -> output | PacBio/ONT reads, FASTA or FASTQ (modes `--pacbio-raw/-corr/-hifi`, `--nano-raw/-corr/-hq`) -> `assembly.fasta`, `assembly_graph.{gfa,gv}`, `assembly_info.txt` | https://github.com/mikolmogorov/Flye/blob/flye/docs/USAGE.md#output |
| Current release | **2.9.7**, release notes dated 17 Nov 2026 (GitHub published 2026-11-17): 15–40% faster, "No logical changes" | [GH-rel] mikolmogorov/Flye |
| Language | C++ and Python (GitHub byte counts: C 3.39 MB, C++ 3.26 MB, Python 0.38 MB; the C share is largely bundled code, **not checked**) | https://api.github.com/repos/mikolmogorov/Flye/languages |
| License | BSD-3-Clause ("Copyright (c) 2016, The Regents of the University of California. License: BSD-3-Clause") | https://github.com/mikolmogorov/Flye/blob/flye/LICENSE |
| Maintenance | Active; release 2026-11-17 | [GH-rel] |
| Docs | https://github.com/mikolmogorov/Flye/blob/flye/docs/USAGE.md | README |
| Repo | https://github.com/mikolmogorov/Flye (default branch `flye`) | — |
| Paper DOI | 10.1038/s41587-019-0072-8 (Kolmogorov et al. 2019); metaFlye 10.1038/s41592-020-00971-x | README |
| Install | Bioconda `flye` 2.9.7 (uploaded 2026-11-20) | [AC] |
| osx-arm64 | Yes (2.9.7) | [AC] |

---

### hifiasm

| Field | Value | Source |
|---|---|---|
| What it does | "fast haplotype-resolved de novo assembler initially designed for PacBio HiFi reads"; can add ultralong ONT, Hi-C, or trio data; ONT-only mode `--ont`. | https://github.com/chhylp123/hifiasm/blob/master/README.md |
| Input -> output | HiFi (or ONT) reads FASTA/FASTQ(.gz) -> assembly graphs in GFA (e.g. `*.bp.p_ctg.gfa` primary contigs; README gives an `awk` one-liner to convert to FASTA) | README "Getting Started" |
| Current release | **0.25.0**, 2025-03-18 | [GH-rel] chhylp123/hifiasm |
| Language | C++ ("can be compiled into a single executable"; needs g++ and zlib) | README; GitHub language |
| License | MIT | https://api.github.com/repos/chhylp123/hifiasm |
| Maintenance | No new release since 2025-03-18; repo last pushed 2026-05-31; no deprecation notice | [GH-rel] |
| Docs | https://hifiasm.readthedocs.io/en/latest/ | README `[tutorial]` link |
| Repo | https://github.com/chhylp123/hifiasm | — |
| Paper DOI | 10.1038/s41592-020-01056-5 (Cheng et al. 2021, Nat Methods); also 10.1038/s41587-022-01261-x (2022), 10.1038/s41592-024-02269-8 (2024) | README "Citating Hifiasm" |
| Install | Bioconda `hifiasm` 0.25.0 | [AC] |
| osx-arm64 | Yes (0.25.0) | [AC] |

---

### Trinity

| Field | Value | Source |
|---|---|---|
| What it does | "Trinity assembles transcript sequences from Illumina RNA-Seq data" (de novo; modules Inchworm, Chrysalis, Butterfly). | https://github.com/trinityrnaseq/trinityrnaseq/wiki (Home) |
| Input -> output | RNA-seq FASTQ (`--seqType fq --left reads_1.fq --right reads_2.fq`) -> `<output_dir>.Trinity.fasta` (e.g. `trinity_out_dir.Trinity.fasta`, "written alongside the output directory") | wiki Home "Quick Guide" |
| Current release | **Trinity-v2.16.5**, 2026-11-25 (2.16.1–2.16.5 all released 2026-11-20 to 11-25; previous was v2.15.2, 2024-07-31; v2.16.0 "was withdrawn") | [GH-rel]; https://github.com/trinityrnaseq/trinityrnaseq/blob/master/Changelog.txt |
| Language | Mainly Perl, with C++ (Inchworm, Chrysalis) and Java (Butterfly.jar); needs Java runtime | GitHub languages; 2.16.5 release notes |
| License | BSD-3-Clause | https://api.github.com/repos/trinityrnaseq/trinityrnaseq |
| Maintenance | **Changed this month.** From 2024-05-06 to 2026-11-20 the wiki Home page carried: "As of 2024, Trinity RNA-seq project no longer has dedicated funding for future development, maintenance, or support. Please kindly consider this as you post issues or are in search of assistance." Brian Haas **removed that notice on 2026-11-20** and released v2.16.1–v2.16.5 (salmon 1.x now required for final filtering, refusing salmon 2.x; Trimmomatic updated to 0.40; macOS parallelism fix; `make jars`). Wiki still says funding "was funded by ITCR [yrs. 2013-2024]". No statement of renewed funding found. | wiki git history: https://github.com/trinityrnaseq/trinityrnaseq.wiki.git commits e84f8bf (2024-05-06, added) and 8e77aea (2026-11-20, removed); release notes |
| Docs | https://github.com/trinityrnaseq/trinityrnaseq/wiki | README |
| Repo | https://github.com/trinityrnaseq/trinityrnaseq | — |
| Paper | Wiki links Nature Biotechnology paper via PMC: http://www.ncbi.nlm.nih.gov/pmc/articles/PMC3571712/ (Grabherr et al. 2011); protocol PMC3875132. **DOI not stated on wiki** (commonly 10.1038/nbt.1883: UNVERIFIED, from memory) | wiki Home "Trinity Publications" |
| Install | Bioconda `trinity` 2.16.5 (uploaded 2026-11-26); Docker `trinityrnaseq/trinityrnaseq:2.16.5`; source tarball `trinityrnaseq-v2.16.5.FULL.tar.gz` | [AC]; release notes |
| osx-arm64 | Yes (2.16.5) | [AC] |

---

### BLAST+

| Field | Value | Source |
|---|---|---|
| What it does | NCBI's command-line suite for local sequence similarity search (blastn, blastp, blastx, tblastn, …, makeblastdb). | https://github.com/ncbi/blast_plus_docs (README) |
| Input -> output | Query FASTA + BLAST database (built by `makeblastdb` from FASTA) -> alignment report (pairwise, tabular `-outfmt 6/7`, XML, JSON…) — output format list **not checked** on manual (blocked) | — |
| Current release | **2.17.0**; files on FTP dated 2025-07-01; BLAST News "Download BLAST+ 2.17.0 now!" Mon, 21 Jul 2025. No newer version on FTP as of 2026-11-30. | https://ftp.ncbi.nlm.nih.gov/blast/executables/blast+/LATEST/ ; https://blast.ncbi.nlm.nih.gov/doc/blast-news/2025-BLAST-News.html |
| Language | C++ (part of the NCBI C++ Toolkit source tree) — inferred from source tarball layout, not stated | ncbi-blast-2.17.0+-src.tar.gz |
| License | **Public domain** ("United States Government Work… cannot be copyrighted… freely available to the public for use"; "Please cite the author") | `scripts/projects/blast/LICENSE` inside https://ftp.ncbi.nlm.nih.gov/blast/executables/blast+/LATEST/ncbi-blast-2.17.0+-src.tar.gz |
| Maintenance | Active (NCBI); last release 2025-07 | FTP |
| Docs | BLAST+ Command Line Applications User Manual https://www.ncbi.nlm.nih.gov/books/NBK279690/ (reCAPTCHA for scripts; **read in a browser 2026-12-06**: newest version mentioned 2.17.0; "Cite this Page" cites the manual itself, NCBI 2008–); release notes https://www.ncbi.nlm.nih.gov/books/NBK131777 (named in FTP ChangeLog) | FTP `LATEST/ChangeLog` |
| Repo | No public source repo; source on FTP. Official Docker docs: https://github.com/ncbi/blast_plus_docs | — |
| Paper | Camacho C. et al. "BLAST+: architecture and applications." BMC Bioinformatics 10:421 (page lists year 2008; journal year is 2009). DOI not printed on page (PubMed link); 10.1186/1471-2105-10-421 (verified with scite 2026-12-06) | https://blast.ncbi.nlm.nih.gov/doc/blast-help/references.html |
| Install | Bioconda `blast` 2.17.0 (uploaded 2026-08-22); NCBI tarballs incl. `aarch64-macosx`, `aarch64-linux`, x64-linux | [AC]; FTP |
| osx-arm64 | Yes (Bioconda 2.17.0; NCBI also ships `ncbi-blast-2.17.0+-aarch64-macosx.tar.gz` and `.dmg`). Bioconda 2.17.0 has **no linux-aarch64** build (2.16.0 did). | [AC]; FTP |

---

### DIAMOND

| Field | Value | Source |
|---|---|---|
| What it does | "sequence aligner for protein and translated DNA searches", "100x-10,000x speed of BLAST"; also protein clustering (DeepClust). | https://github.com/bbuchfink/diamond/blob/master/README.md |
| Input -> output | Protein FASTA reference -> `.dmnd` database (`diamond makedb`); protein or DNA query FASTA(Q) -> "BLAST pairwise, tabular and XML" etc. | README |
| Current release | **v2.2.9**, 2026-11-15 | [GH-rel] bbuchfink/diamond |
| Language | C++ | GitHub repo language |
| License | GPL v3 | https://api.github.com/repos/bbuchfink/diamond |
| Maintenance | Active; release 2026-11-15 | [GH-rel] |
| Docs | https://github.com/bbuchfink/diamond/wiki | README "Documentation" |
| Repo | https://github.com/bbuchfink/diamond | — |
| Paper DOI | 10.1038/s41592-021-01101-x (2021, "tree-of-life scale"); 10.1038/nmeth.3176 (2015 original); **new** 10.1038/s41592-026-03030-z (2026, DIAMOND DeepClust, Nat Methods 23:724-727) | README |
| Install | Bioconda `diamond` 2.2.9 | [AC] |
| osx-arm64 | Yes (2.2.9); note **no osx-64** build for 2.2.9 | [AC] |

---

### MMseqs2

| Field | Value | Source |
|---|---|---|
| What it does | Fast, sensitive protein (and nucleotide) sequence search and clustering of large sequence sets. | https://github.com/soedinglab/MMseqs2/blob/master/README.md |
| Input -> output | FASTA -> MMseqs2 databases (`createdb`); search/cluster -> result DB, converted to BLAST-like tabular (`convertalis`) or cluster TSV (`createtsv`); `easy-search`/`easy-cluster` wrap this. Workflow names from README usage; **details not re-checked** | README |
| Current release | **Release 20-ae60e**, 2026-11-23 (release 19-ab57c just before; version scheme `<n>-<commit>`) | [GH-rel] soedinglab/MMseqs2 |
| Language | C++ (GitHub labels it C) | GitHub repo language |
| License | MIT | https://api.github.com/repos/soedinglab/MMseqs2 |
| Maintenance | Active; repo pushed 2026-11-30 | — |
| Docs | Wiki user guide https://github.com/soedinglab/mmseqs2/wiki (PDF: https://mmseqs.com/latest/userguide.pdf) | README "Documentation" |
| Repo | https://github.com/soedinglab/MMseqs2 | — |
| Paper DOI | 10.1038/nbt.3988 (Steinegger & Söding 2017); clustering 10.1038/s41467-018-04964-5; GPU 10.1038/s41592-025-02819-8 (2025) | README "Publications" |
| Install | Bioconda `mmseqs2` (20.ae60e, uploaded 2026-11-23). Note: anaconda.org's `latest_version` field wrongly shows 17.b804f; file list has 20.ae60e. | [AC] |
| osx-arm64 | Yes (20.ae60e) | [AC] |

---

### IGV (desktop)

| Field | Value | Source |
|---|---|---|
| What it does | Desktop genome browser for interactive viewing of alignments, variants and annotation tracks. | https://igv.org/doc/desktop/ |
| Input -> output | Reference genome + BAM/CRAM, VCF, BED, GFF, bigWig… -> interactive view (snapshots); full format list **not checked** | — |
| Current release | **2.19.9** ("IGV version 2.19.9" on download page; tag v2.19.9 committed 2026-11-20). **3.0.0-beta.9** tag (2026-11-25) also exists — a beta | https://igv.org/doc/desktop/DownloadPage/ ; https://api.github.com/repos/igvteam/igv/tags |
| Language | Java; build uses Java toolchain `JavaLanguageVersion.of(21)`; download page offers bundles "WithJava" for Mac Apple Silicon, Mac Intel, Windows, Linux | https://github.com/igvteam/igv/blob/master/build.gradle ; download page |
| License | MIT | https://api.github.com/repos/igvteam/igv |
| Maintenance | Active | tags |
| Docs | https://igv.org/doc/desktop/ | — |
| Repo | https://github.com/igvteam/igv (no GitHub "Releases"; versions are tags; downloads from data.broadinstitute.org/igv/projects/downloads/2.19/) | — |
| Paper | Robinson et al. "Integrative Genomics Viewer", Nature Biotechnology 29, 24–26 (2011) — page links nature.com/nbt/…/nbt.1754 → DOI 10.1038/nbt.1754; also Thorvaldsdóttir et al. 2013 (Brief Bioinform) and 10.1093/bioinformatics/btac830 | https://igv.org/doc/desktop/ "Citing IGV" |
| Install | Official installers/zips from download page; Bioconda `igv` 2.19.9 (`noarch`, uploaded 2026-11-22) | download page; [AC] |
| osx-arm64 | Official "IGV_MacApp_2.19.9_WithJava.zip" for Apple Silicon; Bioconda is `noarch` | download page; [AC] |

---

### tximport (Bioconductor)

| Field | Value | Source |
|---|---|---|
| What it does | Imports transcript-level quantifications (salmon, kallisto, RSEM, …) and summarizes them to gene level for count-based analysis. | Title in [BIOC-VIEWS]: "Import and summarize transcript-level estimates for transcript- and gene-level analysis" |
| Input -> output | Quantifier output files (e.g. salmon `quant.sf`) + transcript-to-gene table -> list of matrices (`abundance`, `counts`, `length`) ready for DESeq2/edgeR/limma | **UNVERIFIED detail** (vignette not opened) |
| Current release | **1.42.0**, Bioconductor 3.24 (Date/Publication 2026-11-23; Bioc 3.24 released 2026-11-25) | [BIOC-VIEWS]; [BIOC-3.24] |
| Language | R (Bioc 3.24 requires R 4.6) | [BIOC-3.24] |
| License | LGPL (>= 2) | [BIOC-VIEWS] |
| Maintenance | Active (release cycle). 3.24 news: tximportData shrunk to 2 GEUVADIS samples; inferential replicates and kallisto h5 removed, archived at Zenodo 10.5281/zenodo.22982575 | [BIOC-3.24] |
| Docs | https://bioconductor.org/packages/tximport/ (vignette) | — |
| Repo | https://github.com/thelovelab/tximport | [BIOC-VIEWS] URL field |
| Paper DOI | 10.12688/f1000research.7563.1 (Soneson, Love, Robinson 2015) | https://bioconductor.org/packages/release/bioc/citations/tximport/citation.html |
| Install | `BiocManager::install("tximport")`; Bioconda `bioconductor-tximport` (newest **1.38.2**, lags) | [AC] |
| osx-arm64 | Bioconda build is `noarch` | [AC] |

### DESeq2 (Bioconductor)

| Field | Value | Source |
|---|---|---|
| What it does | Differential expression for count data using a negative binomial GLM with shrinkage estimation. | https://bioconductor.org/packages/release/bioc/html/DESeq2.html |
| Input -> output | Count matrix (or tximport list / SummarizedExperiment) + sample table + design formula -> `DESeqDataSet` -> results table (log2 fold change, p-value, adjusted p-value per gene) | package page; output columns **not re-checked** |
| Current release | **1.54.0**, Bioconductor 3.24 (2026-11-23) | [BIOC-VIEWS] |
| Language | R + C++ (Rcpp/RcppArmadillo) | package page "Linking To" |
| License | LGPL (>= 3) | [BIOC-VIEWS] |
| Maintenance | Active. 1.54.0 news: new vignette FAQ "DESeq2 fits fixed effects only; pointers to limma-voom with duplicateCorrelation and variancePartition's dream for mixed models" | [BIOC-3.24] |
| Docs | https://bioconductor.org/packages/DESeq2/ (vignette "Analyzing RNA-seq data with DESeq2") | — |
| Repo | https://github.com/thelovelab/DESeq2 | [BIOC-VIEWS] |
| Paper DOI | 10.1186/s13059-014-0550-8 (Love, Huber, Anders 2014) | https://bioconductor.org/packages/release/bioc/citations/DESeq2/citation.html |
| Install | `BiocManager::install("DESeq2")`; Bioconda `bioconductor-deseq2` (newest **1.50.2**, lags) | [AC] |
| osx-arm64 | Yes (Bioconda 1.50.2); Bioconductor also ships macOS sonoma-arm64 binaries | [AC]; package page |

### edgeR (Bioconductor)

| Field | Value | Source |
|---|---|---|
| What it does | Differential analysis of sequencing count data (negative binomial GLMs, quasi-likelihood tests). | [BIOC-VIEWS] Title "Empirical Analysis of Digital Gene Expression Data in R" |
| Input -> output | Count matrix + group/design -> `DGEList` -> fitted model -> table of top genes (logFC, logCPM, F/LR, PValue, FDR) | **UNVERIFIED detail** (user guide not opened) |
| Current release | **5.0.0** (NEWS dated 2026-11-25), Bioconductor 3.24 — **major version bump** | [BIOC-VIEWS]; [BIOC-3.24] |
| Language | R + C | [BIOC-3.24] (C kernels) |
| License | GPL (>= 2) | [BIOC-VIEWS] |
| Maintenance | Active. 5.0.0: C kernels parallelized with OpenMP (`nthreads`, `options(edgeR.nthreads=)`, default 1 so results unchanged); **`voomLmFit()` removed from edgeR, now in limma**; new `binQLFit()`/`binQLFTest()` | [BIOC-3.24] |
| Docs | https://bioconductor.org/packages/edgeR/ ; https://bioinf.wehi.edu.au/edgeR | [BIOC-VIEWS] |
| Repo | https://github.com/SmythLab/edgeR | [BIOC-VIEWS] |
| Paper DOI | Bioc citation page lists first: 10.1093/nar/gkaf018 (Chen et al. 2025, "edgeR v4…", NAR 53(2)) | https://bioconductor.org/packages/release/bioc/citations/edgeR/citation.html |
| Install | `BiocManager::install("edgeR")`; Bioconda `bioconductor-edger` (newest **4.10.7**, lags) | [AC] |
| osx-arm64 | Yes (Bioconda 4.10.7) | [AC] |

### limma (Bioconductor)

| Field | Value | Source |
|---|---|---|
| What it does | Linear models with empirical Bayes moderation for microarray and omics data; RNA-seq via voom. | [BIOC-VIEWS] Title "Linear Models for Microarray and Omics Data" |
| Input -> output | Expression matrix (or counts via `voom`/`voomLmFit`) + design matrix -> `MArrayLM` fit -> `topTable` results table | function names from [BIOC-3.24] news; table layout **not re-checked** |
| Current release | **4.0.0** (NEWS dated 2026-10-30), Bioconductor 3.24 — **major version bump** | [BIOC-VIEWS]; [BIOC-3.24] |
| Language | R + C | [BIOC-3.24] (new C routine `poisfit`) |
| License | GPL (>= 2) | [BIOC-VIEWS] |
| Maintenance | Active. 4.0.0: `voomLmFit()` moved here from edgeR; voom/voomWithQualityWeights help pages now point users to `voomLmFit`; new `contrasts` argument for `voomLmFit()`, `lmFit()` | [BIOC-3.24] |
| Docs | https://bioconductor.org/packages/limma/ ; https://bioinf.wehi.edu.au/limma/ | [BIOC-VIEWS] |
| Repo | https://github.com/SmythLab/limma | [BIOC-VIEWS] |
| Paper DOI | 10.1093/nar/gkv007 (Ritchie et al. 2015) | https://bioconductor.org/packages/release/bioc/citations/limma/citation.html |
| Install | `BiocManager::install("limma")`; Bioconda `bioconductor-limma` (newest **3.68.5**, lags) | [AC] |
| osx-arm64 | Yes (Bioconda 3.68.5) | [AC] |

---

### Seurat (CRAN)

| Field | Value | Source |
|---|---|---|
| What it does | R toolkit for single-cell (and spatial) genomics: QC, normalization, clustering, integration, visualization. | https://cran.r-project.org/package=Seurat ; https://satijalab.org/seurat |
| Input -> output | Count matrix (e.g. 10x `filtered_feature_bc_matrix`) -> `Seurat` object -> clusters, embeddings, marker tables | **UNVERIFIED detail** (vignettes not opened) |
| Current release | **6.0.1**, CRAN published 2026-11-26 (GitHub release v6.0.1 2026-11-30) — **Seurat v6** | https://cran.r-project.org/web/packages/Seurat/index.html ; [GH-rel] satijalab/seurat |
| Language | R (+ C++) | — |
| License | MIT + file LICENSE (LICENSE: "YEAR: 2021, COPYRIGHT HOLDER: Seurat authors") | CRAN page; https://github.com/satijalab/seurat/blob/main/LICENSE |
| Maintenance | Active; maintainer Rahul Satija | CRAN page |
| Docs | https://satijalab.org/seurat | CRAN URL field |
| Repo | https://github.com/satijalab/seurat | CRAN URL field |
| Paper DOI | CRAN citation page lists several; v5: 10.1038/s41587-023-01767-y (Hao et al. 2023/2024); **new 2026**: 10.1016/j.cell.2026.10.018 (Jiang et al., "Reconstructing developmental and disease progression with sample-level embeddings", Cell); older 10.1016/j.cell.2021.04.048, 10.1016/j.cell.2019.05.031, 10.1038/nbt.4096, 10.1038/nbt.3192. Which one the v6 docs ask for first: **not checked** | https://cran.r-project.org/web/packages/Seurat/citation.html |
| Install | `install.packages("Seurat")` (CRAN). conda-forge `r-seurat` newest **5.5.1** (lags v6); Bioconda `r-seurat` is stale (3.0.2, 2019) | CRAN; [AC] |
| osx-arm64 | conda-forge 5.5.1: yes. CRAN arm64 binary for 6.0.1: **not checked** | [AC] |

### scanpy (PyPI)

| Field | Value | Source |
|---|---|---|
| What it does | "Single-Cell Analysis in Python"; scales to more than one million cells. | https://github.com/scverse/scanpy/blob/main/README.md |
| Input -> output | `AnnData` object (e.g. read from `.h5ad` or 10x files) -> `AnnData` with QC metrics, embeddings, clusters, DE results; plots via `scanpy.pl` | **UNVERIFIED detail** |
| Current release | **1.13.0**, 2026-11-13 | https://pypi.org/pypi/scanpy/json ; [GH-rel] |
| Language | Python; **`requires-python = ">=3.13"`** | pyproject.toml https://github.com/scverse/scanpy/blob/main/pyproject.toml ; PyPI |
| License | BSD-3-Clause | PyPI `license_expression`; pyproject |
| Maintenance | Active (scverse) | — |
| Docs | https://scanpy.scverse.org/ (PyPI "Documentation") ; homepage https://scanpy.org | PyPI project_urls |
| Repo | https://github.com/scverse/scanpy | — |
| Paper DOI | 10.1186/s13059-017-1382-0 (Wolf, Angerer, Theis 2018, Genome Biol); scverse: 10.1038/s41587-023-01733-8 | README |
| Install | `pip install scanpy` (PyPI); conda-forge `scanpy` 1.13.0 (`noarch`). Bioconda `scanpy` is stale (1.7.2, 2021): use conda-forge | PyPI; [AC] |
| osx-arm64 | conda-forge build is `noarch` | [AC] |

### Biopython (PyPI)

| Field | Value | Source |
|---|---|---|
| What it does | Python library of tools for computational molecular biology: sequence I/O (`Bio.SeqIO`), alignments, Entrez, PDB, etc. | https://github.com/biopython/biopython/blob/master/README.rst |
| Input -> output | Sequence files (FASTA, GenBank, FASTQ, …) -> Python `SeqRecord` objects (and back to files) | **module list not re-checked** |
| Current release | **1.88**, 2026-08-06 (PyPI upload) | https://pypi.org/pypi/biopython/json |
| Language | Python (+ C extensions); PyPI `requires_python >=3.10`; README tests 3.10–3.14 and 3.15 RC, recommends 3.13 | PyPI; README |
| License | "Biopython License Agreement" (some files dual-licensed with BSD 3-Clause; "intention of later offering all of Biopython under this dual licensing"). PyPI: `LicenseRef-Biopython-License-Agreement` | https://github.com/biopython/biopython/blob/master/LICENSE.rst ; PyPI |
| Maintenance | Active; repo pushed 2026-11-27. Releases are tags (`biopython-188`), not GitHub Releases | https://api.github.com/repos/biopython/biopython/tags |
| Docs | https://biopython.org/wiki/Documentation | PyPI project_urls |
| Repo | https://github.com/biopython/biopython | — |
| Paper DOI | 10.1093/bioinformatics/btp163 (Cock et al. 2009) | README |
| Install | `pip install biopython`; conda-forge `biopython` 1.88 | PyPI; [AC] |
| osx-arm64 | Yes (conda-forge 1.88) | [AC] |

### pysam (PyPI)

| Field | Value | Source |
|---|---|---|
| What it does | "python module for reading and manipulating files in the SAM/BAM format"; "lightweight wrapper of the samtools C-API" plus tabix (and VCF/BCF via htslib). | https://github.com/pysam-developers/pysam/blob/master/README.rst |
| Input -> output | SAM/BAM/CRAM, VCF/BCF, tabix-indexed files -> Python objects (`AlignmentFile`, `VariantFile`, …) and back | README; class names **not re-checked** |
| Current release | **0.24.1**, 2026-09-07; wraps htslib-1.25, samtools-1.25, bcftools-1.25 | PyPI https://pypi.org/pypi/pysam/json ; [GH-rel]; README |
| Language | Cython / C (Python ≥3.9) | GitHub language; PyPI |
| License | MIT | PyPI; GitHub |
| Maintenance | Active | — |
| Docs | https://pysam.readthedocs.io/ | PyPI project_urls |
| Repo | https://github.com/pysam-developers/pysam | — |
| Paper | **not stated** (no pysam paper; README cites Li 2009 for the SAM format) | README |
| Install | README: "Installation through bioconda is the recommended way to install pysam"; Bioconda `pysam` 0.24.1; also PyPI | README; [AC] |
| osx-arm64 | Yes (0.24.1) | [AC] |

---

### Things NOT verified (summary)

- GATK citation article and HaplotypeCaller web page (Cloudflare 403); used repo javadoc instead.
- BLAST+ manual NBK279690 and release notes NBK131777 (reCAPTCHA); BLAST+ DOI 10.1186/1471-2105-10-421 and Trinity DOI 10.1038/nbt.1883 are from memory, not printed on the official pages reached.
- Exact output object/column details for tximport, edgeR, limma, Seurat, scanpy, Biopython, pysam (package pages read; vignettes not opened).
- SPAdes output file names; BLAST output format list; IGV supported formats.
- CRAN macOS arm64 binary for Seurat 6.0.1.

## DOI checks added afterwards (scite, 2026-11-30)

Verified (title and year match; no editorial notices): BLAST+
`10.1186/1471-2105-10-421` (2009); Trinity `10.1038/nbt.1883` (2011);
NanoPack2 `10.1093/bioinformatics/btad311` (2023); Trimmomatic 2026
`10.1093/bioinformatics/btag331`; fastp 1.0 `10.1002/imt2.70078`
(2025); StringTie3 `10.1038/s41592-026-03080-3` (2026); minimap2
`10.1093/bioinformatics/bty191` (2018). DIAMOND
`10.1038/s41592-026-03030-z` is *DIAMOND DeepClust* (clustering, 2026),
not the paper to cite for DIAMOND searches in general.
