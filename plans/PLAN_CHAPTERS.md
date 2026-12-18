---
title: "Computing for Bioinformatics — Chapter Plan"
subtitle: "Draft structure: parts, chapters, topics. Not an outline yet."
date: 2026-11-13
format:
  html:
    toc: true
    toc-depth: 3
    embed-resources: true
---

**Status:** draft for review. Each chapter lists topics only; full chapter
outlines come later. Revised 2026-11-12 after `PLAN_CHAPTERS_codex_review.md`:
Part I shortened, Languages moved before Formats, nf-core before Nextflow
authoring, Trees & clusters dropped, routine troubleshooting / ID checks /
provenance added inside existing chapters. Revised 2026-11-13 after
`PLAN_CHAPTERS_review_agy.md`: core/overview/optional label on every
chapter, scope notes for Parts IV and VII, HPC quota and cache pitfalls.
Revised 2026-11-13: number types made explicit in Chapters 12–15 and 36
(integer vs float, booleans from conditions, `0.1 + 0.2 == 0.3`).
Revised 2026-11-17: running-dataset description corrected (Chapter 3
plan): original study, nf-core test fixture, and the book's own files
kept apart. Revised 2026-11-19 (Chapter 8 plan): Chapter 8 adds reading
a supplied script line by line and a short debugging section (`bash -x`,
ShellCheck); Chapter 34 keeps debugging and linting in depth.
Revised 2026-11-19 (Chapter 9 plan): Chapter 9 adds `ssh host command`
and the host-key warning, connection sharing (`ControlMaster`), and
moving the project to the cluster.
Revised 2026-11-23 (Chapter 10 plan, checked on Ceres, Atlas, and
Nova): Chapter 10 adds partitions, accounts, and QOS; node-local
temporary space as a fourth storage tier; why jobs wait or fail
(pending reasons, out of memory, time limit); chains of jobs
(dependencies, overview); and connecting to a held compute node
(`ProxyJump`, completing Chapter 9). Topics in the chapter's order.
Revised 2026-11-24 (Chapter 11 plan, after its Codex review): Chapter
11 opens with what runs when you type a command (launcher, runtime,
implementation) and platforms (why the environment is reinstalled on
each machine); adds Go, one read count in three languages, tools vs
packages vs runtimes, and Java's `-Xmx`; the build from source is a
captured example with an optional run. Topics in the chapter's order.
Revised 2026-11-29 (`appendix_b.md`): Appendix B, Common software
packages, confirmed: landscape tables of tools by task and eight tool
cards, generated from `tools.yml`; revised after its Codex review.
Revised 2026-12-10 (Chapter 15 plan, agreed after its Codex review
and Austin's decisions): "Candidate template chapter" dropped (series
`PLAN.md` §8 item 3 superseded); Chapter 15 adds files that break the
four-line pattern, a stale index and an indexed shared reference, what
names, lengths, and digests can prove, the two average qualities,
format-aware mate checks, and a supplied FASTQ check script; R | Python
tabsets read records (Biostrings joins the book environment, with
pixi's post-link setting). Topics in the chapter's order.
Revised 2026-12-13 (Chapter 17 plan; chapter drafted 2026-12-14): coordinates
move first and GTF before BED; adds GFF3 beside GTF, a real BED and a
real VCF from the running dataset, indel normalization, every index
file in one table, a supplied annotation check script, and R | Python
tabsets (bedtools, bcftools, rtracklayer, VariantAnnotation, and
pyranges1 join the book environment). Topics in the chapter's order.

**Guiding idea:** most readers will work on a Linux HPC cluster (SCINet
Ceres/Atlas, ISU Nova, and similar), with a laptop for editing, small
analyses (e.g., a small DESeq2 run), and collecting data. Teach Linux first;
mention macOS and Windows only where they differ.

**Audience boundary:** readers mostly *use* existing tools, packages, and
pipelines. Using code (calling functions, adapting a supplied script, reading
an error, checking inputs) is taught throughout, where it is needed.
Developing code (writing reusable functions, debuggers, automated tests) is
optional and lives in Part VIII.

## Conventions for every chapter

- **Primary setup [decided]:** one book environment with **pixi**, installed
  in Chapter 2, and **VS Code** as the primary editor, connected to a cluster by the
  site's supported route (Remote-SSH, a VS Code tunnel, or Open OnDemand).
  Alternatives (Conda, uv, renv/rv, RStudio, Positron, Jupyter) appear in
  compact comparisons, not as choices readers must make before continuing.
  On a managed cluster, say when the site's modules/containers replace it.
- **Labels:** every chapter heading carries one label, so readers know
  what to work through now and what to keep as reference for later:
  - **core**: work through it, with exercises. The core chapters together
    form the first-pass path (about 24 chapters), shown in the preface.
  - **overview**: read for understanding and recognition; no required
    exercises. Explains why tools behave as they do.
  - **optional**: reference for later, when a reader needs it (scale,
    writing code, other platforms).

  A mixed chapter marks its overview or optional sections inline.
- **Outcome and check:** each chapter states one practical outcome and one
  check readers can perform themselves. Early exercises ask readers to run,
  inspect, and adapt supplied examples, not to write from a blank file.
- **Where commands run:** label every command as laptop, login node, or
  compute node.
- **No cluster required:** readers without cluster access can complete the
  small local examples and read captured HPC output. SCINet/Nova details go
  in site-specific notes.
- **Data:** toy examples small enough to check by hand, plus one running
  dataset **[decided]**: the yeast (*S. cerevisiae*) RNA-seq test data of
  nf-core/rnaseq, from the `rnaseq` branch of `nf-core/test-datasets`.
  Kept apart at three levels (corrected 2026-11-17):
  - **Original study:** GEO GSE110004 (Wu et al. 2018, *Mol Cell*,
    doi:10.1016/j.molcel.2018.10.018): total and poly(A) RNA-seq (about
    45 million 101 bp stranded paired-end reads per library) and TSS-seq.
  - **nf-core test fixture:** `samplesheet/v3.10/samplesheet_test.csv`:
    5 sample labels (`WT_REP1`, `WT_REP2`, `RAP1_UNINDUCED_REP1`,
    `RAP1_UNINDUCED_REP2`, `RAP1_IAA_30M_REP1`) over 7 runs, each
    sub-sampled to 50,000 reads (pairs, for paired runs); 4 runs are used
    paired-end and 3 single-end; `WT_REP1` and `RAP1_UNINDUCED_REP2`
    have two runs each. The grouping is for testing the pipeline: ENA
    lists the 7 runs as 7 different biological samples (GSM2879618–24:
    wild type ×3, Rap1-AID uninduced ×3, induced 30 min ×1), all
    paired-end (checked 2026-11-17). Reference: yeast chromosome I only
    (R64-1-1).
  - **The book's own files:** run SRR6357070 (`WT_REP1`, paired,
    50,000 read pairs), from Chapter 1 on; more of the fixture when a
    chapter needs it.

  Computing runs and checks it; biological interpretation (the samples'
  conditions) stays in Transcriptomics. Separate tiny files for formats
  and algorithms the running dataset does not illustrate (e.g., BAM, VCF).
- **Recurring project:** a small reproducible project started in Chapter 3
  and improved as skills appear: input provenance, metadata, scripts or
  workflow config, environment info, logs, rendered summary.
- **Further reading:** annotated, each pick with a purpose. Recurring
  anchors: Shotts, *The Linux Command Line*; Software Carpentry, *The Unix
  Shell*; official Nextflow training.

---

## Part I — Getting set up

Short: get readers to a first successful command quickly.

### 1. Orientation: computers and where you compute [core]

- CPU, cores vs threads; RAM vs disk; I/O as the usual bottleneck
- Typical data sizes (FASTQ, BAM, VCF, count matrix)
- macOS, Windows, Linux; Linux distributions briefly (callout table:
  Debian and Red Hat families, `apt` vs `dnf`; full section in Chapter 7)
- Laptop vs HPC cluster vs cloud: what runs where
- Windows: WSL2; macOS: Terminal, Homebrew
- Getting an account on SCINet / a university cluster
- Guided first session: open a terminal, look at a small FASTQ file, save a
  one-line summary (commands explained in Part II)

### 2. Book setup and editors [core]

- Install pixi and the book environment; run a first example
- Reading a version number: major.minor.patch (Semantic Versioning),
  what before 1.0.0 means, and why `pixi.toml` pins `3.12.*` and
  `<0.12`; real changes (STAR, Salmon, DESeq2) and why the book pins
  versions; depth in Chapter 23
- VS Code as the primary editor; reaching a cluster by the site's route
  (Remote-SSH, tunnel, or Open OnDemand)
- Just enough SSH to connect to a cluster (full treatment in Chapter 9)
- Pitfall: some clusters restrict the VS Code server on login nodes; fall
  back to Open OnDemand or a compute-node session
- nano and vim basics for editing on a server
- Reference table: RStudio / Positron, Jupyter, Quarto, Open OnDemand
- Other ways to install software (reference): pip/venv, uv, renv, rv,
  conda/mamba, modules, containers, Homebrew; what each installs and
  whether it writes a lockfile; why the book uses pixi

### 3. Organizing projects and data [core]

- Project folder structure (`src/`, `data/`, `results/`, …)
- File and script naming (`00_`, `01_`, …; no spaces)
- Raw data is read-only; link shared lab data and references into a project
  (symlinks) rather than copying them
- Checksums (`md5sum`) for raw data
- Backups (3-2-1); scratch is not a backup
- Sample sheets and metadata as first-class files
- Provenance: link each output to input accessions/checksums, reference
  release, software or pipeline version, parameters, and logs
- READMEs and a lab-notebook habit
- FAIR principles (brief)
- Start the recurring project

### 4. Getting help [core]

- `--help`, `man` pages, tool documentation
- Routine troubleshooting: read the error or warning; find the log; check
  paths, inputs, and requested resources; know when to ask
- Reading a methods section to find tools, versions, parameters
- Searching well; Biostars, Bioconductor support site
- Asking for help: code, complete messages, session info; a minimal
  reproducible example
- Using AI coding assistants responsibly (verify output; no data or
  credentials pasted in)
- GitHub issues covered later (Part V)

---

## Part II — The Linux command line

### 5. Shell basics [core]

- What a shell is; bash
- Filesystem tree, paths (absolute vs relative), home directory
- Navigating, creating, copying, moving, deleting
- Symbolic links (`ln -s`)
- Wildcards and tab completion; quoting paths
- Finding files (`find`)
- Viewing files: `cat`, `less`, `head`, `tail`
- Command history and shortcuts

### 6. Text tools and pipes [core]

- Pipes and redirection; standard output vs standard error
- `>` overwrites: destructive redirection
- `grep`, `cut`, `sort`, `uniq`, `wc`
- `sed` and `awk` basics
- Regular expressions (shared across shell, R, Python)
- Working with compressed files (`zcat`, `gzip`)

### 7. The Linux system [core]

- Users, groups, permissions, `chmod`
- Executable files and shebang lines
- `PATH` and environment variables
- `.bashrc` vs `.bash_profile`
- Processes: `ps`, `top`; interrupting (Ctrl-C) and `kill`
- Disk usage: `df`, `du`
- GNU (Linux) vs BSD (macOS) tools
- Linux distributions: `/etc/os-release`; kernel + GNU; the Debian,
  Red Hat, and SUSE families and independents (history in brief,
  CentOS → Rocky/Alma, `el9`); package managers (`apt`, `dnf`/`yum`,
  `zypper`, `pacman`, `apk`); when the difference matters
- Line endings (LF vs CRLF)

### 8. Shell scripts [core]

- Variables, quoting, loops, conditionals
- Script arguments
- `set -euo pipefail`: what it catches and what it does not
- Logging output and errors
- Numbered scripts as a simple pipeline
- Reading a supplied script line by line (Chapter 3's); finding bugs
  with `bash -x` and ShellCheck (more in Chapter 34)
- Minimal git routine for saved scripts: check changes, commit, recover a
  previous version (full treatment in Chapter 21)

### 9. Working remotely [core]

- Running one command over SSH (`ssh host command`); the "host key
  changed" warning
- SSH and SSH keys; `~/.ssh/config`; jump hosts (`ProxyJump`)
- Connection sharing (`ControlMaster`) so one sign-in serves many
  connections
- tmux / screen so work survives a dropped connection
- Moving data: `scp`, `rsync`, Globus, through the site's data transfer
  node (DTN), not the login node (Nova `novadtn`; SCINet `ceres-dtn`,
  `atlas-dtn`)
- Checksums to confirm a transfer
- Moving the project to the cluster: copy files, reinstall the
  environment, recreate links (Chapter 3's three steps)

### 10. HPC and SLURM [core]

- Cluster anatomy: login vs compute nodes; partitions, accounts, QOS,
  and each site's defaults and time limits (`sinfo`, `scontrol show
  partition`)
- Storage tiers: home, project, scratch, and node-local temporary space
  (`$TMPDIR`); quotas (site quota command) and purges
- File-count (inode) quotas: millions of small files (a Nextflow `work/`
  directory, environments in `$HOME`) can fill an account that has bytes
  to spare
- Environment modules (`module load`, Lmod) beside the book's pixi
  environment
- Interactive jobs (`srun --pty`, `salloc`); connecting to a node you
  hold (`ProxyJump`, completing Chapter 9) and giving it back
- A running process vs a submitted job
- `sbatch` scripts that wrap Chapter 8's scripts; resource requests
  (CPUs, memory, time; passing the CPU count to the tool)
- Why jobs wait or fail: pending reasons, out of memory, time limit,
  missing file
- Estimating memory, time, and disk for a job; measuring a real one
  (`sacct`, `seff` where the site has it)
- Monitoring and cancelling (`squeue`, `scancel`)
- Job arrays
- Chains of jobs (dependencies) [overview]
- GPU partitions [overview, brief]
- Etiquette: no heavy work on login nodes

---

## Part III — Languages

Goal: readers recognize and adapt a small script in both R and Python;
sustained practice in one is a fine first pass. Calling functions is core;
writing them is Part VIII.

### 11. The language landscape [overview]

- What runs when you type a command: script or native executable
  (`file`, the shebang); launcher vs runtime vs implementation
- Platforms: OS, CPU, and libraries; why the environment is
  reinstalled, not copied (pixi's `platforms`)
- Bash as glue for running tools
- R and Python: who uses which, and for what; one read count in three
  languages (on one known file); tools, packages, and runtimes;
  where packages come from; the series' division of labor
- What your tools are written in (C/C++, Java, Rust, Go) and what it
  means for running them (Java's `-Xmx` vs the job's `--mem`)
- Building tools from source (`make`, `cmake`) briefly: a captured
  tiny build (optional to run); package, module, or container first
- Julia (brief) and Perl as history; Groovy, SQL, Fortran in passing

### 12. R essentials [core]

- Running R scripts vs interactive work
- Objects and assignment; calling a function, changing a named argument,
  saving the result
- Types: strings, numbers, logicals, missing values (`NA`)
  - Integer vs double: counts are whole numbers; DESeq2 stops with "some
    values in assay are not integers" if given decimal (estimated) counts
  - Logicals come from conditions (`padj < 0.05`) and select rows
  - Floating-point surprise: `0.1 + 0.2 == 0.3` is `FALSE`; computed
    decimals often need a tolerance (`isTRUE(all.equal(x, y))`); `==`
    is right for IDs, logicals, and whole counts (why: Chapter 36)
- Vectors, lists, matrices, data frames
- Selecting rows/columns; filtering with a condition; checking dimensions
  and sample names
- Packages: CRAN and Bioconductor; reading a vignette
- Base R vs tidyverse
- Running a supplied script: adjust paths, filenames, documented settings
- Reading an error; restart and run from a clean session
- Reading files and making a quick plot; rendering one small Quarto report
- Also (from the chapter plan): R in VS Code (`r.rterm`/`r.rpath`,
  `languageserver`); `colSums()`/`rowSums()`; `NA` inside a filter;
  `pkg::fun()` and what `library()` does; R and cores on a cluster; an
  R script as a SLURM job (optional); `sessionInfo()` and `reprex`

### 13. Python essentials [core]

- Running Python scripts vs interactive work
- Objects and assignment; calling a function with keyword arguments
- Types: strings, numbers, booleans, missing values (`None`, `NaN`)
  - `int` vs `float`: counts are whole numbers; a single missing value
    (`NaN`) turns a pandas count column into floats
  - Booleans come from conditions (`padj < 0.05`) and select rows
  - Floating-point surprise: `0.1 + 0.2 == 0.3` is `False`; compare
    computed decimals with a tolerance (`math.isclose()`; `numpy.isclose()`
    with care for small numbers); `==` for counts, IDs, and thresholds
    (why: Chapter 36)
- Lists, dicts, data frames (pandas / polars)
- Selecting and filtering; checking shape and sample names
- Packages: PyPI and Bioconda
- Biopython and pysam (brief)
- Running a supplied script; reading a traceback for the line that failed
- Reading files and making a quick plot
- Also (from the chapter plan): which Python is running
  (`sys.executable`); VS Code (`python.defaultInterpreterPath`, `# %%`
  cells, notebooks); package managers compared (reference); control
  flow to read a script; filtering with NaN and saving a table; the
  same answer two ways (GTF feature counts); Python on the cluster
  (optional)

---

## Part IV — Data, formats, and references

Use format-aware tools for structured biological data. Focus on file
anatomy, coordinates, indexing, and safe manipulation; read QC, trimming,
alignment, and variant calling belong to the Genomics book (series
`PLAN.md`: shared material has one owner). mzML: a short recognition box
linking to the Proteomics & Metabolomics book.

### 14. Tabular data [core]

- CSV vs TSV; why bioinformatics uses tabs
- Tidy data
- Spreadsheet pitfalls (gene names turned into dates)
- Identifiers as text; missing or duplicate sample IDs
- Check column types after reading: IDs read as numbers lose leading
  zeros; one stray text value turns a numeric column into text
- Joining counts to metadata: unmatched rows, row multiplication, order
- Missing value vs zero
- Reading and writing tables in R and Python, including gzipped files
- Also (from the chapter plan, agreed 2026-12-10): quoting, CRLF, and
  the byte order mark (what `cut` and `while read` cannot do); readers'
  differing defaults (readr, base R, pandas) and choosing missing-value
  tokens; exact vs conflicting duplicates and the table vs the files
  on disk; missing keys and repeated keys as separate join checks;
  lining metadata up with a count matrix; a shell-readable TSV
  (reserved `NA` marker); supplied scripts `src/06_run_table.R` and
  `src/06_run_table.py` writing the same checked run table; R | Python
  tabsets throughout

### 15. Sequence formats: FASTA and FASTQ [core]

- FASTA structure: header (ID and description), wrapped sequence
  lines, `N`, soft-masking; reading records in R (Biostrings) and Python
  (Biopython); pixi's post-link setting for Biostrings
- The `.fai` index: its columns and byte offsets, a region by name and
  coordinates, a stale index; plain gzip vs `bgzip`; indexing the shared
  reference once, as a checked install
- Which reference? Assemblies, accessions, and releases; chromosome
  naming (`chr1` vs `1`, `I` / `chrI` / `NC_001133.9`); names missing
  from the reference; what names, lengths, and sequence digests can and
  cannot prove; release choice and downloads in Chapter 20
- FASTQ structure: the four parts, header conventions, files that break
  the four-line pattern (wrapped records, `@` as a quality character)
- Quality scores and Phred encoding (ASCII basics here only): every
  character is stored as a number; quality = character code − 33, so `B`
  is 33 and `F` is 37 (the characters in Chapter 1's file); Q = −10
  log₁₀ p; binned qualities; old encodings, ruled out from the
  alphabet, known from provenance
- Two average qualities (mean of scores vs score of mean error
  probability), both right
- Paired-end files: mates in the same order, checked by ID; `/1` `/2`
  suffixes; single-end runs; re-pairing
- Checking files before trusting them: what `gzip -t`, `seqkit`, and
  checksums do and do not prove; a supplied check script
  (`src/07_check_fastq.sh`)
- Reads from the archives (first look): runs and their study/sample/
  experiment accessions; ENA's `filereport` and gzipped FASTQ checked
  against its MD5s; `.sra` files are not FASTQ (`prefetch`,
  `fasterq-dump`, shown, run in Chapter 20); SRA Lite's constant
  qualities

### 16. Alignment formats: SAM, BAM, CRAM [core]

- Where a BAM comes from: readers align `SRR6357070` to chromosome I
  with a supplied script (STAR, then samtools; `src/08_align.sh`, a
  `run_all.sh` step); the aligner stays a black box
- SAM fields and flags: the header and the eleven fields; FLAG bits;
  records vs reads vs pairs in `flagstat`
- CIGAR, MAPQ (each aligner's own scale), and tags; a region returns
  every record that overlaps it
- BAM and CRAM: binary and compressed; CRAM needs its exact reference
- `samtools` basics
- Sorting and indexing (`.bai`)
- A BAM, its index, and its reference must stay matched: what
  `quickcheck` does and does not prove; a stale index; chromosome
  names; a pipeline's header (`@PG`, an extra `@SQ`)
- Reading a BAM in code: Rsamtools or pysam (R | Python tabset)
- Sorting on a cluster (extension): memory per thread, temporary files

### 17. Intervals, annotation, and variants [core]

- 0-based vs 1-based coordinates, shown on a tiny interval (a 10-base
  toy) and a real start codon; who counts which way (formats, region
  strings, R, Python)
- GTF and GFF3: the nine columns, attributes read by a parser, the
  feature hierarchy, a two-exon transcript (span vs spliced length);
  the fixture's gffread-made GFF3 beside the GTF
- BED: columns, a real BED from the fixture, GTF to BED without an
  off-by-one, sorting intervals; checked against a region string
- `bedtools` basics: `intersect`, `merge`, `complement`, `getfasta`;
  mismatched chromosome names give zero overlaps and exit 0
- VCF structure: header, fixed columns, genotypes, indels and their
  padding base, normalization (`bcftools norm`); a toy VCF and a real
  one called from Chapter 16's BAM (caller as a black box); bcftools
  `view`/`query`
- `bgzip` and `tabix`: plain gzip vs BGZF, sorting rules, a stale
  index; every index file in one table
- A supplied script (`src/09_check_annotation.sh`) checks the GTF
  against the genome and writes an indexed transcript BED
- R | Python tabsets: rtracklayer, GenomicRanges, VariantAnnotation |
  pyranges1, pysam (the same interval prints 1-based in R, 0-based in
  Python)

### 18. Efficient data formats [overview]

- Text vs binary: magic numbers (`file`, `od`); what a text table loses
  (digits, types, leading zeros)
- R and Python native formats (`.rds`, pickle), for your own steps only
- Arrow and Parquet: types kept, columns read one at a time, an honest
  size comparison with gzipped text; Feather and folders of Parquet
  files briefly
- HDF5-based formats (e.g., `.h5ad`) briefly; which way round a matrix is
- Choosing a format: who reads it next, how big, how long it must last

### 19. Databases (basics) [core]

- SQL on a file, before any database: DuckDB on the project's TSVs
- Core SQL: `SELECT`, `WHERE`, `ORDER BY`, `GROUP BY`; `NULL`
- What a relational database is: tables, types, keys (a small DuckDB
  database built from four project files)
- `JOIN` and `LEFT JOIN`, with Chapter 14's two checks (coverage,
  cardinality)
- SQL from R (DBI, dbplyr) and Python (duckdb); parameters; one writer;
  why a database file is not for sharing
- Querying Parquet files with DuckDB: filters pushed into the scan,
  row groups that can be skipped
- SQLite: loose types, `STRICT`, a silent wrong answer, indexes
- Where databases sit in bioinformatics (a `TxDb` is an SQLite file;
  annotation packages, Ensembl, UCSC)
- Databases on a cluster: threads, memory, temporary files, shared
  storage

### 20. Reference data and public repositories [core]

- Ensembl, NCBI, UCSC: where references come from; assembly vs
  annotation vs release (one assembly, R64-1-1, carries several
  annotations)
- Basic downloads with `curl` from a pinned release (Ensembl release
  116, the last numbered one; never `current_…`); `wget` compared in a table, not installed;
  verify the file (a provider's checksum is not always an MD5:
  Ensembl's `CHECKSUMS` hold `sum` output) and record its source
- Four downloads of one chromosome (Ensembl, UCSC, NCBI, the book's
  `genome.fa`): three names, different file checksums, the same
  per-sequence digest; `dna` / `dna_sm` / `dna_rm`
- Annotation releases: IDs that change between releases (a join that
  silently matches 3 of 124), two numbering schemes (Ensembl 116 =
  Ensembl Genomes 63), recording the source; a second
  shared reference (Ensembl 116 genome and GTF) installed beside the
  test one, not linked into the project
- Downloading reads: SRA, ENA, `fasterq-dump`, building on Chapter
  15 §10's first look; adds the SRA Toolkit (sra-tools) in its own
  pixi environment, `sra`, so readers run Chapter 15's `prefetch`/`fasterq-dump`
  listings; every run in a sample sheet, in a cluster job array (four
  small runs of PRJNA307609, in `ch20/jobs/`); what each route's
  checks prove; one source record per run
- NCBI Datasets (adds ncbi-datasets-cli), GEO (SuperSeries and
  SubSeries, from a paper's GSE to its runs; supplementary files are
  processed data)
- Programmatic access: Entrez (E-utilities), REST APIs (R | Python
  tabsets on Ensembl REST), biomaRt named with one optional R box
- Licenses and citation for public data

---

## Part V — Reproducibility

### 21. Version control with git [core]

- Why version control
- Repositories, commits, history (builds on Chapter 8's routine)
- `.gitignore`; keep data and secrets out of repos
- Branches and merging
- Undoing mistakes

### 22. GitHub and collaboration [core]

- Remotes: GitHub, GitLab, Bitbucket, Codeberg
- Issues; asking for help on a tool's repo
- Pull requests and code review (overview)
- Forks (overview)
- Licensing your code
- Archiving with Zenodo DOIs; citing software

### 23. Software environments [core]

- Why environments; dependency conflicts
- How the book's pixi environment works (set up in Chapter 2)
- Conda and Bioconda
- uv and `pyproject.toml`
- renv / rv for R
- Lockfiles
- Version numbers in depth (builds on Chapter 2's major.minor.patch):
  version constraints in `pixi.toml` (`*`, `3.12.*`, `>=0.11.0,<0.12`),
  what `pixi update` changes, reading release notes and changelogs
  before a major update, deprecation warnings, and projects that do not
  follow Semantic Versioning (Python, R, date-based versions)
- Why pin: reproducing results across years and machines (builds on
  Chapter 2's STAR, Salmon, and DESeq2 examples)
- Installing from GitHub: pin a tag or, better, a commit
  (`remotes::install_github("user/repo@<commit>")`,
  `pip install git+https://github.com/user/repo@<commit>`); lockfiles
  record it (renv, uv, pixi)
- Recording versions, parameters, and random seeds (provenance)
- HPC pitfall: package caches default to `$HOME` and fill its quota; move
  them to project storage

### 24. Containers [core]

- What a container is (vs a virtual machine)
- Docker
- Apptainer on HPC
- BioContainers and Seqera Containers
- Image caches on HPC (`APPTAINER_CACHEDIR`, Nextflow's image cache) on
  project or scratch storage, not `$HOME`
- Reading a container recipe: its base image (Ubuntu, Debian, Alpine,
  Rocky) and that distribution's package manager (`apt-get`, `apk`,
  `dnf`; Chapter 7)
- When to use containers vs environments

---

## Part VI — Workflows

Core outcome: run and check an existing pipeline. Writing workflows is
optional.

### 25. Why workflow managers [core]

- From numbered scripts to a workflow
- Dependencies and re-running only what changed
- Make basics
- Overview of workflow managers

### 26. Running nf-core pipelines [core]

- What nf-core and Nextflow are
- Running a pipeline: sample sheets, parameters, profiles, resources
- Running on SLURM
- Logs, the work directory, and `-resume` after a failure
- Reading the outputs (MultiQC)
- MultiQC and its alternatives (link to Appendix B)
- Choosing pipeline versions (releases use Semantic Versioning, Chapter 2; pin one with `-r`); recording and citing them

### 27. Writing Nextflow [optional]

- Processes and channels
- Config files and profiles
- Containers in Nextflow
- Reading and adjusting an existing workflow; a small workflow of your own

### 28. Other workflow systems [overview]

- Snakemake (brief)
- WDL / CWL (Terra, GATK)
- Galaxy as a no-code option

---

## Part VII — Algorithms

High-level ideas: use the tool, explain the idea, no proofs. Frame each idea
around what it explains for a tool user: a parameter, a resource cost, a
build step. Tool-specific detail (e.g., BLAST in depth) lives in the
Genomics and Transcriptomics books. Clustering belongs to Statistics for
Omics; implementation detail to a later Advanced algorithms book.

### 29. Thinking about algorithms [overview]

- Big-O intuition
- Sorting and binary search (why BAMs are sorted and indexed; why
  `samtools sort` needs memory and temp files; why an index makes region
  queries fast)
- Hash tables (k-mer counting)
- Time vs memory trade-offs

### 30. Sequence alignment [overview]

- Dynamic programming intuition
- Global (Needleman–Wunsch) vs local (Smith–Waterman)
- Scoring matrices and gap penalties
- BLAST: seed and extend; E-values vs bit scores; one basic command-line
  query and its tabular output (`-outfmt 6`)

### 31. Indexing genomes [overview]

- Why aligners need an index build step, and why it takes so much memory
  for large genomes
- k-mers
- Suffix arrays
- BWT and FM-index (BWA, Bowtie)
- Minimizers (minimap2)
- Pseudoalignment (brief): trading base-level alignment for speed; link to
  Transcriptomics

### 32. Graphs and assembly [overview]

- Graph basics; trees as graphs (phylogenetic trees mentioned only; full
  treatment in a later Advanced algorithms book)
- Overlap graphs vs de Bruijn graphs
- Why assembly is hard (repeats, errors)

### 33. Probabilistic methods [overview]

Four ideas met inside common tools, each tied to where readers meet it; no
derivations.

- Hidden Markov models (gene finding, profile HMMs, Pfam)
- Expectation–maximization (multi-mapping reads in Salmon / RSEM)
- Sketching: MinHash (Mash, sourmash)
- Bloom filters (k-mer tools)

---

## Part VIII — Advanced topics (optional)

### 34. Writing reusable analysis code [optional]

- Data structures (beyond vectors, lists, dicts)
- Writing functions: inputs, return values, unusual inputs
- Command-line scripts with arguments (argparse, optparse)
- Debugging: breakpoints, stepping through functions, call stacks
- Automated tests; checking results on toy data
- Style and linting

### 35. Performance and parallelism [optional]

- Thread flags: when more threads stop helping
- Embarrassingly parallel work; GNU parallel
- Vectorization in R and Python
- Profiling time and memory

### 36. Numbers and text encodings [optional]

- How integers and floating-point numbers are stored (bits, precision)
- Floating-point error: why `0.1 + 0.2 == 0.3` is false (set up in
  Chapters 12–13); comparing with a tolerance
- Integer overflow: R's integers stop at 2,147,483,647 (`.Machine$integer.max`);
  where large counts or genome coordinates meet such limits
- Log-space probabilities (introduced earlier where an example needs it)
- Text encodings beyond ASCII

### 37. GPU computing [optional]

- What GPUs are good at; what CUDA is
- When GPUs help in bioinformatics
- GPU tools (e.g., Parabricks, deep-learning tools)
- Requesting GPUs on SLURM

### 38. Cloud basics [optional]

- What cloud computing is
- Costs and egress; avoiding surprise bills
- Running pipelines in the cloud (AWS Batch, Seqera Platform, Terra)
- A cloud server: you are the administrator; choose its distribution and
  install system software with its package manager (Chapter 7)

---

## Appendices

### A. Cluster sites: SCINet and Nova [optional] (confirmed 2026-11-13)

Step-by-step site details, shared by Chapters 1, 9, and 10, so the
chapters stay site-neutral.

- Who can get an account and how to apply; how long approval takes
- Logging in: host names, multi-factor authentication, first login
- Storage areas, quotas, and what is backed up
- Data transfer nodes (Nova `novadtn`; SCINet `ceres-dtn`, `atlas-dtn`)
- Ceres vs Atlas: one comparison table (hosts, storage and quotas,
  OnDemand apps, hardware, location), checked against SCINet's pages
- Site software: modules, containers, and where pixi fits
- VS Code on each site: supported route (Open OnDemand VS Code Server,
  VS Code Tunnel app, Remote-SSH to compute nodes), ending sessions, moving
  the code-server folder out of `$HOME`
- Each site's own documentation and support contacts

### B. Common software packages [optional] (confirmed 2026-11-29)

A reference for recognising tools: what each does, its inputs and
outputs, when to use it, and where the series teaches it. Shared
topics keep their owners (QC, trimming, alignment, variants →
Genomics; quantification → Transcriptomics); this appendix links to
them. Plan: `appendix_b.md`.

- Where tools sit in an analysis: DNA and RNA paths with tools on each
  step
- Landscape tables by task (13): read QC, trimming, DNA aligners, RNA
  aligners, long reads, quantification, alignment QC, file utilities,
  variant callers, assemblers, similarity search, viewers, R/Python
  analysis packages
- Older names in methods sections: what to look for today, task by
  task
- Tool cards: FastQC, fastp, MultiQC, STAR, Salmon, samtools on the
  running dataset; minimap2 on a tiny long-read file; bcftools on a tiny
  VCF (separate pixi `tools` environment)
- How to judge a tool you have never seen
- Tables generated from `tools.yml` by a script into committed
  Markdown, shared with Chapter 11

### Candidates

- Setup checklist (install everything needed for the book)
- Command cheat sheets (shell, git, SLURM)
- Glossary

---

## Resolved questions

- Running dataset: yeast nf-core/rnaseq test data (see Conventions).
- Databases: stays in Part IV as a core chapter (ch. 19).
- Phylogenetic trees: mentioned in ch. 32 only; proper treatment belongs to
  the later Advanced algorithms book (series `PLAN.md` §5, "Later").

## Open questions

- None at the moment.
