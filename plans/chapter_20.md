---
title: "Chapter 20 — Reference data and public repositories"
subtitle: "Chapter plan · core · draft"
date: 2026-12-14
---

**Part:** IV — Data, formats, and references · **Label:** core ·
**Status:** chapter drafted 2026-12-15 (*As built* at the end);
plan 2026-12-14; first seven questions decided by Austin
2026-12-14 (*Decisions* near the end); Codex review 2026-12-15
(`chapter_20_codex_review.md`), each point re-checked the same day:
what was taken and what was not is under *Codex review* near the end.
Numbers marked *checked* were run on the Intel Mac on 2026-12-14 or
2026-12-15 against the live servers (Ensembl release 116, UCSC
`sacCer3`, NCBI E-utilities and Datasets, ENA, GEO), with seqkit 2.14.0
from the book environment and, for the tools this chapter adds, a
**scratch pixi environment** (sra-tools 3.4.1, ncbi-datasets-cli
18.42.0; osx-64) in a scratch folder, not the reader's folder. Anything
not run is *to check* and listed under *Checks to capture*.

Chapters 17 and 18 are drafted and the environment pair for Chapters
17–19 is published (`2026-12-14-ch17-19`). Chapter 19 was being drafted
on 2026-12-15 and raises `LAST_KNOWN` to 20. It is now
committed (`c3453a1`), so Chapter 20 can start.

**Final review 2026-12-15** (before drafting): the SRA
Toolkit moves to its own environment, `sra` (*Decisions* 8); all
findings are in the text and listed under *Final review* near the end.

**Code boxes follow the rules of 2026-12-11/12** (STYLE-GUIDE §6:
*Commands and their output*, *Comments in code*, *Where functions come
from*), with Chapter 15 as the model: a comment above each command
that needs one, a transcript where several commands print and belong
together, a split where the text has something to say between them,
no code annotations. Boxes written out below are in final form unless
marked *sketch*.

## From `PLAN_CHAPTERS.md`

- Ensembl, NCBI, UCSC: where references come from
- Basic downloads with `curl` / `wget`; verify the file and record its
  source
- Downloading reads: SRA, ENA, `fasterq-dump`, building on Chapter
  15 §10's first look; adds the SRA Toolkit (sra-tools) in its own
  environment, `sra`, so readers run Chapter 15's `prefetch`/`fasterq-dump`
  listings; every run of a study from a sample sheet, in a cluster job;
  recording each file's source
- NCBI Datasets, GEO
- Programmatic access (Entrez, biomaRt, REST APIs)
- Licenses and citation for public data

**Proposed additions** (inside existing topics; each one is a promise
made by a drafted chapter, or a fact found while checking):

- **Assembly vs annotation vs release** (§1, §4): one assembly
  (R64-1-1, `GCA_000146045.2`) carries several annotations. NCBI calls
  the same assembly `R64` and annotates it with "SGD R64-5-1"
  (released 2026-07-10); Ensembl's gene build was last updated 2018-10
  (*checked*). The release you download is a choice about the
  annotation as much as the genome.
- **Four downloads, one chromosome** (§3): Ensembl, UCSC, NCBI, and the
  book's own `genome.fa` hold the same chromosome I (same length, same
  per-sequence MD5, `6681ac2f…`), under three names (`I`, `chrI`,
  `NC_001133.9`), in files whose MD5s all differ (*checked*). Closes
  Chapter 15's promise to download the `dna` / `dna_sm` / `dna_rm`
  files; the soft-masked file's digest differs until it is uppercased.
- **A provider's checksum is not always an MD5** (§2): Ensembl's
  `CHECKSUMS` files hold the output of `sum` (a 16-bit BSD checksum and
  a block count: `33268 70` for chromosome I), UCSC's `md5sum.txt` and
  NCBI Datasets' `md5sum.txt` hold MD5s (*checked*).
- **Annotation IDs change between releases** (§4): the same gene's
  transcript is `YAL068C` in the nf-core test GTF, `YAL068C_mRNA` in
  Ensembl since release 94 (release 93 is bare), and `NM_001180043.1`
  in NCBI's GTF (*checked*). Joining the test GTF to Ensembl 116 on
  chromosome I, **3 of 124 transcript IDs match** (`YAR009C`,
  `YAR010C`, `YAR061W`: two transposable elements and a pseudogene,
  which got no suffix) and **123 of 124 gene IDs** do (*checked*).
- **Two numbering schemes** (§4): Ensembl release 116's yeast GTF is
  `Saccharomyces_cerevisiae.R64-1-1.63.gtf.gz`. The 63 is the
  **Ensembl Genomes** release (fungi, plants, …) published together
  with Ensembl 116; Ensembl Genomes' own FTP serves the same file name
  under `fungi/release-63/` (*checked*). Uncompressed it is
  byte-identical to release 115's `….115.gtf.gz`; the two `.gz` files
  have the same size and different MD5s (*checked*). Record the release
  folder and the file name.
- **116 is the last numbered release** (§2, §4): Ensembl's June 2026
  announcement calls it "the final release on the current Ensembl
  platforms"; the new site uses another versioning system (*checked*).
  One more reason to pin, and to keep your own copy.
- **`current_…` moves** (§2): `pub/current_fasta/` is a moving link;
  `pub/release-116/` stays (and `pub/current_gtf/` answered 404 on
  2026-12-14, while `pub/current/gtf/` works, *checked*).
- **GEO's supplementary files** (§5): GSE110004's supplementary tar is
  2.5 GB (`GSE110004_RAW.tar`, 98 bigWig tracks), listed in an 8.6 KB
  `filelist.txt` (*checked*): read the list before the tar. GEO holds
  processed files; the reads are in SRA/ENA (Chapter 15 exercise 7).
- **GSE110004 is a SuperSeries** (§5): the book's runs belong to its
  SubSeries **GSE107813** (BioProject PRJNA421472, SRP126328, 18 runs).
  GSE110004 has its own BioProject (PRJNA432544) and two more
  SubSeries, GSE110000 and GSE110003 (*checked* in GEO's family
  files). Chapter 15 paired GSE110004 with PRJNA421472 in its accession
  table and exercise 7; corrected there 2026-12-15, with a short
  paragraph on SuperSeries after the table.

`PLAN_CHAPTERS.md` and the chapter stub were updated to match on
2026-12-14, after the decisions.

## What this chapter builds on

Promises made by drafted chapters (each a `@sec-reference-data` link,
*checked* with `grep` 2026-12-14):

- **Chapter 3** (`03-organizing-projects.qmd`, lines 683 and 1211):
  "Which genome release to use is @sec-reference-data" (Chapter 15's
  split, applied); accessions and identifiers in provenance. The
  shared reference folder `~/bioinf-computing-shared/references/
  yeast_R64-1-1_test/` with `README.md` and `checksums.md5` is the
  model §4's new reference folder copies.
- **Chapter 4** (line 1250): public data are "files, not ours" —
  licenses and citation (§8). Chapter 4's plan: ENA records and their
  MD5s are Chapter 20.
- **Chapter 9**: downloads from the internet are Chapter 20; Chapter 9
  moved files between the reader's own machines (DTN, `rsync`,
  checksums). §6 says when a big download belongs on the DTN.
- **Chapter 10**: job arrays (`jobs/02_stats_array.sbatch`, one task
  per row of a table, `--dry-run`, `.tmp` then `mv`); compute nodes
  reach the internet on Ceres, Atlas (through a proxy), and Nova
  (Appendix A, *observed*). §6's download array uses the same form.
- **Chapter 15**, the main promise:
  - line 214: Ensembl's `dna`, `dna_sm`, `dna_rm` — "@sec-reference-data
    downloads them" (§3).
  - line 820: "Where to download a reference and how to choose a
    release are in @sec-reference-data" (§1, §4).
  - §10 (`sec-fasta-fastq-archives`): four listings labeled "Terminal
    (laptop, after Chapter 20)" use `pixi run -e sra prefetch`,
    `pixi run -e sra fasterq-dump`, `pixi run -e sra vdb-config`. **This chapter adds
    the `sra` environment so they run as printed** (§6), and "covers the rest:
    downloading every run of a study from a sample sheet, in a job on
    the cluster, and recording where each file came from" (§6).
  - Summary table rows: "names missing from a reference" and "a run's
    files and MD5s" point here; "`.sra` to FASTQ … (SRA Toolkit, from
    Chapter 20)".
  - Misconceptions `sra-file-is-fastq`,
    `downloaded-qualities-are-original` (revisited in §6);
    `checksum-proves-correct` already lists `20-reference-data` (§2,
    §3).
- **Chapter 17**: owns GTF/GFF3 anatomy; Chapter 20 owns *getting*
  annotations ("Ensembl's full GTF has [gene lines] … Chapter 20").
  §4 shows the gene lines in the downloaded file.
- **Chapter 18**: archives' file formats (bigWig, `.sra` in
  `tbl-ch18-formats`); §5 names bigWig in one line.
- **Appendix B**: Ensembl and UCSC rows in the viewers table link
  here; STAR's card links here for the genome download.

**Boundaries.**

- **Chapter 15** owns recognizing builds and names, `.fai`, digests,
  and the first look at ENA and `.sra`. Here: choosing a release,
  downloading it, checking it, recording it, and doing reads at scale.
  Chapter 15's commands are reused, not re-taught.
- **Chapter 17** owns GTF/GFF3 columns and attributes. Here a GTF is
  compared across sources by its IDs and counts only.
- **Chapter 19** owns SQL and annotation databases as tables; here
  annotation is fetched over HTTP (REST, BioMart, Entrez).
- **Chapter 23** owns environments; one paragraph says the new tools
  came with the tagged environment.
- **Chapter 26** owns nf-core's reference handling (`--fasta`,
  `--gtf`, iGenomes and its deprecation); here one forward sentence.
- **Genomics / Transcriptomics books** own which reference an
  analysis should use (primary assembly vs toplevel, decoys,
  GENCODE). Here: how to get, check, and record whatever was chosen.

**Either language.** The required path is the shell (`curl`, `sum`,
`md5sum`, `jq`, seqkit, `datasets`, `prefetch`, `fasterq-dump`, `sbatch`).
R | Python tabsets (R first, same output) appear only in §7, where the
languages are the usual way to query annotation services.

**Input state.**

| Input | From | Needed for |
|:------|:-----|:-----------|
| shared reference (`data/ref/`) `genome.fa`, `genome.fa.fai`, `genes.gtf.gz` | Chapters 3, 15 | §3, §4 comparisons |
| the book environment at this chapter's tagged release | Chapter 2 | ncbi-datasets-cli, jq; the `sra` environment (sra-tools) |
| Chapter 15's `ch15/ena/SRR3198504*` | not needed (re-downloaded in §6) | — |
| a cluster account | Chapter 9–10 | §6's job (readers without one read the captured output) |

## Outcome and check

- **Outcome:** readers can choose a reference from Ensembl, NCBI, or
  UCSC and say which parts its labels fix (assembly, annotation, names)
  and which they must record themselves; download it from a pinned URL;
  check it against the provider's checksums, whatever kind they are;
  show that two providers' files hold the same sequences; record its
  source in a README; download every run listed in a sample sheet with
  the SRA Toolkit or from ENA in a cluster job, each checked the way
  its route allows; query Ensembl and NCBI from the shell, and Ensembl
  from R or Python; and say how to cite and what license applies.
- **Check (laptop, no cluster):** the Ensembl chromosome I readers
  downloaded holds the same sequence as the book's reference, with a
  different name in one case and a different file MD5:

  ```{.bash filename="Terminal (laptop)"}
  # -n -i: ID only; -l: length; -s: MD5 of the sequence;
  # -I: upper and lower case count as different
  pixi run seqkit fx2tab -n -i -l -s -I \
    ch20/ensembl/Saccharomyces_cerevisiae.R64-1-1.dna.chromosome.I.fa.gz \
    ch20/ucsc/chrI.fa.gz data/ref/genome.fa
  ```

  ```{.console}
  I	230218	6681ac2f62509cfc220d78751b8dc524
  chrI	230218	6681ac2f62509cfc220d78751b8dc524
  I	230218	6681ac2f62509cfc220d78751b8dc524
  ```

  (*checked* 2026-12-14; the same digest for NCBI's `NC_001133.9`.)
  This checks the sequence goal only. The other goals have their own
  checks: the filled-in README (exercise 3) and the download job's
  `OK` lines (exercise 4, on the cluster or with its laptop version).

## Learning goals (draft of the opening callout)

By the end of this chapter you should be able to:

1. Tell an assembly, an annotation, and a provider's release apart, and
   find each for a file from Ensembl, NCBI, or UCSC.
2. Download a reference from a pinned URL and check it against the
   provider's checksums, whether they are MD5s or `sum` values.
3. Show that two downloads hold the same sequences, and record a
   download's source, release, date, and checksums in a README.
4. Download every run in a sample sheet with the SRA Toolkit or from
   ENA, in a job on the cluster, and say what each route's checks prove.
5. Query Ensembl and NCBI from the shell, and Ensembl from R or Python,
   and say how to cite public data and what its terms allow.

## Before you start (callout) and the catch-up script

Same form as Chapters 11–18 (`plans/book_folder_setup.md`; checklist
in `setup/README.md`, *Adding a chapter*):

- **Know:** checksums and provenance (`@sec-organizing-projects-raw`)
  · pipes and `cut`/`awk` (`@sec-text-tools`) · the transfer node
  (`@sec-working-remotely`) · job arrays (`@sec-hpc-slurm`, the array
  section) · sequence names and digests (`@sec-fasta-fastq`, §4) ·
  reads from the archives (`@sec-fasta-fastq-archives`).
- **Have:** on the laptop, the book folder as Chapter 19 leaves it:
  the book environment at this chapter's tagged release (it adds
  NCBI's `datasets`, and the SRA Toolkit as a second environment, `sra`,
  which pixi installs the first time `-e sra` is used: 318 MB), the shared reference
  `data/ref/` with `genome.fa`, its `.fai`, and `genes.gtf.gz`
  (Chapters 3 and 15).
  For §6, a cluster account and the book folder there (Chapters 9–10);
  readers without one follow the captured output. Pre-flight line for
  readers who edited their `pixi.toml`: `pixi run -e sra prefetch --version`
  and `pixi run datasets --version` (an older
  `pixi.toml` gives `unknown environment 'sra'`, as Appendix B
  explains for `tools`). Ends "Skipped ahead? On the laptop: `bash
  ~/bioinf-computing-setup.sh 20` (@sec-book-setup-skipping)".
- **Adds to the project:** a second reference folder in the shared
  area, not linked into the project, so every later number stays the
  same (*Decisions* 1). Practice files in
  `~/bioinf-computing/ch20/`: `ensembl/`, `ucsc/`, `ncbi/`, `sra/`,
  `runs/`, `jobs/`, `runs.tsv`. A reader who skips to Chapter 20 gets
  what *Have* lists; the new reference arrives only with state 21.
  So drafting includes:
  - **Environment:** ncbi-datasets-cli, jq, and r-jsonlite join the
    default environment in `setup/pixi.toml`, sra-tools a new one,
    `sra` (*Environment*); a new pair row at the end of
    `setup/env-versions.tsv` after `2026-12-14-ch17-19`.
  - **Snapshot / manifest:** for the shared reference (*Decisions* 1),
    manifest rows with a new source `ensembl` (base
    `https://ftp.ensembl.org/pub/release-116/`, as `ensembl-url` in
    `_variables.yml` **and** in the script, which has its own copy of
    the test-data URL) and paths under a second prefix, `@ensembl116/`.
    The script needs (all seen in its code, 2026-12-15):
    - `on_disk()` and `shown()` know only `@shared/`: add the prefix;
    - the folder made **before** the download loop, as the first
      shared folder is (the loop expects the parent to exist);
    - the two lookups that pick a file's row by `url_path` alone
      ("highest `from_ch`" and "already moved") keyed on **source plus
      `url_path`**; a new case for `ensembl` in the source list;
    - after the loop, at state 21 and later: write `README.md` and
      `checksums.md5`, run `md5sum -c`, then make the folder read-only.
    The result has the same files and checksums as §4's install.
    No snapshot of `ch20/`.
  - **Apple silicon:** `tests/apple-silicon/ch20.sh` (copy `ch19.sh`),
    run by hand once the environment is pushed: `prefetch`,
    `vdb-validate`, and `fasterq-dump` on SRR3198504, and `datasets`.
  - **Script:** `LAST_KNOWN` raised from 20 to 21; at state 21 and
    later, also `pixi install --locked -e sra` (the script's plain
    `pixi install --locked` installs only the default environment).
  - **Test:** `tests/catchup/ch21.sh`: `prefetch --version` and
    `datasets --version` run; `vdb-config` left as installed (no
    prompt, no write to the real home: the test's `HOME` is temporary);
    the shared Ensembl reference passes `md5sum -c` and its chromosome
    I digest is `6681ac2f…`; the first reference and the `data/ref`
    link are unchanged; a second run of the script for 21 changes
    nothing; then Chapter 21's first command. Add 21 to CI's list in
    `.github/workflows/catchup.yml`. A fresh CI run does download the
    manifest's pinned Ensembl files; it makes no REST, E-utilities,
    SRA, or ENA calls (*Decisions* 7; ENA refused about one connection
    in three in Chapter 15's capture).
  - **`tests/catchup/ch20.sh`** (written with Chapter 19) ends with
    an offline Chapter 20 command, `pixi run seqkit fx2tab -n -i -l
    data/ref/genome.fa` (*Decisions* 7). §1 now opens with it, so it
    is also the chapter's first command, as Chapter 19's plan says.
  - **Chapter 2:** `tbl-setup-by-chapter` gets the **21** row: "the
    NCBI Datasets in the book environment and the SRA Toolkit in its own,
    `sra` (@sec-reference-data)" plus the Ensembl release-116 shared reference.
  - **Chapter 15:** the four "after Chapter 20" listings re-run with
    the tagged environment; the labels stay (they still tell a reader
    of Chapter 15 why the command fails there).
  - **Done when** `make check` and `HOME=$(mktemp -d) bash
    tests/catchup/run.sh 21` pass.

### Environment

For `setup/pixi.toml`, pinned like the other command-line tools because
their output is printed. In the default environment
(`[feature.formats.dependencies]`, beside samtools):

```toml
# Downloading public data (Chapter 20), pinned the same way.
ncbi-datasets-cli = "18.*"   # datasets, dataformat: NCBI genomes and genes
jq = "1.*"                   # picks fields out of JSON
```

in `[feature.r.dependencies]`: `r-jsonlite = "*"  # JSON in R`; and the
SRA Toolkit's own environment (*Decisions* 8):

```toml
# The SRA Toolkit (Chapter 20): pixi run -e sra ... On its own because it
# needs an older Perl, which would change many of the book's packages.
[feature.sra.dependencies]
sra-tools = "3.4.*"          # prefetch, fasterq-dump, vdb-config

[environments]               # add to the two that are there
sra = { features = ["sra"], no-default-feature = true }
```

- **jq and r-jsonlite are in the lock already, but only because other
  packages need them** (*checked* 2026-12-15): declared here, since a
  later solve could drop them. `requests` is **only** in the `tools`
  environment, so §7's Python tab uses pandas instead (*Decisions* 3).

- **With this layout nothing existing changes** (*checked* 2026-12-15,
  solved with the book's lock on all three platforms): the default
  environment gains one package, ncbi-datasets-cli; `tools` is
  untouched; `sra` is new, 318 MB on osx-64, `prefetch` 3.4.1 runs.
- **§6 says why in one or two sentences**: two tools that need
  different versions of the same package (here Perl) go in separate
  environments (Chapter 23 explains). seqkit, jq, and `datasets` stay
  plain `pixi run`.
- Both available for linux-64, osx-arm64, osx-64 (*checked* with
  `pixi search`, 2026-12-14: sra-tools 3.4.1, ncbi-datasets-cli
  18.42.0). Installed together in a scratch environment on osx-64
  (*checked*). `18.*` now gives 18.43.0: recapture any printed version.
- sra-tools has a post-link script (Chapter 15's plan); Chapter 15 §2
  already sets pixi's post-link option, so it runs (*to check* in the
  fresh install).
- **Not added:** `wget` (curl is everywhere; `wget` is named in one
  table: present on most Linux clusters, absent on macOS unless
  Homebrew; *to check* on the three clusters), `entrez-direct` (the
  E-utilities through `curl` are enough here; `esearch`/`efetch` named),
  `r-biomart`, `r-rentrez` (*Decisions* 3).
- **`unzip` is not assumed** (a fresh Ubuntu/WSL may not have it, *to
  check*): §5 extracts with Python's `zipfile`, which is in the
  environment.
- `datasets` is a single Go binary (Chapter 11's "what your tools are
  written in": one sentence).

## Sections

Same pattern as Chapters 1–18: each section opens with something
readers run or work out, then names the idea. **Working directory:**
the project folder (`cd ~/bioinf-computing`); practice files in `ch20/`
(each box makes the folder it writes to, so a section can be run on
its own). §1–§5 and §7 run on the **laptop** in
seconds (downloads of 0.07–6 MB; the full yeast genome is 3.8 MB
gzipped). §6 runs on the laptop and then as a **cluster job**.

**Two sittings** (core): §1–§4 (references), §5–§8 (reads, services,
licenses).

1. **Where references come from.** Learning-goals and Before-you-start
   callouts. *Start hands-on*, offline, with the reference readers have
   used since Chapter 3:

   ```{.bash filename="Terminal (laptop)"}
   # -n -i: ID only; -l: length
   pixi run seqkit fx2tab -n -i -l data/ref/genome.fa
   ```

   One sequence, `I`, 230,218 bases. Ensembl calls it `I`, UCSC
   `chrI`, NCBI `NC_001133.9`: who decides? Ask Ensembl what it knows
   about the genome, by field name (never by position: the order of
   JSON fields can change, and did between two of our captures):

   ```{.bash filename="Terminal (laptop)"}
   mkdir -p ch20
   # Ensembl's REST service: facts about one species' assembly, as JSON
   curl -fsS 'https://rest.ensembl.org/info/assembly/saccharomyces_cerevisiae?content-type=application/json' \
     > ch20/assembly.json
   # jq: pick fields out of JSON; -r: plain text, no quotes
   pixi run jq -r '.assembly_name, .assembly_accession, .assembly_date' ch20/assembly.json
   ```

   (*checked* 2026-12-15: `R64-1-1`, `GCA_000146045.2`, `2011-09`.)
   Then the same question to NCBI with `datasets` (it came with the
   environment):

   ```{.bash filename="Terminal (laptop)"}
   # One genome's summary from NCBI; dataformat turns JSON into a table
   pixi run datasets summary genome accession GCF_000146045.2 \
     --as-json-lines |
     pixi run dataformat tsv genome \
       --fields accession,assminfo-name,assminfo-paired-assm-accession,annotinfo-name,annotinfo-release-date
   ```

   (*checked* 2026-12-15: `GCF_000146045.2`, `R64`, `GCA_000146045.2`,
   `SGD R64-5-1`, `2026-07-10`. `datasets` may first print "New version
   of client … available": ignore it, the environment pins ours.) *Then
   name it* (`tbl-ch20-providers`, `fig-reference-sources`): an
   **assembly** is the sequence (R64-1-1, accession `GCA_000146045.2`
   in GenBank, `GCF_000146045.2` in RefSeq); an **annotation** is the
   genes placed on it, with its own version; a **release** is one
   provider's dated package of both, with its own names. **What each
   label fixes** (`tbl-ch20-providers`): `GCF_000146045.2` fixes the
   assembly version, not the annotation, which NCBI can redo for the
   same accession; `sacCer3` fixes UCSC's sequence, and each track has
   its own source and date; an Ensembl release folder fixes both. The
   model organism database (SGD for yeast) makes the annotation; INSDC
   (GenBank/ENA/DDBJ) holds the submitted assembly; Ensembl, NCBI
   RefSeq, and UCSC repackage it, each with its own chromosome names
   (Chapter 15's alias table) and release cycle. Key idea: "A reference
   is not one file: it is an assembly, an annotation, and a set of
   names, from one release of one provider. Record all of them, and
   keep the file and its checksum: for an exact rerun they are the only
   full guarantee." Where nf-core's test reference came from: one
   sentence, *to check* (its GTF's `p_id`/`tss_id` attributes and bare
   transcript IDs match the older iGenomes-style Ensembl GTFs, §4).
   [`fig-reference-sources`, `tbl-ch20-providers`; key idea;
   self-check]

2. **Download from a pinned URL, then check it.** *Start hands-on:*
   Ensembl's FTP site (served over HTTPS) has one folder per release.
   Download chromosome I from **release 116** and its checksum list:

   ```{.bash filename="Terminal (laptop)"}
   mkdir -p ch20/ensembl
   cd ch20/ensembl
   # One release's folder, never current_fasta/ (it moves with releases)
   base=https://ftp.ensembl.org/pub/release-116/fasta/saccharomyces_cerevisiae/dna
   # -f: fail on an HTTP error; -sS: quiet but show errors; -L: follow
   # redirects; -O: keep the server's file name; --retry: try again
   curl -fsSL --retry 3 -O "$base/Saccharomyces_cerevisiae.R64-1-1.dna.chromosome.I.fa.gz"
   curl -fsSL --retry 3 -O "$base/CHECKSUMS"
   cd ../..
   ```

   *Predict first:* will `md5sum` match the number in `CHECKSUMS`?

   ```{.bash .transcript filename="Terminal (laptop)"}
   $ grep 'dna.chromosome.I.fa.gz' ch20/ensembl/CHECKSUMS
   33268 70 Saccharomyces_cerevisiae.R64-1-1.dna.chromosome.I.fa.gz
   $ md5sum ch20/ensembl/Saccharomyces_cerevisiae.R64-1-1.dna.chromosome.I.fa.gz
   a48ac5b4cde93f4ffcbabb7ac98671f2  ch20/ensembl/Saccharomyces_cerevisiae.R64-1-1.dna.chromosome.I.fa.gz
   $ # sum: an older 16-bit checksum and the size in 1 KB blocks
   $ sum ch20/ensembl/Saccharomyces_cerevisiae.R64-1-1.dna.chromosome.I.fa.gz
   33268    70 ch20/ensembl/Saccharomyces_cerevisiae.R64-1-1.dna.chromosome.I.fa.gz
   ```

   (*checked* 2026-12-14 with release 116: file 71,530 bytes; `sum` on
   the Mac's GNU coreutils prints `33268    70`; spacing on uutils *to
   check*.) The two numbers in `CHECKSUMS` are not an MD5: Ensembl
   lists **`sum`** values. They match. `sum` is an old, weak checksum,
   good for catching a broken download; record your own MD5 beside it
   (Chapter 3). *Then two other providers:* UCSC
   and NCBI give MD5s:

   ```{.bash .transcript filename="Terminal (laptop)"}
   $ mkdir -p ch20/ucsc && cd ch20/ucsc
   $ base=https://hgdownload.soe.ucsc.edu/goldenPath/sacCer3/chromosomes
   $ curl -fsSL --retry 3 -O "$base/chrI.fa.gz"
   $ # UCSC's list of MD5s; keep only chrI's line, then check it
   $ curl -fsSL --retry 3 "$base/md5sum.txt" | grep ' chrI.fa.gz$' > chrI.md5
   $ md5sum -c chrI.md5
   chrI.fa.gz: OK
   $ cd ../..
   ```

   (*checked*: MD5 `a203f2c750a38eb78f8a9496179bf5f2`.) *Then name
   it* (`tbl-ch20-checksums`): what each provider publishes (Ensembl
   `CHECKSUMS` = `sum`; UCSC `md5sum.txt`; NCBI's genomes FTP
   `md5checksums.txt` and Datasets' `md5sum.txt`; ENA's `fastq_md5`,
   Chapter 15) and the command that checks it. Three habits:
   - **Pin what the provider lets you pin** in the URL (`release-116`,
     `sacCer3`, `GCF_000146045.2`), never `current_…` or "latest". An
     Ensembl release folder pins genome and annotation; an NCBI
     accession pins the assembly only (§1). (`current_fasta/` today
     points at 116; `current_gtf/` answered 404 while `current/gtf/`
     works, *checked*: links like these change.)
   - **Fail loudly**: `curl -f` (an error page saved as the file is the
     classic silent failure: without `-f`, a 404 page is written under
     the FASTA's name and the exit status is 0; *checked*: a 196-byte
     HTML page named `.fa.gz`), `--retry` (Chapter 15), `-C -` to
     resume a large download. `wget` equivalents in the table (`wget
     -c`, `-nc`).
   - **Check, then record** (Chapter 3): the provider's checksum first,
     then your own MD5 into `checksums.md5`, and the URL, release, and
     date into the README (§4). Misconception
     `provider-checksum-is-md5`; revisit `checksum-proves-correct` (a
     match says the file agrees with the value you compared it to, not
     that it is the right release). [`tbl-ch20-checksums`,
     `tbl-ch20-curl-wget`; pitfall (`curl` without `-f`); misconception
     callout; self-check]

3. **Four downloads, one chromosome.** *Start hands-on:* the book's
   `genome.fa` came from nf-core; readers now have Ensembl's and
   UCSC's chromosome I. Fetch NCBI's too, in one line (E-utilities,
   §7 explains):

   ```{.bash filename="Terminal (laptop)"}
   mkdir -p ch20/ncbi
   # efetch: one record from NCBI's nucleotide database, as FASTA
   curl -fsS 'https://eutils.ncbi.nlm.nih.gov/entrez/eutils/efetch.fcgi?db=nuccore&id=NC_001133.9&rettype=fasta&retmode=text' \
     > ch20/ncbi/NC_001133.9.fa
   ```

   *Predict:* are the four files the same? First the headers and file
   MD5s (a transcript: four different headers, four different MD5s),
   then Chapter 15's per-sequence digest (the chapter's check, above,
   with NCBI's file added):

   ```{.console}
   I	230218	6681ac2f62509cfc220d78751b8dc524
   chrI	230218	6681ac2f62509cfc220d78751b8dc524
   NC_001133.9	230218	6681ac2f62509cfc220d78751b8dc524
   I	230218	6681ac2f62509cfc220d78751b8dc524
   ```

   (*checked* 2026-12-14. Headers: `>I dna:chromosome
   chromosome:R64-1-1:I:1:230218:1 REF`, `>chrI`, `>NC_001133.9
   Saccharomyces cerevisiae S288C chromosome I, complete sequence`,
   `>I`.) Same bases, three names, four file MD5s: a **file checksum**
   says the file is the one the provider listed; a **sequence digest**
   says two files hold the same sequence whatever the header, line
   width, or compression (Chapter 15 §4, now on real downloads). *Then
   the three Ensembl flavors* (Chapter 15's promise): download `dna_sm`
   (and `dna_rm` in exercise 1):

   - `dna_sm` chromosome I: 73,528 bytes; 18,841 lowercase bases
     (soft-masked repeats). With `-I` its digest differs
     (`f2411bf8…`); without `-I`, seqkit ignores case and `dna` and
     `dna_sm` agree (`da18da0f…` for both) (*checked*). So say which
     digest you recorded: the `-I` one and the plain one are different
     numbers for the same file.
   - `dna_rm`: 68,130 bytes; the same 18,841 bases are `N`, so its
     digest differs either way (*checked*; exercise 1).
   - NCBI's whole-genome FASTA (§5) is soft-masked too: against
     Ensembl's 17 sequences, 1 digest agrees with `-I` and all 17
     without (*checked*). NCBI's `efetch` record above is all upper
     case: two NCBI downloads, two case conventions.
   - UCSC's `chrI.fa.gz`: no lowercase in this file (*checked*: 0).
   - Which to use: aligners usually want `dna` or `dna_sm`
     (soft-masking is ignored by most aligners and used by some
     tools); `dna_rm` loses sequence; the choice belongs to the
     analysis (Genomics book). Ensembl also offers `toplevel` vs
     `primary_assembly` for genomes with haplotypes/patches (yeast has
     only `toplevel`: 17 sequences, I–XVI and `Mito`, *checked*);
     one sentence and a link.
   [`fig-four-downloads`, `tbl-ch20-masking`; misconception
   `same-file-means-same-sequence` or a self-check; self-check]

4. **Annotation: same genome, different genes.** *Start hands-on:*
   download Ensembl's GTF for the same release and compare it with the
   book's test GTF on chromosome I:

   ```{.bash .transcript filename="Terminal (laptop)"}
   $ base=https://ftp.ensembl.org/pub/release-116/gtf/saccharomyces_cerevisiae
   $ curl -fsSL --retry 3 -o ch20/ensembl/genes_116.gtf.gz \
   >   "$base/Saccharomyces_cerevisiae.R64-1-1.63.gtf.gz"
   $ # The header lines (#!) say which assembly and gene build
   $ # awk reads to the end: head would stop gzip early (status 141)
   $ gzip -dc ch20/ensembl/genes_116.gtf.gz | awk '/^#!/'
   #!genome-build R64-1-1
   #!genome-version R64-1-1
   #!genome-date 2011-09
   #!genome-build-accession GCA_000146045.2
   #!genebuild-last-updated 2018-10
   $ # sum -r: the same checksum Ensembl lists; compare both numbers
   $ curl -fsSL --retry 3 "$base/CHECKSUMS" -o ch20/ensembl/CHECKSUMS.gtf
   $ grep '63.gtf.gz' ch20/ensembl/CHECKSUMS.gtf
   20171 582 Saccharomyces_cerevisiae.R64-1-1.63.gtf.gz
   $ sum -r ch20/ensembl/genes_116.gtf.gz
   20171   582 ch20/ensembl/genes_116.gtf.gz
   $ # Feature types on chromosome I (column 3), in each file
   $ gzip -dc ch20/ensembl/genes_116.gtf.gz | awk -F'\t' '$1 == "I" { print $3 }' | sort | uniq -c
       120 CDS
       131 exon
       126 gene
       117 start_codon
       117 stop_codon
       126 transcript
   $ gzip -dc data/ref/genes.gtf.gz | awk -F'\t' '{ print $3 }' | sort | uniq -c
       118 CDS
       129 exon
       115 start_codon
       114 stop_codon
       124 transcript
   ```

   (*checked* 2026-12-14; the `-o` name is shorter than Ensembl's, the
   real name goes in the README; whether to keep Ensembl's name
   instead is a drafting choice.) Then one gene in both files:

   ```{.bash .transcript filename="Terminal (laptop)"}
   $ # PAU8's transcript line: its transcript_id in each file
   $ gzip -dc data/ref/genes.gtf.gz | awk -F'\t' '$3 == "transcript"' |
   >   grep -o 'transcript_id "YAL068C[^"]*"'
   transcript_id "YAL068C"
   $ gzip -dc ch20/ensembl/genes_116.gtf.gz | awk -F'\t' '$3 == "transcript"' |
   >   grep -o 'transcript_id "YAL068C[^"]*"'
   transcript_id "YAL068C_mRNA"
   ```

   (*checked*.) *Then name it:* the assembly is the same (§3); the
   **annotation** is not. The test GTF is older (bare transcript IDs,
   `YAR062W` present, iGenomes-style `p_id`/`tss_id` attributes, no
   gene lines); Ensembl renamed its mRNA transcripts `…_mRNA` in
   release 94 (*checked*: 93 bare, 94 suffixed), added gene lines
   (Chapter 17's promise), and on chromosome I has 126 genes, 2 more
   than the test file (`YAR071W`, `YAR073W`, `YAR075W` added, `YAR062W`
   gone, *checked*). NCBI's GTF for the same assembly (§5) calls the
   transcript `NM_001180043.1` and the chromosome `NC_001133.9`.
   `tbl-ch20-ids`: one gene, three files. For PAU8 the gene ID agrees
   in all three and the transcript ID in none. *Now for the whole
   chromosome:* the distinct IDs of the two Ensembl files, compared
   with `comm` (*sketch*; values *checked* 2026-12-15):

   | ID | test GTF | Ensembl 116 | in both |
   |:---|---------:|------------:|--------:|
   | `gene_id` | 124 | 126 | 123 |
   | `transcript_id` | 124 | 126 | 3 |

   Count distinct `gene_id`s, not `gene` lines: the test file has none.
   The three transcript IDs that match are two transposable elements
   and a pseudogene, which Ensembl left without a suffix (117 of the
   126 end in `_mRNA`). That is worse than no match at all: a join on
   `transcript_id` returns three rows and **no error**, and one of the
   three, `YAR061W`, is not even the same model (204 bases in the test
   GTF, 1,006 in Ensembl 116, *checked*). Habit: after every join,
   count the matches and look at the unmatched IDs; use the annotation
   the counts were made with, or an explicit mapping. *The file name's
   number:* 63 is the **Ensembl Genomes** release (fungi, plants, and
   others) that came out together with Ensembl 116: two numbering
   schemes, one file. Uncompressed it is identical to release 115's
   `….115.gtf.gz`, but the two `.gz` files have different MD5s
   (*checked*): record the **release folder** and the file name. *Then
   record it:* a **reference README** (`tbl-ch20-readme`, the template
   readers fill in): provider and release, URLs, download date,
   assembly name and accession, annotation version
   (`genebuild-last-updated`), sequence names style, the provider's
   checksums and your MD5s, the command that fetched it, the license
   (§8). For the shared reference (*Decisions* 1), this is its install,
   shown in full: download the whole genome (`…dna.toplevel.fa.gz`,
   `sum -r` 43929 3696, *checked*) and the GTF, each with **its own
   folder's** `CHECKSUMS` (both lists have that name: saved as
   `CHECKSUMS.fasta` and `CHECKSUMS.gtf`) → compare the file's row with
   `sum -r` → README + `checksums.md5` → read-only, as Chapter 15 §3.
   Files download to a temporary name and are renamed after the check.
   Pitfall: mixing a genome and a GTF from different sources without
   checking. Taking both from one release is the simple default;
   otherwise compare the assembly **version** and every sequence name
   in the GTF with the FASTA's (Chapter 17's check script does the
   names); one matching chromosome does not prove the rest. *Will it
   still be there?* Release 90 (2017) still downloads (*checked*), but
   nobody promises forever, and 116 is the last release of the numbered
   series: the recorded release lets you look for the file, and your
   own copy with its checksum lets you rerun exactly. [`tbl-ch20-ids`,
   `tbl-ch20-readme`; pitfall; misconception
   `same-assembly-same-annotation`; self-check]

5. **NCBI Datasets and GEO.** *Start hands-on:* the whole yeast genome
   and NCBI's annotation in one command:

   ```{.bash filename="Terminal (laptop)"}
   mkdir -p ch20/ncbi
   cd ch20/ncbi
   # download genome: one assembly; --include: which files to put in
   pixi run datasets download genome accession GCF_000146045.2 \
     --include genome,gtf --filename yeast_R64.zip
   # A new, empty folder each time, so old and new files never mix
   rm -rf yeast_R64
   # Python's zipfile: the same on every system; -e: extract the zip into that folder
   pixi run python -m zipfile -e yeast_R64.zip yeast_R64
   # The package lists its own MD5s; -c checks them all
   cd yeast_R64 && md5sum -c md5sum.txt
   cd ../../..
   ```

   (*checked* 2026-12-14: 6,140,959-byte zip; `md5sum.txt` lists 4
   files, all `OK`, also after extracting with `zipfile`; the FASTA
   12,310,392 bytes, the GTF 27,121,814; `datasets` prints a progress
   line, shown trimmed.) `pixi run tree` of the unzipped folder
   (`ncbi_dataset/data/GCF_000146045.2/…_genomic.fna`, `genomic.gtf`,
   `assembly_data_report.jsonl`). The accession fixed the assembly; the
   annotation is whatever NCBI serves that day, so the zip and its MD5s
   are what make this repeatable; the GTF's header
   (`#!annotation-source SGD R64-5-1`) and first transcript line
   (`NC_001133.9 RefSeq transcript 1807 2169 … transcript_id
   "NM_001180043.1"`, *checked*). One paragraph: Datasets also fetches
   genes, proteins, and taxon-wide sets; `--dehydrated` and `datasets
   rehydrate` for large downloads on the cluster (named; *to check*).
   *Then GEO* (shell): GEO holds a study's description and processed
   files; the reads are in SRA. *First, which series?* GSE110004 is a
   **SuperSeries**: an umbrella over three SubSeries, each with its own
   BioProject. The book's runs are in **GSE107813**. One real chain,
   from paper to file (`tbl-ch20-accessions`, *checked* 2026-12-15):

   | Level | Accession | Where |
   |:------|:----------|:------|
   | SuperSeries (the paper's data) | GSE110004 (PRJNA432544) | GEO |
   | SubSeries (the RNA-seq) | GSE107813 | GEO |
   | study | PRJNA421472 = SRP126328 | BioProject = SRA/ENA |
   | sample | GSM2879618 = SAMN08143838 | GEO = BioSample |
   | experiment (one library) | SRX3453465 | SRA/ENA |
   | run (the reads) | SRR6357070 | SRA/ENA |

   An experiment can have several runs; here each has one, so 18
   experiments and 18 runs. The SuperSeries' supplementary folder:

   ```{.bash .transcript filename="Terminal (laptop)"}
   $ base=https://ftp.ncbi.nlm.nih.gov/geo/series/GSE110nnn/GSE110004/suppl
   $ # Read the list first: the tar is 2.5 GB
   $ curl -fsS "$base/filelist.txt" -o ch20/GSE110004_filelist.txt
   $ head -n 4 ch20/GSE110004_filelist.txt
   #Archive/File	Name	Time	Size	Type
   Archive	GSE110004_RAW.tar	12/21/2018 11:53:35	2524753920	TAR
   File	GSM2879618_WT_TOTAL_R1.antisense.bigWig	12/06/2017 12:46:34	27981157	BIGWIG
   File	GSM2879618_WT_TOTAL_R1.sense.bigWig	12/06/2017 12:51:43	28472513	BIGWIG
   ```

   (*checked*.) The authors deposited bigWig coverage tracks (Chapter
   18 names the format), not count tables; another study might deposit
   a count matrix, which is often the quickest way to reuse it (the
   Transcriptomics book). The GEO → BioProject → SRA route from Chapter
   15 exercise 7, one sentence; GEOquery (R) named, not installed.
   [`tbl-ch20-geo`: what GEO holds vs SRA/ENA; self-check]

6. **Reads at scale: the SRA Toolkit and a download job.** *Start
   hands-on, laptop:* the toolkit is now in the environment; fetch
   Chapter 15's run again, in a fresh folder:

   ```{.bash filename="Terminal (laptop)"}
   mkdir -p ch20/sra ch20/tmp
   # Full qualities, not SRA Lite (Chapter 15 changed this setting)
   pixi run -e sra vdb-config -Q no
   # -O: the folder in which prefetch makes a folder named after the run
   pixi run -e sra prefetch -O ch20/sra SRR3198504
   # Check the .sra file itself before converting it
   pixi run -e sra vdb-validate ch20/sra/SRR3198504
   # --temp: scratch files; -O: where the FASTQ files go
   pixi run -e sra fasterq-dump --threads 2 --temp ch20/tmp -O ch20/sra ch20/sra/SRR3198504
   ```

   (*checked* 2026-12-15 with 3.4.1 in a scratch folder: "SRA
   Normalized Format file is being retrieved"; `vdb-validate` ends "is
   consistent"; 11,664 spots, 23,328 reads; two files of 2,544,984
   bytes.) New here:
   - **`prefetch -O`**: 3.4.1 makes `<folder>/SRR3198504/` itself. The
     toolkit's wiki says to end the path in the accession; done that
     way, 3.4.1 nests it twice (`…/SRR3198504/SRR3198504/`, *checked*).
   - `--temp` (scratch) and `-O` (results) are two places. On the
     laptop `ch20/tmp`, since `$TMPDIR` is often unset on Linux; in a
     job, the job's own folder under `$TMPDIR` (Chapter 10).
   - Settings live in `~/.ncbi/user-settings.mkfg` (*checked*: written
     by `vdb-config -Q`), so they **persist** across chapters and jobs.
     They are **per computer**: the laptop's `-Q no` does not reach the
     cluster. With no settings file, 3.4.1 fetches full quality and
     writes the file itself (*checked*); the job still records which
     form it got.
   - **Nothing large lands in `$HOME`** (*checked*, empty test home):
     `prefetch -O` and `fasterq-dump` left only the 521-byte settings
     file there. The pitfall is therefore `fasterq-dump` without
     `--temp`, whose scratch files go to the current folder, not a
     cache in `$HOME`.

   **What each route can prove** (`tbl-ch20-read-routes`): the two are
   checked differently, and neither check replaces the other.

   | | SRA Toolkit | ENA |
   |:--|:--|:--|
   | Is the download intact? | `vdb-validate` on the `.sra` | ENA's MD5 of that `.fastq.gz` |
   | Which qualities? | `prefetch`'s message: *Normalized* or *Lite*; file ends `.sra` or `.sralite` | compared in Chapter 15 §10 |
   | Did conversion work? | reads **per file** = the sheet's `read_count`; both mates there; mate IDs in the same order | no conversion |
   | Your own MD5 of the FASTQ | later changes to your copy, nothing about the archive | the same |

   A quality line of one repeated character is a **clue** to SRA Lite,
   not the test: Lite gives 30 or 3 **per read**, so a file can hold
   two values. The message and the file name decide. Mate order, the
   check equal counts cannot make (*checked*: 11,664 pairs, 0
   mismatched): `paste` the first word of each header from both files
   and let `awk` count the differences.

   *Then every run in a sample sheet.* The book's study is 108 GB, so
   practice on SRR3198504's study, PRJNA307609 (161 paired runs, 31.0
   GB of FASTQ at ENA), with a **practice sheet of its four smallest
   runs** (0.67–2.6 MB each, *checked*). The text says so plainly: this
   is every run *in the sheet*; the whole study is the same job with
   161 rows, after checking space, layouts, and missing files.

   ```{.bash filename="Terminal (login node)"}
   cd ~/bioinf-computing
   mkdir -p ch20/jobs
   # Every run of the study: layout, pairs, and each FASTQ's address,
   # MD5, and size (two values per cell, split by ;)
   fields=run_accession,library_layout,read_count,fastq_ftp,fastq_md5,fastq_bytes
   curl -fsS "https://www.ebi.ac.uk/ena/portal/api/filereport?accession=PRJNA307609&result=read_run&fields=$fields" \
     -o ch20/PRJNA307609.tsv
   # The sheet: the header (NR == 1), then four chosen runs
   awk -F'\t' 'NR == 1 || $1 ~ /^SRR3198(407|504|511|421)$/' \
     ch20/PRJNA307609.tsv > ch20/runs.tsv
   ```

   Rows arrive in ENA's order (511, 504, 421, 407 on 2026-12-15), which
   is not promised: sort the four by run at drafting, so a task number
   always means the same run.

   (*sketch*; runs, pairs, and fields *checked*: SRR3198407 6,060,
   SRR3198504 11,664, SRR3198511 10,859, SRR3198421 22,762; the toolkit
   reports the same spots for all four.) **On the cluster itself**:
   Chapter 9's `rsync` leaves out `ch20/`, so the sheet and the job
   script are made there, not copied over. `sbatch` is run from
   `~/bioinf-computing`, as in Chapter 10.

   **First, bring the cluster's environment up to date** (Chapter 12's
   steps): the `rsync` line sends the new `pixi.toml` and `pixi.lock`;
   then, in an interactive job, `pixi install --locked`, `pixi install
   --locked -e sra`, and `pixi run -e sra prefetch --version`. Do this **before** the array: four tasks must not each
   start the same install.

   *Then the job*, in Chapter 10's array form
   (`ch20/jobs/fetch_runs.sbatch`; final box at drafting), one task per
   row. What it does, in order:
   1. **Check the sheet** (also what `--dry-run` does, then stops): the
      expected header; unique runs; every row `PAIRED`, with two
      addresses, MD5s, and sizes. `awk -F'\t'` picks the row's fields:
      bash's `read` with a tab `IFS` would merge empty cells.
   2. **Already done?** If `ch20/runs/<run>/done.tsv` exists, say so
      and stop. A `<run>/` without it is an interrupted attempt: it is
      removed and redone.
   3. **Work in a private folder**, `mktemp -d` under `$TMPDIR`
      (Chapter 10): `prefetch`, `vdb-validate`, `fasterq-dump`.
   4. **Check** as in the table, then `gzip` (`fasterq-dump` cannot
      compress).
   5. **Copy to `ch20/runs/<run>.tmp/`**, on the final disk, then `mv`
      the folder to `ch20/runs/<run>/`.
   6. **Write `done.tsv` last**: run, route, source, format
      (Normalized or Lite), checks passed, command and options, toolkit
      version, date, each file's reads and MD5.

   One record **per run**, never one shared file: array tasks run at
   the same time, and several appending to one table can lose or repeat
   lines. After the array, one command merges them into
   `ch20/runs/provenance.tsv`; four records = four finished runs.
   **ENA alternative** as the second tab of a plain tabset (*SRA
   Toolkit | ENA*, *Decisions* 4): `curl -f` and ENA's MD5s (Chapter
   15's loop), keeping address, MD5, and size of each mate together;
   same folders, same `done.tsv`.

   *No cluster?* `bash ch20/jobs/fetch_runs.sbatch --dry-run`, then one
   row on the laptop with the scratch folder given by hand
   (`TMPDIR=$PWD/ch20/tmp`, `SLURM_ARRAY_TASK_ID=1`).

   *Where to run it:* compute nodes reach the internet on all three
   book clusters (Appendix A; Atlas through a proxy that `curl` and,
   *to check*, `prefetch` honor); a login node is for a quick
   `filereport`, not for downloads; for **large** transfers the site's
   DTN or Globus (ENA and NCBI endpoints *to check*).

   *How much space?* Three separate amounts, each times the number of
   tasks running at once (`--array=…%N` limits it). Measured on
   SRR3198504 (*checked*): `.sra` 1.0 MB; FASTQ 5.1 MB, so 5.1× the
   `.sra` and 3.9× ENA's `.gz` files (two different starting points);
   scratch during conversion about 2 MB for this run (sampled every
   0.05 s on the Mac; measure a larger run on the cluster). The toolkit's wiki plans for
   7× the `.sra` for FASTQ and 17× in all. For a big run,
   `fasterq-dump --size-check only` asks whether the space is there.

   One sentence: SRA's data are also on AWS and Google Cloud (Chapter
   38). Misconceptions revisited: `sra-file-is-fastq`,
   `downloaded-qualities-are-original`. [`fig-download-job` (stepped);
   `tbl-ch20-read-routes`; pitfall (`fasterq-dump` without `--temp`);
   self-check]

7. **Asking the services directly: REST, Entrez, BioMart.** *Start
   hands-on, shell:* one gene from Ensembl's REST service:

   ```{.bash filename="Terminal (laptop)"}
   # lookup/id: one gene by its ID; expand=1: with its transcripts
   curl -fsS 'https://rest.ensembl.org/lookup/id/YAL068C?content-type=application/json;expand=1' \
     > ch20/YAL068C.json
   ```

   then pick fields out with `jq` (§1; *checked* 2026-12-15): name
   `PAU8`, assembly `R64-1-1`, transcript `YAL068C_mRNA`, chromosome
   `I`, 1807–2169, strand −1 (*checked*): the same answer as §4's GTF
   line, from a service. Then NCBI's E-utilities: `esearch` on SRA for
   `PRJNA421472` gives `<Count>18</Count>` (*checked*): 18
   **experiments**, the records SRA's Entrez database holds. ENA's
   `filereport` counted **runs**, also 18, because this study has one
   run per experiment (§5's chain). *Then name it:* a **REST API** is a
   web address that returns data instead of a page; E-utilities
   (`esearch` → IDs, `efetch` → records, `esummary`) are NCBI's;
   Ensembl REST is Ensembl's; **BioMart** answers table-shaped
   questions (all genes on chromosome I with their names and
   coordinates). Rules of the road (`tbl-ch20-apis`): NCBI's
   **E-utilities** allow 3 requests a second without an API key and 10
   with one (*checked*, NLM's support page; not a rule for Datasets or
   SRA downloads); Ensembl REST allows 55,000 an hour and says how many
   are left in its reply headers (`x-ratelimit-remaining`, *checked*);
   too many gets HTTP 429 with a `Retry-After` header: wait that many
   seconds. The book's requests need no key. If you use one, keep it in
   an environment variable, never in a script you commit (Chapter 21),
   a saved URL, or output traced with `set -x`; identify yourself as
   the service asks (Entrez's `tool`/`email` with a placeholder in the
   book); **a live service moves even when your files are pinned**:
   save the reply, and `info/data`'s release number beside it (116
   today, *checked*; `e115.rest.ensembl.org` redirects to a dated
   archive, so it needs `curl -L`). *R | Python tabset*: the same question both ways,
   "every gene on chromosome I with its name, from Ensembl", on REST's
   `overlap/region` with `feature=gene`: `jsonlite::fromJSON(url)` |
   `pandas.read_json(url)`, both packages of the book environment
   (*Decisions* 3). Same columns (`id`, `external_name`, `start`,
   `end`, `strand`), sorted by `start` then `id`. *Checked* 2026-12-15:
   126 rows in both, as in §4; **44 have no name** (`NA` | `NaN`), so
   the ID is the column to join on; an address with a wrong species
   stops both with HTTP 400. biomaRt's `getBM()` in one optional R box,
   with its own setup: yeast is in Ensembl **Fungi**'s BioMart (host
   `https://fungi.ensembl.org`, mart `fungi_mart`, dataset
   `scerevisiae_eg_gene`; the same query through `curl` gave 126 genes,
   *checked* 2026-12-15; `getBM()` itself *to check*. Not
   `eg63-fungi.ensembl.org`: it now redirects, and a POST sent there
   came back as a web page). [`tbl-ch20-apis`; tabset; pitfall (API key in a committed
   script); self-check]

8. **Licenses and citation.** *Start with a question:* you used
   Ensembl's genome, ENA's reads, and a GEO series in a thesis
   chapter. What do you owe, and to whom? *Then `tbl-ch20-terms`*:
   provider · terms · what to cite:
   - Ensembl: "imposes no restrictions on access to, or use of, the
     data provided" (*checked*, legal page; software Apache 2.0); cite
     the release and the current Ensembl paper.
   - NCBI (GenBank, RefSeq, SRA, GEO): "NCBI itself places no
     restrictions on the use or distribution of the data", but "some
     submitters of the original data (or the country of origin of such
     data) may claim patent, copyright, or other intellectual property
     rights" (*checked* 2026-12-15, NCBI's policies page); cite
     accessions and the resource paper.
   - ENA/INSDC: "free and unrestricted access to INSDC data"
     (*checked*, insdc.org/policy).
   - UCSC: the tables and files behind the browser are "freely available
     for both public and commercial use", with named exceptions
     (liftOver chain files: non-commercial only; some clinical tracks),
     and each assembly's `README.txt` shows its own restrictions
     (*checked*; sacCer3's: "All the tables in this directory are freely
     available for public use").
   - SGD (the yeast annotation's source): *to check*.
   - nf-core test data: MIT is what nf-core declares for **its**
     repository; the reads come from GSE107813 and the reference from
     Ensembl, which keep their own credit and terms (`data/README.md`).
   **How to cite in a methods section** (one model paragraph):
   provider, release, assembly accession, annotation version, download
   date; read accessions at study level, each named for what it is
   (BioProject `PRJNA…`, GEO series `GSE…`), runs in a
   supplementary table; the tools and versions (`prefetch` 3.4.1,
   `datasets` 18.42.0); the original study's paper for reused data.
   The book's `data/README.md` as a worked example. **Human data**
   (one paragraph, no hands-on): controlled-access archives (dbGaP,
   EGA) need an application and a data-use agreement; the series uses
   no human data (series rule). Close with the summary and
   `tbl-ch20-commands`. [`tbl-ch20-terms`; key idea (record and cite
   what you used); self-check]

## Visuals and teaching aids

### Figures (SVG, §7)

Color roles (STYLE-GUIDE §2): `given` for data as the provider serves
it; the accent for what the reader records or checks; `good` only for
"matches"; `warn` only for a mismatch (different transcript IDs, a
failed checksum). Outcomes labeled in text, never color alone.

| Label | Section | Kind | What it shows |
|:------|:-------:|:-----|:--------------|
| `fig-reference-sources` | 1 | static | Who makes what: SGD (annotation) and the submitted assembly in INSDC (`GCA_000146045.2`) feeding Ensembl (R64-1-1, names `I`), NCBI RefSeq (`GCF_000146045.2`, `R64`, `NC_001133.9`), UCSC (`sacCer3`, `chrI`); each box with its release label. |
| `fig-four-downloads` | 3 | static | Four file cards (header, file MD5) → one sequence card (230,218 bases, digest `6681ac2f…`); file MD5s in neutral, the shared digest in `good`. |
| `fig-download-job` | 6 | stepped (5 steps) | Sheet row → task's private folder under `$TMPDIR` (`prefetch`, `vdb-validate`; `fasterq-dump` with scratch and FASTQ as two boxes) → checks (format, counts, mate order) → `<run>.tmp/` then `mv` → `done.tsv`, written last; one sentence per step. |

### Interactive figure (Observable JS, optional)

- None.

### Tables (§5)

| Label | Section | Columns |
|:------|:-------:|:--------|
| `tbl-ch20-providers` | 1 | Provider · what it holds · assembly name · chromosome I name · what its label fixes · what you must also record · download site |
| `tbl-ch20-checksums` | 2 | Provider · file · kind (`sum`, MD5) · command to check |
| `tbl-ch20-curl-wget` | 2 | Task · `curl` · `wget` (fail on error, keep name, resume, retry, quiet) |
| `tbl-ch20-masking` | 3 | Ensembl file · repeats shown as · chromosome I size · use |
| `tbl-ch20-ids` | 4 | Source · chromosome · gene ID · transcript ID (YAL068C/PAU8 in test GTF, Ensembl 116, NCBI) |
| `tbl-ch20-readme` | 4 | Field · example for the Ensembl download (the README template) |
| `tbl-ch20-accessions` | 5 | Level · accession · where (the book's run, from GSE110004 to SRR6357070) |
| `tbl-ch20-geo` | 5 | Archive · holds · accession prefix · how to download |
| `tbl-ch20-read-routes` | 6 | Question · SRA Toolkit · ENA (what each check proves; Chapter 15's `tbl-read-downloads` stays the overview) |
| `tbl-ch20-apis` | 7 | Service · example address · limit (and whose rule it is) · key/identity · R · Python |
| `tbl-ch20-terms` | 8 | Provider · terms · cite |
| `tbl-ch20-commands` | 8 | Task · command (closing quick reference) |

### Code (§6)

- **Where commands run:** laptop for §1–§5, §7; §6 laptop, then
  `filename="Terminal (login node)"` for `sbatch`, and the job script
  as `filename="ch20/jobs/fetch_runs.sbatch"`.
- **Output layout:** transcripts for checks that belong together (§2
  checksums, §4 counts and IDs, §5 GEO); plain box + `.console` for
  single outputs (the check); JSON fields picked by name with `jq`.
- **Safe pipes:** nothing that stops early (`head`) after `gzip -dc` or
  `curl` in a script with `pipefail`; downloads go to a temporary name
  and are renamed after their check.
- **Comments:** every `curl` flag the first time it appears in this
  chapter even if Chapter 15 used it (`-f`, `-sS`, `-L`, `-O`, `-o`,
  `--retry`, `-C -`); `sum`; `datasets` options; `fasterq-dump`
  `--threads`, `--temp`.
- **Long URLs:** in a variable (`base=…`) so lines stay under ~70
  characters where possible; full `filereport` URLs may stay on one
  line as in Chapter 15 (*to decide* at drafting).
- **Tier:** captured, as Chapters 14–18. `scripts/ch20_values.sh`
  re-runs every download into a scratch folder (pinned release URLs),
  prints every printed value, and fails if one changed;
  `scripts/ch20_job.sh` captures §6's job on Nova, Ceres, Atlas. Live
  services drift: the capture script is re-run before publishing and
  the chapter says "captured on <date>".
- **Network failures:** the chapter shows a real `curl: (7)` refusal if
  one occurs during capture (as Chapter 15), never a made-up one.
- **No annotations.**

### Plots

- None.

### Animation (manim)

- None.

### Callouts (§3, at most ~3 per screen)

| Section | Type | Content |
|:-------:|:-----|:--------|
| 1 | Learning goals | the five goals |
| 1 | Before you start | Know / Have / catch-up line |
| 1 | Key idea | A reference is an assembly, an annotation, and a set of names from one release of one provider: record all of them. |
| 2 | Pitfall | `curl` without `-f` saves an error page under the file's name and exits 0. |
| 2 | Misconception | `provider-checksum-is-md5` |
| 3 | Misconception | `same-file-means-same-sequence` (or self-check) |
| 4 | Pitfall | Genome and GTF from different sources, names and versions not compared. |
| 4 | Misconception | `same-assembly-same-annotation` |
| 6 | Pitfall | `fasterq-dump` without `--temp` writes its scratch files in the current folder. |
| 7 | Pitfall | An API key in a committed script. |
| 8 | Key idea | Record and cite what you used: provider, release, accessions, versions. |

### Self-checks and exercises (§4)

- **Self-checks** (one per concept section, answer folded):
  - §1: Two files both say "R64-1-1". Can they still give different
    gene counts? (Yes: same assembly, different annotation releases.)
  - §2: Ensembl's `CHECKSUMS` says `33268 70`; `md5sum` prints
    `a48ac5b4…`. Is the file damaged? (No: Ensembl lists `sum` values;
    run `sum`.)
  - §2: Your script downloads from `current_fasta/`. What happens next
    year? (It may fetch a different release; pin `release-116`.)
  - §3: Two FASTA files have different MD5s. Do they hold different
    sequences? (Not necessarily: headers, line width, compression
    differ; compare per-sequence digests.)
  - §4: Counts from the test GTF, gene table from Ensembl 116, joined
    on `transcript_id` for chromosome I: three rows, no error. What
    happened, and how would you notice? (Most transcript IDs gained a
    suffix; count matches and list the unmatched IDs. `gene_id` matches
    123 of 124. Best: the annotation the counts were made with.)
  - §5: A paper cites GSE110004. Where are its RNA-seq reads? (In
    SRA/ENA: SubSeries GSE107813 → BioProject PRJNA421472; GEO has
    bigWigs.)
  - §6: Your job's FASTQ files have 11,664 reads each and every
    quality is `?`. Done? (Not yet: a strong clue to SRA Lite. Look at
    the recorded format or the file's ending; `.sralite` settles it.
    Then fetch the full form, or ENA's.)
  - §6: You have ENA's MD5s and FASTQ files you made with
    `fasterq-dump`. Can one check the other? (No: ENA's MD5s are for
    ENA's own files.)
  - §7: Where does an NCBI API key go? (An environment variable, not
    the script.)
  - §8: Is Ensembl's genome free to use in a commercial project?
    (Ensembl imposes none itself; check the source's terms too, SGD
    for yeast, and cite both.)
- **Exercises** (core: required 1–4; run, inspect, adapt):
  1. **The third flavor.** Download `dna_rm` chromosome I, check it
     against `CHECKSUMS` with `sum`, count its `N`s, and say why its
     digest differs from `dna`'s. (*checked*: `sum` 44048 67; 18,841
     `N`s; with `-I` the digest is `e82c019c…`.)
  2. **Which release changed it?** Compare the yeast GTFs of releases
     93 and 94: which writes `YAL068C_mRNA`? (*checked*: 93 bare, 94
     suffixed.)
  3. **A README for your reference.** Fill `tbl-ch20-readme` for the
     NCBI Datasets download of §5, including its MD5s and the command.
  4. **Every run in the sheet, on the cluster.** Run §6's job for the
     four runs; then append SRR3198257 and SRR3198256 (25,698 and
     117,115 pairs; 3.1 and 13.0 MB, *checked*) to the **end** of
     `ch20/runs.tsv`, so rows 1–4 keep their task numbers, and submit
     only `--array=5-6`. Merge the records: six runs? Then submit task
     1 again: what does it do, and why? *Without a cluster:* build the
     sheet, `--dry-run` all rows, and run one on the laptop.
  5. **(optional) The same question, two services.** Count genes on
     chromosome I with Ensembl REST/BioMart and in NCBI's GTF; explain
     any difference (*checked*: 126 in Ensembl 116, 101 `gene` lines
     on `NC_001133.9` in NCBI's GTF of 2026-07-10; why, *to check*).
  6. **(optional) Estimate before you fetch.** From `filereport`,
     total `fastq_bytes` for all of PRJNA421472 and the disk
     `fasterq-dump` would need; which storage tier would you use?

## Examples and data

- **Toy examples:** none needed beyond real downloads (all small).
- **Downloads** (all *checked* 2026-12-14; sizes in bytes):

  | File | Source | Size | Checksum (provider's, unless "ours") |
  |:-----|:-------|-----:|:----------------------|
  | `Saccharomyces_cerevisiae.R64-1-1.dna.chromosome.I.fa.gz` | Ensembl release-116 | 71,530 | `sum` 33268 70; ours: MD5 `a48ac5b4cde93f4ffcbabb7ac98671f2` |
  | `…dna_sm.chromosome.I.fa.gz` | Ensembl release-116 | 73,528 | ours: MD5 `60538926ca4986e9e29e6427912e74e0` |
  | `…dna_rm.chromosome.I.fa.gz` | Ensembl release-116 | 68,130 | `sum` 44048 67 |
  | `…dna.toplevel.fa.gz` | Ensembl release-116 | 3,784,201 | `sum` 43929 3696; ours: MD5 `5ae49d2d22cd977abdd6b054b94c544d` |
  | `Saccharomyces_cerevisiae.R64-1-1.63.gtf.gz` | Ensembl release-116 | 595,453 | `sum` 20171 582; ours: MD5 `7e8392ec227f81b9c0dfb3be0015c085` |
  | `Saccharomyces_cerevisiae.R64-1-1.115.gtf.gz` | Ensembl release-115 | 595,453 | ours: MD5 `b26b4cb4cdf143f605c6e917d1f37f5f`; same content uncompressed as `.63` |
  | `chrI.fa.gz` | UCSC sacCer3 | 72,227 | MD5 `a203f2c750a38eb78f8a9496179bf5f2` |
  | `NC_001133.9.fa` | NCBI efetch | 233,584 | none published |
  | `yeast_R64.zip` (Datasets) | NCBI GCF_000146045.2 | 6,140,959 | `md5sum.txt` inside (4 files) |
  | SRR3198407/504/511/421 | ENA / SRA, PRJNA307609 | 0.67–2.6 MB each | ENA `fastq_md5` |

  Chromosome I digest (`seqkit fx2tab -n -i -s -I`) in the four
  upper-case files: `6681ac2f62509cfc220d78751b8dc524`; soft-masked:
  `f2411bf81d931a7a00881722af4d67ae`. Without `-I` (case ignored) `dna`
  and `dna_sm` both give `da18da0ff05479c18d112f9b56a5b18f`.
- **`data/README.md`:** a row for every downloaded file the book's
  numbers depend on (Ensembl release-116 files, UCSC, NCBI, the four
  runs of PRJNA307609 with their licenses), added at drafting.
- **Where commands run:** laptop; §6 job on a compute node.

## Misconceptions

New entries for `misconceptions.yml` (added when the plan is agreed):

- `provider-checksum-is-md5`: "The number next to a download is its
  MD5." Reality: providers publish different checksums; Ensembl's
  `CHECKSUMS` are `sum` values, UCSC and NCBI give MD5s. Use the
  command that matches, then record your own MD5. Probe: `md5sum`
  disagrees with Ensembl's `CHECKSUMS`; is the file broken? (Not
  necessarily; run `sum`.) [§2 callout]
- `same-file-means-same-sequence` (wording *to decide*): "Different
  file checksums mean different genomes." Reality: headers, line
  widths, and compression change the bytes; the four chromosome I
  files differ as files and hold one sequence. Compare per-sequence
  digests. Probe: Ensembl's and UCSC's chromosome I have different
  MD5s; are the bases different? (No: same digest.) [§3]
- `same-assembly-same-annotation`: "If two files are the same assembly,
  their genes are the same." Reality: one assembly carries many
  annotation releases; transcript IDs and gene sets change (3 of 124
  transcript IDs on chromosome I still match; `YAL068C` vs
  `YAL068C_mRNA` vs `NM_001180043.1`). Probe: counts from one GTF, gene
  names from another release; what can go wrong? (Unmatched or wrong
  rows.) [§4 callout]
- `public-data-no-strings`: "Public data can be used any way, without
  citing." Reality: most reference and archive data have no use
  restrictions, but you cite the resource, release, and accessions, and
  some data (some UCSC tracks, controlled-access human data) carry
  terms. Probe: what goes in the methods for an Ensembl genome? [§8]

Revisited (`chapters:` gains `20-reference-data`): `sra-file-is-fastq`,
`downloaded-qualities-are-original` (§6), `chr-names-interchangeable`
(§3), `checksum-proves-correct` (already lists it).

## Links to other chapters and books

- **Builds on:** Chapter 3 (checksums, provenance, shared reference),
  6 (pipes, `awk`), 9 (DTN, `rsync`), 10 (job arrays, `$TMPDIR`,
  quotas, internet on compute nodes), 15 (names, digests, `.fai`, ENA,
  `.sra`), 17 (GTF anatomy), 18 (archive formats).
- **Leads to:** Chapter 21 (keeping API keys out of git), 23
  (toolkit and package caches, recording versions), 24 (BioContainers
  for sra-tools on clusters), 26 (nf-core's `--fasta`/`--gtf` and
  iGenomes; `nf-core/fetchngs` for downloading reads at scale, one
  forward sentence), 38 (SRA in the cloud); Genomics and
  Transcriptomics (which reference an analysis needs).

## Official links to include

- Ensembl FTP: <https://ftp.ensembl.org/pub/>; downloads help
  <https://www.ensembl.org/info/data/ftp/index.html>; REST
  <https://rest.ensembl.org/>; BioMart
  <https://www.ensembl.org/biomart/martview> (`/biomart/` alone is now
  a 404); legal/disclaimer
  <https://www.ensembl.org/info/about/legal/disclaimer.html>.
- UCSC downloads: <https://hgdownload.soe.ucsc.edu/downloads.html>;
  sacCer3 chromosomes folder; conditions of use
  <https://genome.ucsc.edu/conditions.html>.
- NCBI Datasets: <https://www.ncbi.nlm.nih.gov/datasets/>; CLI docs
  <https://www.ncbi.nlm.nih.gov/datasets/docs/v2/command-line-tools/download-and-install/>;
  E-utilities
  <https://www.ncbi.nlm.nih.gov/books/NBK25501/>; API keys (*to
  check*); NCBI policies <https://www.ncbi.nlm.nih.gov/home/about/policies/>.
- SRA Toolkit: <https://github.com/ncbi/sra-tools> and its wiki pages
  already linked in Chapter 15.
- ENA Portal API: <https://www.ebi.ac.uk/ena/portal/api/>; ENA
  downloading guide
  <https://ena-docs.readthedocs.io/en/latest/retrieval/file-download.html>.
- GEO: <https://www.ncbi.nlm.nih.gov/geo/>; GSE110004 series page.
- SGD: <https://www.yeastgenome.org/> (annotation source).
- INSDC: <https://www.insdc.org/> (policy).
- biomaRt on Bioconductor (if used).

## Further reading (candidates)

All eight verified with scite on 2026-12-14 (DOI resolves, no editorial
notices); none is in `references.bib` yet (*checked* with `grep`).
BibTeX to be fetched from the DOI at drafting. Final list: 3–6.

- **Dyer et al. 2025**, "Ensembl 2025", *NAR*,
  doi:10.1093/nar/gkae1071. What Ensembl holds and how releases work.
- **O'Leary et al. 2024**, "Exploring and retrieving sequence and
  metadata for species across the tree of life with NCBI Datasets",
  *Scientific Data*, doi:10.1038/s41597-024-03571-y. The `datasets`
  tool's design.
- **Katz et al. 2022**, "The Sequence Read Archive: a decade more of
  explosive growth", *NAR*, doi:10.1093/nar/gkab1053. SRA's formats,
  cloud copies, SRA Lite's origin.
- **O'Cathail et al. 2025**, "The European Nucleotide Archive in
  2024", *NAR*, doi:10.1093/nar/gkae975. ENA's services and APIs.
- **Clough et al. 2024**, "NCBI GEO: archive for gene expression and
  epigenomics data sets: 23-year update", *NAR*,
  doi:10.1093/nar/gkad965.
- **Perez et al. 2025**, "The UCSC Genome Browser database: 2025
  update", *NAR*, doi:10.1093/nar/gkae974.
- **Durinck et al. 2009**, "Mapping identifiers for the integration of
  genomic datasets with the R/Bioconductor package biomaRt", *Nature
  Protocols*, doi:10.1038/nprot.2009.97 (only if biomaRt is used).
- **Sayers et al. 2025**, "Database resources of the National Center
  for Biotechnology Information in 2025", *NAR*,
  doi:10.1093/nar/gkae979 (a map of NCBI; possibly too broad).

## Checks to capture

1. Every download re-run from pinned URLs by `scripts/ch20_values.sh`
   just before drafting. Ensembl 116 is the last numbered release and
   `www.ensembl.org` now serves the new site: check that
   `rest.ensembl.org`, the FTP folder, and every Ensembl link below
   still work.
2. `sum` output spacing on GNU (Linux), the Mac's GNU coreutils, and
   uutils (Ubuntu 26.04).
3. *Done 2026-12-15:* `curl` without `-f` on a 404: 196 bytes, exit 0.
4. *Done 2026-12-15:* `dna_rm`'s `N`s and the missing file sizes.
5. *Done 2026-12-15:* `_mRNA` arrived in release 94.
6. Where nf-core's test `genes.gtf` came from (iGenomes Ensembl
   R64-1-1, which release?), for §1's one sentence.
7. *Done 2026-12-15* (osx-64): `dataformat` field names and output.
8. Solving against the book's lock: *done 2026-12-15*
   (*Environment*). Still to do with this layout: fresh install on linux-64,
   osx-arm64, osx-64; post-link script runs; upgrade from the last
   published pair.
9. Chapter 15's four "after Chapter 20" listings with the tagged
   environment: output unchanged (or Chapter 15 re-captured).
10. §6's job on Nova, Ceres, Atlas: `prefetch` through Atlas's proxy;
    `$TMPDIR` set in jobs on each site; run time and `seff`; a killed
    task and a finished task resubmitted; peak scratch space.
11. *Done 2026-12-15* (osx-64): the toolkit's settings and what it
    leaves in `$HOME`.
12. *Done 2026-12-15:* E-utilities and Ensembl REST limits.
13. License wording: SGD (the others done 2026-12-15).
14. §7's final tabset output in the book's environment (both queries
    ran 2026-12-15); the optional `getBM()` query.
15. `datasets --dehydrated` / `rehydrate` on a cluster (named only).
16. Globus endpoints for ENA/NCBI (named in §6 only if they exist and
    are documented).
17. `sum -r` and Python's `zipfile` on Linux and WSL (Mac done).

## Drafting tasks (beyond the chapter itself)

1. `setup/pixi.toml`, `pixi.lock`, `env-versions.tsv` (*Environment*).
2. Catch-up: `LAST_KNOWN` 21, `tests/catchup/ch21.sh`, CI list,
   Chapter 20's first command at the end of `tests/catchup/ch20.sh`;
   shared-reference rows and step (*Decisions* 1).
3. Chapter 2's `tbl-setup-by-chapter`: the 21 row.
4. Chapter 15: re-run the "after Chapter 20" listings (*Checks* 9).
   (The GEO series in its accession table and exercise 7 was corrected
   to GSE107813 on 2026-12-15.)
5. `misconceptions.yml`: four new entries, four revisits.
6. `data/README.md`: rows for every new file (*Examples and data*); add
   GSE107813 beside GSE110004 in the RNA-seq data's Accession row.
7. `references.bib`: 3–6 entries from their DOIs.
8. `_variables.yml`: `ensembl-url`, and the same address in the
   catch-up script.
9. `index.qmd`: nothing changes (label stays core).
10. *Done 2026-12-15:* `PLAN_CHAPTERS.md`, the stub, and Chapter 15
    §10 say `sra` environment and `-e sra`.
11. `tests/apple-silicon/ch20.sh`.

## Austin's notes

-

## Decisions (Austin, 2026-12-14)

All seven open questions of the first draft, decided as recommended
(interactive selection); the plan text above follows them.

1. **A second shared reference.** `~/bioinf-computing-shared/references/
   yeast_R64-1-1_ensembl116/` (full genome `dna`, GTF, `CHECKSUMS`,
   `checksums.md5`, `README.md`, read-only; about 4.4 MB gzipped),
   installed by §4's routine, **not** linked into the project, so every
   later chapter's numbers stay on the test reference. Chapter 26 and
   the later books can point at it. The catch-up manifest gets a second
   shared path and a `[ "$STATE" -ge 21 ]` step.
2. **No `src/` script.** The download job lives in `ch20/jobs/`: other
   studies' reads do not belong in the RNA-seq project. The chapter
   claims no `src/` number, so its order with Chapters 17–19 does not
   matter for `src/`.
3. **§7's tabset: both tabs on Ensembl REST** (R `jsonlite`/`httr2`,
   Python `requests`; no new packages, *to check* that all three are
   already in the lock). *Checked 2026-12-15:* `requests` is not in the
   default environment, so the Python tab uses `pandas.read_json()` and
   the R tab `jsonlite::fromJSON()`: still no new packages. biomaRt
   named with one optional R box (not installed unless that box stays);
   `Bio.Entrez` named.
4. **SRA Toolkit in §6's main box**, ENA `curl` + MD5s as the second
   tab of a plain *SRA Toolkit | ENA* tabset.
5. **Ensembl release 116**, pinned as `release-116` in every URL; the
   `.63` file name is taught as a pitfall (record the release folder
   and the file name; read the README).
6. **No `wget` in the environment**; one curl-vs-wget table.
7. **CI tests only the manifest's downloads** and the tools'
   `--version` (plus the shared reference's `md5sum -c` and digest);
   no live calls to Ensembl or NCBI. `tests/catchup/ch20.sh` therefore
   ends with the offline command `pixi run seqkit fx2tab -n -i -l
   data/ref/genome.fa`.

8. **The SRA Toolkit gets its own environment, `sra`** (Austin,
   2026-12-15; replaces "sra-tools joins the book environment").
   Commands are `pixi run -e sra prefetch …`, as Appendix B does with
   `-e tools`. Why (*checked* that day): its Perl package needs Perl
   5.32 (the book has 5.44), so in the default environment 19 to 35
   existing packages would change version, depending on the platform,
   and Chapter 18's Feather file would be 2,265,498 bytes, not the
   2,263,698 it prints.

## Codex review (2026-12-15)

`chapter_20_codex_review.md`: eight main points, five smaller ones,
three suggestions. Each claim the plan depends on was re-run or read at
its source before the text above was changed.

**Taken:** the transcript join (3 matches, not none) · GSE107813 as the
runs' series, and experiments vs runs · what each identifier fixes,
Ensembl Genomes 63, no promise that releases stay online · six-field
sample sheet, "four-run practice sheet" · separate checks for SRA and
ENA · per-run folders and records in the job, reruns defined · the
shared reference's full install and the script changes it needs ·
nullable names and sorted output in §7 · JSON by field name, no `head`
after `gzip -dc` · fresh folder for the zip · narrower claims on
checksums, licenses, and rate limits · the accession chain table · an
offline opening · a no-cluster version of exercise 4.

**Taken differently:**

- **`requests`:** Codex offered the standard library or adding
  `requests`. `pandas.read_json()` is shorter, already in the
  environment, and mirrors R's `fromJSON()`.
- **`jq`:** Codex calls it the book's. It is in the lock only because
  another package needs it, so this chapter declares it (and
  r-jsonlite).
- **`unzip`:** instead of testing for it everywhere, Python's `zipfile`.
- **Chapter 15's GEO wording** was first listed under *Drafting tasks*,
  then corrected in Chapter 15 itself (2026-12-15).

**Not taken:**

- **Replacing the optional biomaRt box with a link.** *Decisions* 3
  keeps it. Codex's condition (check that the yeast dataset exists) is
  met; if the query fails at drafting, the link is the fallback.

**Found while checking, not in the review:** seqkit's `-s` ignores case
unless `-I` is given, so the two digests of one file differ (§3);
`prefetch -O` ending in the accession nests the folder twice (§6); the
three matching transcript IDs are the features Ensembl left without a
suffix (§4).

## Final review (2026-12-15)

Re-run and unchanged: §1's two queries, the three Ensembl files (`sum`
and MD5), the PRJNA307609 sheet (161 runs, all paired, two files each),
§6's toolkit commands, §7's tabset (126 genes, 44 without a name).

Changed above: the SRA Toolkit's own environment; the cluster environment updated before
the array; the sheet sorted; the `$HOME` cache pitfall replaced; the
BioMart host and link; sacCer3's terms; official links filled in; the
Apple silicon test.

## Open questions

- None open.

## As built (2026-12-15)

All *Drafting tasks* done. Where the chapter differs from the plan above:

- **biomaRt is named and linked, with no R box** (the fallback in *Codex
  review*): `getBM()` failed with HTTP 405 on Ensembl's new site and on
  its June 2026 archive.
- **The job writes `done.tsv` inside `<run>.tmp`, then renames**, so a
  folder with a run's name is always complete. The merged record is
  `ch20/provenance.tsv`.
- **The ENA route retries every curl error**, up to 8 times: ENA's
  server refused or dropped connections on the laptop and on Ceres.
- **Chromosome I of the test GTF has 117 CDS lines**, not 118: one is on
  `not_in_genome` (Chapter 17).
- **One check script, `scripts/ch20_values.py`**: it runs the chapter's
  own boxes and compares the output with what the chapter prints.

**Checked:** that script from a fresh install on the Intel Mac (105
outputs, 0 differ); catch-up tests 20 and 21; both versions of the job
as SLURM arrays on Nova, Ceres, and Atlas, 4 of 4 tasks each (on Ceres
and Atlas the ENA version ran before its retry count went from 5 to 8);
a finished task submitted again and exercise 4's two runs, on Nova and
Atlas; the toolkit route's MD5s are the same on all three clusters;
Apple silicon (GitHub Actions: 105 outputs, 0 differ); WSL, Ubuntu
26.04 with uutils coreutils (2026-12-16: catch-up test 20, then 105
outputs, 0 differ; `tree` lists files in another order there, which the
chapter says and the script allows); Chapter 15's `prefetch` and
`fasterq-dump` listings with the book's `sra` environment.

## After the Codex review of the draft (2026-12-16)

`reviews/chapter_20_codex_review.md`, each point re-checked first.

- **The job:** read IDs go to files, so a failed `seqkit` stops it; the
  dry run checks file names, MD5s, and sizes; reads without a mate stop
  it; each attempt has its own stage folder (`<run>.tmp.<job>`), renamed
  with `mv -T`; "already done" needs the same route and count and
  unchanged files. `ch20/provenance.tsv` is built from the sheet.
- **The shared reference** is copied under a temporary name, checked,
  then renamed.
- **GEO:** two of GSE110004's three series are RNA-seq, and GSE107813
  has a TPM table in its own folder (the draft said there was none).
- **Tests:** `tests/ch20-job.sh` (in `make check`, no internet) runs the
  job and the install with fake tools that fail; `ch20_values.py` also
  reports failing commands and tries ENA over the toolkit's folder.
- **Not taken:** an automatic comparison of Ensembl's `sum` values
  (reading the pairs is the lesson), a new folder for each NCBI
  download, separate output folders per route.

**Checked again 2026-12-16** after these changes: 128 outputs on the
Intel Mac, 0 differ; `tests/ch20-job.sh` on the Mac and on Nova, Ceres,
and Atlas; the job as SLURM arrays on all three clusters: six toolkit
runs (same MD5s on all three), a finished task again, ENA refused over the
toolkit's folder, four ENA runs, and two jobs fetching the same run at
once (one finishes, the other stops at `mv -T`). Apple silicon (GitHub
Actions): 128 outputs, 0 differ. WSL, Ubuntu 26.04 (2026-12-17, fresh
install): `tests/ch20-job.sh`, catch-up test 20, then 128 outputs, 0
differ.
