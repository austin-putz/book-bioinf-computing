---
title: "Chapter 20 — Reference data and public repositories"
subtitle: "Chapter plan · core · draft"
date: 2026-12-14
---

**Part:** IV — Data, formats, and references · **Label:** core ·
**Status:** draft, 2026-12-14; open questions decided by Austin
2026-12-14 (*Decisions* near the end); no Codex review yet.
Numbers marked *checked* were run on the Intel Mac on 2026-12-14
against the live servers (Ensembl release 116, UCSC `sacCer3`, NCBI
E-utilities and Datasets, ENA, GEO), with seqkit 2.14.0 from the book
environment and, for the tools this chapter adds, a **scratch pixi
environment** (sra-tools 3.4.1, ncbi-datasets-cli 18.42.0; osx-64) in
a scratch folder, not the reader's folder. Anything not run is *to
check* and listed under *Checks to capture*.

Written while Chapters 17–19 are at different stages: their plans
are drafts (2026-12-14), Chapter 19's written alongside this one. The
places where this plan depends on them (`src/` number, `pixi.toml`,
`LAST_KNOWN`) are under *Decisions* 1–2.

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
  15 §10's first look; adds the SRA Toolkit (sra-tools) to the book
  environment, so readers run Chapter 15's `prefetch`/`fasterq-dump`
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
  Ensembl since release 95 at the latest, and `NM_001180043.1` in
  NCBI's GTF (*checked*). Gene IDs (`YAL068C`) match across all three;
  a join on transcript IDs between the test GTF and Ensembl 116 finds
  none.
- **A file name's number is not always the release** (§4): Ensembl
  release 116's yeast GTF is `Saccharomyces_cerevisiae.R64-1-1.63.gtf.gz`,
  byte-identical (uncompressed) to release 115's `….115.gtf.gz`, though
  the README says the number is "the version of Ensembl from which the
  data was exported" (*checked*). Pin the release folder in the URL,
  never `current_…`, and record both.
- **`current_…` moves** (§2): `pub/current_fasta/` is a moving link;
  `pub/release-116/` stays (and `pub/current_gtf/` answered 404 on
  2026-12-14, while `pub/current/gtf/` works, *checked*).
- **GEO's supplementary files** (§5): GSE110004's only download is a
  2.4 GB `GSE110004_RAW.tar` of bigWig tracks, listed in an 8.4 KB
  `filelist.txt` (*checked*): read the list before the tar. GEO holds
  processed files; the reads are in SRA/ENA (Chapter 15 exercise 7).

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
    (laptop, after Chapter 20)" use `pixi run prefetch`,
    `pixi run fasterq-dump`, `pixi run vdb-config`. **This chapter adds
    sra-tools so they run as printed** (§6), and "covers the rest:
    downloading every run of a study from a sample sheet, in a job on
    the cluster, and recording where each file came from" (§6).
  - Summary table rows: "names missing from a reference" and "a run's
    files and MD5s" point here; "`.sra` to FASTQ … (SRA Toolkit, from
    Chapter 20)".
  - Misconceptions `sra-file-is-fastq`, `downloaded-qualities-are-original`
    (revisited in §6); `checksum-proves-correct` already lists
    `20-reference-data` (§2, §3).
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
`md5sum`, seqkit, `datasets`, `prefetch`, `fasterq-dump`, `sbatch`).
R | Python tabsets (R first, same output) appear only in §7, where the
languages are the usual way to query annotation services.

**Input state.**

| Input | From | Needed for |
|:------|:-----|:-----------|
| shared reference `genome.fa`, `genome.fa.fai`, `genes.gtf.gz` | Chapters 3, 15 | §3, §4 comparisons |
| the book environment at this chapter's tagged release | Chapter 2 | sra-tools, ncbi-datasets-cli |
| Chapter 15's `ch15/ena/SRR3198504*` | not needed (re-downloaded in §6) | — |
| a cluster account | Chapter 9–10 | §6's job (readers without one read the captured output) |

## Outcome and check

- **Outcome:** readers can choose a reference release from Ensembl,
  NCBI, or UCSC and say what the choice fixes (assembly, annotation,
  names); download it from a pinned URL; check it against the
  provider's checksums, whatever kind they are; show that two
  providers' files hold the same sequences; record its source in a
  README; download every run of a study with the SRA Toolkit or ENA in
  a cluster job, checked; query Ensembl and NCBI from the shell and from
  R or Python; and say how to cite and what license applies.
- **Check (laptop, no cluster):** the Ensembl chromosome I readers
  downloaded holds the same sequence as the book's reference, with a
  different name in one case and a different file MD5:

  ```{.bash filename="Terminal (laptop)"}
  # -n -i: ID only; -l: length; -s: MD5 of the sequence; -I: case counts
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

## Learning goals (draft of the opening callout)

By the end of this chapter you should be able to:

1. Name what a reference release fixes (assembly, annotation, sequence
   names) and find it for a file from Ensembl, NCBI, or UCSC.
2. Download a reference from a pinned URL and check it against the
   provider's checksums, whether they are MD5s or `sum` values.
3. Show that two downloads hold the same sequences, and record a
   download's source, release, date, and checksums in a README.
4. Download every run of a study with the SRA Toolkit or from ENA, in
   a job on the cluster, and check each file against the archive.
5. Query Ensembl and NCBI from the shell and from R or Python, and say
   how to cite public data and what its terms allow.

## Before you start (callout) and the catch-up script

Same form as Chapters 11–18 (`plans/book_folder_setup.md`; checklist
in `setup/README.md`, *Adding a chapter*):

- **Know:** checksums and provenance (`@sec-organizing-projects-raw`)
  · pipes and `cut`/`awk` (`@sec-text-tools`) · the transfer node
  (`@sec-working-remotely`) · job arrays (`@sec-hpc-slurm`, the array
  section) · sequence names and digests (`@sec-fasta-fastq`, §4) ·
  reads from the archives (`@sec-fasta-fastq-archives`).
- **Have:** on the laptop, the book folder as Chapter 19 leaves it:
  the book environment at this chapter's tagged release (it adds the
  SRA Toolkit and NCBI's `datasets`; a reader who installed the
  finished book in Chapter 2 already has them), the shared reference
  `data/ref/` with `genome.fa` and its `.fai` (Chapters 3 and 15).
  For §6, a cluster account and the book folder there (Chapters 9–10);
  readers without one follow the captured output. Pre-flight line for
  readers who edited their `pixi.toml`: `pixi run prefetch --version`
  and `pixi run datasets --version` (*to check* the exact message when
  missing). Ends "Skipped ahead? On the laptop: `bash
  ~/bioinf-computing-setup.sh 20` (@sec-book-setup-skipping)".
- **Adds to the project:** a second reference folder in the shared
  area, not linked into the project, so every later number stays the
  same (*Decisions* 1). Practice files in
  `~/bioinf-computing/ch20/`: `ensembl/`, `ucsc/`, `ncbi/`, `sra/`,
  `runs/`, `jobs/`, `runs.tsv`. So drafting includes:
  - **Environment:** sra-tools and ncbi-datasets-cli join
    `setup/pixi.toml` (*Environment*); a new pair row at the end of
    `setup/env-versions.tsv`; lock re-solved once with Chapters 17–19's
    changes if they ship together.
  - **Snapshot / manifest:** for the shared reference (*Decisions* 1),
    manifest rows with a new source `ensembl` (base
    `https://ftp.ensembl.org/pub/release-116/` as `ensembl-url` in
    `_variables.yml`), `@shared2/`-style paths (*to decide*: the
    manifest's `@shared/` names one folder today), and a `[ "$STATE"
    -ge 21 ]` step that writes the folder's `README.md` and
    `checksums.md5` and makes it read-only (Chapter 15's install
    routine). No snapshot of `ch20/`.
  - **Script:** `LAST_KNOWN` raised to 21 (Chapter 19's drafting
    raises it to 20 first).
  - **Test:** `tests/catchup/ch21.sh`: `prefetch --version` and
    `datasets --version` run; `vdb-config` left as installed (no
    prompt, no write to the real home: the test's `HOME` is temporary);
    the shared Ensembl reference passes `md5sum -c` and its
    chromosome I digest is `6681ac2f…`; then Chapter 21's first
    command. Add 21 to CI's list in `.github/workflows/catchup.yml`.
    No live calls to Ensembl or NCBI beyond what the manifest download
    already does (*Decisions* 7; ENA refused about one connection in
    three in Chapter 15's capture).
  - **`tests/catchup/ch20.sh`** (written with Chapter 19) ends with
    an offline Chapter 20 command, `pixi run seqkit fx2tab -n -i -l
    data/ref/genome.fa` (*Decisions* 7), not §1's REST `curl`.
  - **Chapter 2:** `tbl-setup-by-chapter` gets the **21** row: "the
    SRA Toolkit and NCBI Datasets in the book environment
    (@sec-reference-data)" plus the Ensembl release-116 shared reference.
  - **Chapter 15:** the four "after Chapter 20" listings re-run with
    the tagged environment; the labels stay (they still tell a reader
    of Chapter 15 why the command fails there).
  - **Done when** `make check` and `HOME=$(mktemp -d) bash
    tests/catchup/run.sh 21` pass.

### Environment

Proposed for `setup/pixi.toml`, default environment
(`[feature.formats.dependencies]`, beside samtools; pinned like the
other command-line tools because their output is printed):

```toml
# Downloading public data (Chapter 20), pinned the same way.
sra-tools = "3.4.*"          # prefetch, fasterq-dump, vdb-config
ncbi-datasets-cli = "18.*"   # datasets, dataformat: NCBI genomes and genes
```

- Both available for linux-64, osx-arm64, osx-64 (*checked* with
  `pixi search`, 2026-12-14: sra-tools 3.4.1, ncbi-datasets-cli
  18.42.0). Installed together in a scratch environment on osx-64
  (*checked*); solve **with the book's lock** *to check*.
- sra-tools has a post-link script (Chapter 15's plan); Chapter 15 §2
  already sets pixi's post-link option, so it runs (*to check* in the
  fresh install).
- **Not added:** `wget` (curl is everywhere; `wget` is named in one
  table: present on most Linux clusters, absent on macOS unless
  Homebrew; *to check* on the three clusters), `entrez-direct` (the
  E-utilities through `curl` are enough here; `esearch`/`efetch` named),
  `r-biomart`, `r-rentrez` (*Decisions* 3).
- `datasets` is a single Go binary (Chapter 11's "what your tools are
  written in": one sentence).

## Sections

Same pattern as Chapters 1–18: each section opens with something
readers run or work out, then names the idea. **Working directory:**
the project folder (`cd ~/bioinf-computing`); practice files in `ch20/`
(`mkdir -p ch20` in §1). §1–§5 and §7 run on the **laptop** in
seconds (downloads of 0.07–6 MB; the full yeast genome is 3.8 MB
gzipped). §6 runs on the laptop and then as a **cluster job**.

**Two sittings** (core): §1–§4 (references), §5–§8 (reads, services,
licenses).

1. **Where references come from.** Learning-goals and Before-you-start
   callouts. *Start hands-on:* the reference readers have used since
   Chapter 3 is chromosome I of yeast, `>I`, 230,218 bases. Ask
   Ensembl what it knows about that genome:

   ```{.bash filename="Terminal (laptop)"}
   mkdir -p ch20
   # Ensembl's REST service: facts about one species' assembly, as JSON
   curl -fsS 'https://rest.ensembl.org/info/assembly/saccharomyces_cerevisiae?content-type=application/json' |
     head -c 240; echo
   ```

   Output (*checked* 2026-12-14, cut by `head -c`; the chapter prints
   the start, with "…"):
   `{"karyotype":["I","II",…,"XVI","Mito"],"assembly_name":"R64-1-1",
   "genebuild_method":"import","assembly_accession":"GCA_000146045.2",…`
   and `top_level_region` with `I` of length 230218. Then the same
   question to NCBI with `datasets` (§5 installs nothing new: it came
   with the environment):

   ```{.bash filename="Terminal (laptop)"}
   # One genome's summary from NCBI; jq-free: dataformat makes a table
   pixi run datasets summary genome accession GCF_000146045.2 \
     --as-json-lines |
     pixi run dataformat tsv genome \
       --fields accession,assminfo-name,annotinfo-name,annotinfo-release-date
   ```

   (*to check*: the exact `dataformat` field names; the values are
   *checked* from the JSON: assembly name `R64`, annotation "SGD
   R64-5-1", released 2026-07-10, paired GenBank assembly
   `GCA_000146045.2`.) *Then name it* (`tbl-ch20-providers`,
   `fig-reference-sources`): an **assembly** is the sequence (R64-1-1,
   accession `GCA_000146045.2` in GenBank, `GCF_000146045.2` in
   RefSeq); an **annotation** is the genes placed on it, with its own
   version; a **release** is one provider's dated package of both, with
   its own names. The model organism database (SGD for yeast) makes the
   annotation; INSDC (GenBank/ENA/DDBJ) holds the submitted assembly;
   Ensembl, NCBI RefSeq, and UCSC repackage it, each with its own
   chromosome names (Chapter 15's alias table) and release cycle.
   Key idea: "A reference is not one file: it is an assembly, an
   annotation, and a set of names, from one release of one provider.
   Record all of them." Where nf-core's test reference came from: one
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
   lists **`sum`** values. They match. A `sum` is a weak check (16
   bits: about one chance in 65,536 that a damaged file matches), good
   for catching a broken download, not for proving identity; record
   your own MD5 beside it (Chapter 3). *Then two other providers:* UCSC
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
   - **Pin the release** in the URL (`release-116`, `sacCer3`,
     `GCF_000146045.2`), never `current_…` or "latest": a script run
     next year must fetch the same file. (`current_fasta/` today
     points at 116; `current_gtf/` answered 404 while `current/gtf/`
     works, *checked*: links like these change.)
   - **Fail loudly**: `curl -f` (an error page saved as the file is
     the classic silent failure: without `-f`, a 404 page is written
     under the FASTA's name and exit status is 0; *to check* the
     page's size), `--retry` (Chapter 15), `-C -` to resume a large
     download. `wget` equivalents in the table (`wget -c`, `-nc`).
   - **Check, then record** (Chapter 3): the provider's checksum
     first, then your own MD5 into `checksums.md5`, and the URL,
     release, and date into the README (§4).
   Misconception `provider-checksum-is-md5`; revisit
   `checksum-proves-correct` (a match proves you got the provider's
   file, not that it is the right release). [`tbl-ch20-checksums`,
   `tbl-ch20-curl-wget`; pitfall (`curl` without `-f`);
   misconception callout; self-check]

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
   says the bytes are the provider's; a **sequence digest** says two
   files hold the same sequence whatever the header, line width, or
   compression (Chapter 15 §4, now on real downloads). *Then the three
   Ensembl flavors* (Chapter 15's promise): download `dna_sm` (and
   `dna_rm` in exercise 1):

   - `dna_sm` chromosome I: 73,528 bytes; 18,841 lowercase bases
     (soft-masked repeats); digest with `-I` differs (`f2411bf8…`),
     the same as `dna` after `seqkit seq -u` (*checked*).
   - `dna_rm`: repeats as `N` (*to check*: count of `N`).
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
   $ gzip -dc ch20/ensembl/genes_116.gtf.gz | head -n 5
   #!genome-build R64-1-1
   #!genome-version R64-1-1
   #!genome-date 2011-09
   #!genome-build-accession GCA_000146045.2
   #!genebuild-last-updated 2018-10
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
   gene lines); Ensembl renamed transcripts `…_mRNA` by release 95
   (*checked*: 90 bare, 95 suffixed; releases 91–94 *to check*), added
   gene lines (Chapter 17's promise), and on chromosome I has 126
   genes, 2 more than the test file (`YAR071W`, `YAR073W`, `YAR075W`
   added, `YAR062W` gone, *checked*). NCBI's GTF for the same assembly
   (§5) calls the transcript `NM_001180043.1` and the chromosome
   `NC_001133.9`. `tbl-ch20-ids`: one gene, three files. **Gene IDs
   agree; transcript IDs do not.** A count table made with one
   annotation joined to another on transcript IDs matches nothing (or,
   worse, only some). *The file name's number:* release 116's file is
   `….63.gtf.gz`, identical inside to release 115's `….115.gtf.gz`
   (*checked* with `cmp`), though Ensembl's README says the number is
   the Ensembl version: record the **release folder** and the file
   name, and read the README. *Then record it:* a **reference README**
   (`tbl-ch20-readme`, the template readers fill in): provider and
   release, URLs, download date, assembly name and accession,
   annotation version (`genebuild-last-updated`), sequence names
   style, the provider's checksums and your MD5s, the command that
   fetched it, the license (§8). For the shared reference
   (*Decisions* 1), this is its install: download → check →
   README + `checksums.md5` → read-only, as Chapter 15 §3. Pitfall:
   mixing a genome from one release with a GTF from another. Ensembl
   keeps every release online, so an exact rerun is possible only if
   the release was recorded. [`tbl-ch20-ids`, `tbl-ch20-readme`;
   pitfall; misconception `same-assembly-same-annotation`; self-check]

5. **NCBI Datasets and GEO.** *Start hands-on:* the whole yeast genome
   and NCBI's annotation in one command:

   ```{.bash filename="Terminal (laptop)"}
   cd ch20/ncbi
   # download genome: one assembly; --include: which files to put in
   pixi run datasets download genome accession GCF_000146045.2 \
     --include genome,gtf --filename yeast_R64.zip
   unzip -q yeast_R64.zip
   # The package lists its own MD5s; -c checks them all
   md5sum -c md5sum.txt
   cd ../..
   ```

   (*checked* 2026-12-14: 6,140,959-byte zip; `md5sum.txt` lists 4
   files, all `OK`; the FASTA 12,310,392 bytes, the GTF 27,121,814;
   `datasets` prints a progress line, shown trimmed.) `tree` of the
   unzipped folder (`ncbi_dataset/data/GCF_000146045.2/…_genomic.fna`,
   `genomic.gtf`, `assembly_data_report.jsonl`); the GTF's header
   (`#!annotation-source SGD R64-5-1`) and first transcript line
   (`NC_001133.9 RefSeq transcript 1807 2169 … transcript_id
   "NM_001180043.1"`, *checked*). One paragraph: Datasets also fetches
   genes, proteins, and taxon-wide sets; `--dehydrated` and `datasets
   rehydrate` for large downloads on the cluster (named; *to check*).
   *Then GEO* (shell): GEO holds a study's description and processed
   files; the reads are in SRA. GSE110004's supplementary folder:

   ```{.bash .transcript filename="Terminal (laptop)"}
   $ base=https://ftp.ncbi.nlm.nih.gov/geo/series/GSE110nnn/GSE110004/suppl
   $ # Read the list first: the tar is 2.4 GB
   $ curl -fsS "$base/filelist.txt" | head -n 4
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
   hands-on, laptop:* the toolkit is now in the environment; run
   Chapter 15's listings as printed (`pixi run prefetch -O ch20/sra
   SRR3198504`, `fasterq-dump`), compare with Chapter 15's captured
   output, and check counts against ENA's `read_count` (11,664).
   New here, in a short transcript:
   - `fasterq-dump --threads 2 --temp "$TMPDIR"` (temporary space,
     Chapter 10's node-local tier) and `gzip` afterwards (no compress
     option; Chapter 15);
   - `vdb-config` and where the toolkit keeps its settings and cache
     (`~/.ncbi/user-settings.mkfg`; *to check*), and the HPC pitfall:
     point the cache at project or scratch storage, not `$HOME`
     (Chapter 10's quotas; same pattern as Chapter 23's package
     caches).
   *Then every run of a study from a sample sheet.* The book's study
   is 108 GB (Chapter 15 exercise 7), so practice on small runs of
   SRR3198504's study, PRJNA307609 (161 paired runs, 31 GB in all;
   the four smallest are 0.67–2.6 MB, *checked*). Build the sheet from
   ENA:

   ```{.bash filename="Terminal (laptop or login node)"}
   # Every run of the study, with layout, pairs, and FASTQ sizes
   curl -fsS 'https://www.ebi.ac.uk/ena/portal/api/filereport?accession=PRJNA307609&result=read_run&fields=library_layout,read_count,fastq_md5' \
     > ch20/PRJNA307609.tsv
   # The sheet: a header, then four chosen runs (rows by name)
   { head -n 1 ch20/PRJNA307609.tsv
     grep -E '^SRR3198(407|504|511|421)\b' ch20/PRJNA307609.tsv; } > ch20/runs.tsv
   ```

   (*sketch*: the selection line and columns; the four runs and their
   pairs are *checked*: SRR3198407 6,060, SRR3198504 11,664,
   SRR3198511 10,859, SRR3198421 22,762.) Then the job, in Chapter
   10's array form (`ch20/jobs/fetch_runs.sbatch`, *sketch*; final
   box at drafting): one task per row; `fasterq-dump --threads
   "$SLURM_CPUS_PER_TASK" --temp "$TMPDIR"` into `ch20/runs/`; `gzip`;
   **checks**: reads in each file = the sheet's `read_count`, both
   mates the same count, quality characters not all one value (SRA
   Lite, Chapter 15); writes through `.tmp` names then `mv`; appends
   one provenance line per run to `ch20/runs/provenance.tsv` (run,
   tool and version, date, files, read counts, MD5 of each output).
   `--dry-run` as in Chapter 10. **ENA alternative** (`curl` + ENA's
   MD5s, Chapter 15's loop) as the second tab of a plain tabset
   (*SRA Toolkit | ENA*), not R | Python; the toolkit is the main
   box (*Decisions* 4). *Where to run it:* compute nodes reach the
   internet on all three book clusters (Appendix A; Atlas through a
   proxy that `curl` and, *to check*, `prefetch` honor); a login node
   is for a quick `filereport`, not for downloads; for **large**
   transfers (a whole 100 GB study), the site's DTN or Globus (ENA and
   NCBI endpoints *to check*), with Chapter 9's `rsync`/checksum
   habits. Disk estimate before submitting: `fastq_bytes` from
   `filereport` summed, times ~4 for uncompressed `fasterq-dump`
   output plus temp space (Chapter 15's "17× the `.sra`"; *to check*
   on one run). One sentence: SRA's data are also on AWS and Google
   Cloud (Chapter 38). Misconceptions revisited:
   `sra-file-is-fastq`, `downloaded-qualities-are-original`.
   [`fig-download-job` (stepped); `tbl-ch20-read-routes` (Chapter
   15's routes table extended with "in a job" and "check after");
   pitfall (toolkit cache in `$HOME`); self-check]

7. **Asking the services directly: REST, Entrez, BioMart.** *Start
   hands-on, shell:* one gene from Ensembl's REST service:

   ```{.bash filename="Terminal (laptop)"}
   # lookup/id: one gene by its ID; expand=1: with its transcripts
   curl -fsS 'https://rest.ensembl.org/lookup/id/YAL068C?content-type=application/json;expand=1' \
     > ch20/YAL068C.json
   ```

   then pick fields out (`grep -o` on two keys, or Python's `json.tool`
   for a readable view; no `jq` in the environment, *to decide*): name
   `PAU8`, assembly `R64-1-1`, transcript `YAL068C_mRNA`, chromosome
   `I`, 1807–2169, strand −1 (*checked*): the same answer as §4's GTF
   line, from a service. Then NCBI's E-utilities: `esearch` on SRA for
   `PRJNA421472` gives `<Count>18</Count>` (*checked*), matching
   Chapter 15 exercise 7. *Then name it:* a **REST API** is a web
   address that returns data instead of a page; E-utilities (`esearch`
   → IDs, `efetch` → records, `esummary`) are NCBI's; Ensembl REST is
   Ensembl's; **BioMart** answers table-shaped questions (all genes on
   chromosome I with their names and coordinates). Rules of the road
   (`tbl-ch20-apis`): NCBI allows 3 requests a second without an API
   key, 10 with one (*to check* current numbers); Ensembl REST limits
   per second and per hour (*to check*); put an API key in an
   environment variable, never in a script you commit (Chapter 21);
   identify yourself as the service asks (Entrez's `tool`/`email`
   with a placeholder in the book); pin the release where the service
   allows it (Ensembl's archive sites, e.g. `e115.rest.ensembl.org` /
   BioMart archive hosts, *to check*). *R | Python tabset*: the same
   question both ways, "every gene on chromosome I with its name, from
   Ensembl" → 126 rows, matching §4, both tabs on Ensembl REST's
   `overlap/region` (R `jsonlite`/`httr2` | Python `requests`;
   *Decisions* 3); biomaRt's `getBM()` in one optional R box. Outputs
   *to check*. [`tbl-ch20-apis`; tabset;
   pitfall (API key in a committed script); self-check]

8. **Licenses and citation.** *Start with a question:* you used
   Ensembl's genome, ENA's reads, and a GEO series in a thesis
   chapter. What do you owe, and to whom? *Then `tbl-ch20-terms`*:
   provider · terms · what to cite:
   - Ensembl: "imposes no restrictions on access to, or use of, the
     data provided" (*checked*, legal page; software Apache 2.0); cite
     the release and the current Ensembl paper.
   - NCBI (GenBank, RefSeq, SRA, GEO): NCBI places no restrictions on
     use, but notes that submitters may claim patent or other rights
     (*to check* exact wording on NCBI's policies page); cite
     accessions and the resource paper.
   - ENA/INSDC: the INSDC policy of free and unrestricted access
     (*to check* wording).
   - UCSC: data freely usable for most tracks, some tracks with their
     own restrictions; the browser's software has a separate license
     (*to check*).
   - SGD (the yeast annotation's source): *to check*.
   - nf-core test data: MIT (the book's own case, `data/README.md`).
   **How to cite in a methods section** (one model paragraph):
   provider, release, assembly accession, annotation version, download
   date; read accessions at study level (`PRJNA…`/`GSE…`), runs in a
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
| `fig-download-job` | 6 | stepped (5 steps) | Sheet row → task → `fasterq-dump` into `$TMPDIR` → checks (counts, mates, qualities) → `mv` and a provenance line; one sentence per step. |

### Interactive figure (Observable JS, optional)

- None.

### Tables (§5)

| Label | Section | Columns |
|:------|:-------:|:--------|
| `tbl-ch20-providers` | 1 | Provider · what it holds · assembly name · chromosome I name · release cycle · download site |
| `tbl-ch20-checksums` | 2 | Provider · file · kind (`sum`, MD5) · command to check |
| `tbl-ch20-curl-wget` | 2 | Task · `curl` · `wget` (fail on error, keep name, resume, retry, quiet) |
| `tbl-ch20-masking` | 3 | Ensembl file · repeats shown as · chromosome I size · use |
| `tbl-ch20-ids` | 4 | Source · chromosome · gene ID · transcript ID (YAL068C/PAU8 in test GTF, Ensembl 116, NCBI) |
| `tbl-ch20-readme` | 4 | Field · example for the Ensembl download (the README template) |
| `tbl-ch20-geo` | 5 | Archive · holds · accession prefix · how to download |
| `tbl-ch20-read-routes` | 6 | Route · tool · in a job · check after (extends Chapter 15's `tbl-read-downloads`) |
| `tbl-ch20-apis` | 7 | Service · example address · limit · key/identity · R · Python |
| `tbl-ch20-terms` | 8 | Provider · terms · cite |
| `tbl-ch20-commands` | 8 | Task · command (closing quick reference) |

### Code (§6)

- **Where commands run:** laptop for §1–§5, §7; §6 laptop, then
  `filename="Terminal (login node)"` for `sbatch`, and the job script
  as `filename="ch20/jobs/fetch_runs.sbatch"`.
- **Output layout:** transcripts for checks that belong together (§2
  checksums, §4 counts and IDs, §5 GEO); plain box + `.console` for
  single outputs (the check); long JSON cut with `head -c` and said so.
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
| 4 | Pitfall | Genome from one release, GTF from another. |
| 4 | Misconception | `same-assembly-same-annotation` |
| 6 | Pitfall | The SRA Toolkit's cache in `$HOME` fills the quota. |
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
    on `transcript_id`: zero rows. Why? (Transcript IDs changed,
    `YAL068C` vs `YAL068C_mRNA`; join on gene ID or use one release.)
  - §5: Where are GSE110004's reads? (SRA/ENA, via BioProject
    PRJNA421472; GEO has bigWigs.)
  - §6: Your download job's FASTQ has 11,664 reads per file and every
    quality is `?`. Done? (No: SRA Lite; fetch the full form or ENA.)
  - §7: Where does an NCBI API key go? (An environment variable, not
    the script.)
  - §8: Is Ensembl's genome free to use in a commercial project?
    (Ensembl imposes no restrictions; cite it.)
- **Exercises** (core: required 1–4; run, inspect, adapt):
  1. **The third flavor.** Download `dna_rm` chromosome I, check it
     against `CHECKSUMS` with `sum`, count its `N`s, and say why its
     digest differs from `dna`'s. (*to check*: values.)
  2. **Which release changed it?** Download the yeast GTF from
     releases 90 and 95 and find the first that writes
     `YAL068C_mRNA`. (*checked*: 90 bare, 95 suffixed.)
  3. **A README for your reference.** Fill `tbl-ch20-readme` for the
     NCBI Datasets download of §5, including its MD5s and the command.
  4. **Every run, on the cluster.** Run §6's job for the four runs;
     then add two more runs to `ch20/runs.tsv` and resubmit only those
     tasks (`--array=5-6`). Check `provenance.tsv`.
  5. **(optional) The same question, two services.** Count genes on
     chromosome I with Ensembl REST/BioMart and in NCBI's GTF; explain
     any difference (126 in Ensembl 116; NCBI *to check*).
  6. **(optional) Estimate before you fetch.** From `filereport`,
     total `fastq_bytes` for all of PRJNA421472 and the disk
     `fasterq-dump` would need; which storage tier would you use?

## Examples and data

- **Toy examples:** none needed beyond real downloads (all small).
- **Downloads** (all *checked* 2026-12-14; sizes in bytes):

  | File | Source | Size | Checksum (provider's) |
  |:-----|:-------|-----:|:----------------------|
  | `Saccharomyces_cerevisiae.R64-1-1.dna.chromosome.I.fa.gz` | Ensembl release-116 | 71,530 | `sum` 33268 70; MD5 `a48ac5b4cde93f4ffcbabb7ac98671f2` |
  | `…dna_sm.chromosome.I.fa.gz` | Ensembl release-116 | 73,528 | MD5 `60538926ca4986e9e29e6427912e74e0` |
  | `…dna.toplevel.fa.gz` | Ensembl release-116 | 3,784,201 | MD5 `5ae49d2d22cd977abdd6b054b94c544d` |
  | `Saccharomyces_cerevisiae.R64-1-1.63.gtf.gz` | Ensembl release-116 | 595,453 | `sum` 20171 582 |
  | `Saccharomyces_cerevisiae.R64-1-1.115.gtf.gz` | Ensembl release-115 | *to check* | same content uncompressed as `.63` |
  | `chrI.fa.gz` | UCSC sacCer3 | *to check* | MD5 `a203f2c750a38eb78f8a9496179bf5f2` |
  | `NC_001133.9.fa` | NCBI efetch | *to check* | none published |
  | `yeast_R64.zip` (Datasets) | NCBI GCF_000146045.2 | 6,140,959 | `md5sum.txt` inside (4 files) |
  | SRR3198407/504/511/421 | ENA / SRA, PRJNA307609 | 0.67–2.6 MB each | ENA `fastq_md5` |

  Chromosome I digest (`seqkit fx2tab -n -i -s -I`) in every unmasked
  file: `6681ac2f62509cfc220d78751b8dc524`; soft-masked:
  `f2411bf81d931a7a00881722af4d67ae`.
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
  annotation releases; transcript IDs and gene sets change (124 vs 126
  transcripts on chromosome I; `YAL068C` vs `YAL068C_mRNA` vs
  `NM_001180043.1`). Probe: counts from one GTF, gene names from
  another release; what can go wrong? (Unmatched or wrong rows.) [§4
  callout]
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
  <https://www.ensembl.org/biomart/>; legal/disclaimer
  <https://www.ensembl.org/info/about/legal/disclaimer.html>.
- UCSC downloads: <https://hgdownload.soe.ucsc.edu/downloads.html>;
  sacCer3 chromosomes folder; conditions of use (*to check* URL).
- NCBI Datasets: <https://www.ncbi.nlm.nih.gov/datasets/>; CLI docs
  (*to check* URL); E-utilities
  <https://www.ncbi.nlm.nih.gov/books/NBK25501/>; API keys (*to
  check*); NCBI policies (*to check* URL).
- SRA Toolkit: <https://github.com/ncbi/sra-tools> and its wiki pages
  already linked in Chapter 15.
- ENA Portal API: <https://www.ebi.ac.uk/ena/portal/api/>; ENA
  downloading guide (*to check* URL).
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
   just before drafting; Ensembl 117 may be out by then: keep 116
   pinned regardless (*Decisions* 5).
2. `sum` output spacing on GNU (Linux), the Mac's GNU coreutils, and
   uutils (Ubuntu 26.04).
3. `curl` without `-f` on a 404 from Ensembl: file size and exit status.
4. `dna_rm` chromosome I `N` count; UCSC `chrI.fa.gz` and NCBI file
   sizes; release-115 GTF size.
5. Ensembl releases 91–94: when `_mRNA` arrived (exercise 2 only needs
   90 vs 95).
6. Where nf-core's test `genes.gtf` came from (iGenomes Ensembl
   R64-1-1, which release?), for §1's one sentence.
7. `dataformat tsv genome --fields …` names and output.
8. sra-tools + ncbi-datasets-cli solved into the **book's** lock with
   Chapters 17–19's changes; fresh install on linux-64, osx-arm64,
   osx-64; post-link script runs; upgrade from the last published pair.
9. Chapter 15's four "after Chapter 20" listings with the tagged
   environment: output unchanged (or Chapter 15 re-captured).
10. §6's job on Nova, Ceres, Atlas: `prefetch` through Atlas's proxy;
    `$TMPDIR` set in jobs on each site; run time and `seff`.
11. The toolkit's settings and cache location and how to move it
    (`vdb-config`, non-interactive).
12. NCBI and Ensembl rate limits and API-key rules, current pages.
13. License wording: NCBI policies, INSDC, UCSC, SGD.
14. §7 tabset outputs, both languages (after *Decisions* 3).
15. `datasets --dehydrated` / `rehydrate` on a cluster (named only).
16. Globus endpoints for ENA/NCBI (named in §6 only if they exist and
    are documented).

## Drafting tasks (beyond the chapter itself)

1. `setup/pixi.toml`, `pixi.lock`, `env-versions.tsv` (*Environment*).
2. Catch-up: `LAST_KNOWN` 21, `tests/catchup/ch21.sh`, CI list,
   Chapter 20's first command at the end of `tests/catchup/ch20.sh`;
   shared-reference rows and step (*Decisions* 1).
3. Chapter 2's `tbl-setup-by-chapter`: the 21 row.
4. Chapter 15: re-run the "after Chapter 20" listings (*Checks* 9).
5. `misconceptions.yml`: four new entries, four revisits.
6. `data/README.md`: rows for every new file (*Examples and data*).
7. `references.bib`: 3–6 entries from their DOIs.
8. `_variables.yml`: `ensembl-url` (if the manifest uses it).
9. `index.qmd`: nothing changes (label stays core).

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
   already in the lock). biomaRt named with one optional R box (not
   installed unless that box stays); `Bio.Entrez` named.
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

## Open questions

- None open. Next: Codex review, then the *Checks to capture*.
