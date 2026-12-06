---
title: "Appendix B: Hands-on checks for Austin"
subtitle: "What to run on an Apple silicon Mac, Linux (Nova, WSL), and in a browser"
date: 2026-11-30
---

These are the Appendix B checks I can't do from the Intel Mac. They
come from *Checks to capture* in `appendix_b.md`; the desk checks and
the Intel-Mac run are already done (`appendix_b_tool_facts.md`).

**What is already done**, so you don't repeat it:

- **All tool facts** (≈50 tools): what they do, inputs and outputs,
  release, language, licence, maintenance, DOIs (scite).
- **The `tools` environment solves on all three platforms** (`pixi
  lock` works for linux-64, osx-64, osx-arm64 from any machine), and
  the default environment is unchanged.
- **All eight cards ran on the Intel Mac (osx-64)**: STAR mapped 81.8 %,
  Salmon 82.9 %, minimap2 138 of 138 reads, everything else as
  expected. The whole run takes about 1 minute plus downloads (about
  10 MB) and the environment install.

**What the runs here settle:** whether the locked `tools` environment
installs and every card runs on **Apple silicon** and on **Linux**, the
numbers for each (time, peak memory), and one specific question:
**does FastQC find Java** on a machine with no Java of its own? (On
macOS the conda Java package sets `JAVA_HOME` but puts no `java` in
the environment's `bin/`. My Mac used Homebrew's Java instead.)

**How to work.**

- Each machine has its own part. Do them in any order; skip what you
  can't do yet. **Part 1 first**, while you have the borrowed Mac.
- Everything goes in one throwaway folder, `~/bioinf-computing-checks/appB`
  (on Nova, under your `/work` folder; see Part 2). Delete it at the
  end.
- Nothing here edits a startup file. The pixi installer is told not
  to (Part 1.1).
- **Recording:** the script writes `summary-<machine>.txt` in the run
  folder. Paste its contents into the chat, plus the output of the
  short extra checks. I fill in the result boxes and the results table.

**Before you start (one step for me):** the three files the checks use
(`setup/pixi.toml`, `setup/pixi.lock`, `scripts/appB_cards.sh`) exist
only on the Intel Mac until they are committed and pushed. Once I've
pushed them, `<commit>` below is that commit's hash; I'll give you the
exact lines to paste.

---

## The shared block

Every machine runs the same block. Set `CHECKS` first (Part 1 and 2
say what to use), then paste:

```bash
mkdir -p "$CHECKS" && cd "$CHECKS" && {
  base=https://raw.githubusercontent.com/austin-putz/book-bioinf-computing/<commit>
  curl -fsSL -o pixi.toml   "$base/setup/pixi.toml"
  curl -fsSL -o pixi.lock   "$base/setup/pixi.lock"
  curl -fsSL -o appB_cards.sh "$base/scripts/appB_cards.sh"
  echo "=== install"
  time pixi install -e tools --locked
  du -sh .pixi/envs/tools
  echo "=== java"
  pixi run -e tools bash -c 'echo "PATH java: $(command -v java || echo none)"; echo "JAVA_HOME: $JAVA_HOME"; java -version 2>&1 | head -n 1'
  echo "=== cards"
  bash appB_cards.sh "$CHECKS/pixi.toml" "$CHECKS/run" 2
} 2>&1 | tee "$CHECKS/block-$(hostname -s).txt"
```

**Record:** the file `block-<machine>.txt` and
`run/summary-<machine>.txt`. Paste both into the chat.

**Expected** (from the Intel Mac): FastQC 2 reports; fastp 100,000 →
95,212 reads; STAR 81.79 % uniquely mapped; Salmon 124 rows, about
82.9 % mapped, library type ISR; minimap2 138 primary mapped; bcftools
3 of 5 kept. Tool versions may differ slightly by platform (bcftools
1.25 on Linux, 1.24 on macOS).

---

## Part 1: Apple silicon Mac (borrowed; do this first)

Needs: the M-series Mac, a terminal, internet. About 10 minutes,
mostly the install (about 2.3 GB).

### 1.1 Pixi, without touching startup files

In Terminal, check whether pixi is already there:

```bash
command -v pixi || echo "no pixi"
```

If it prints `no pixi`, install it for this terminal only, without
changing any startup file:

```bash
curl -fsSL https://pixi.sh/install.sh | PIXI_NO_PATH_UPDATE=1 bash
export PATH="$HOME/.pixi/bin:$PATH"
pixi --version
```

**Record:** whether pixi was already installed, and `pixi --version`.

### 1.2 What the Mac already has

```bash
uname -m; sw_vers -productVersion; echo "$SHELL"
/bin/bash --version | head -n 1
command -v java && java -version 2>&1 | head -n 1
/usr/libexec/java_home 2>&1 | head -n 1
command -v brew || echo "no Homebrew"
```

**Record:** all of it. `arm64` is the point of this part. Whether a
system Java exists tells us how to read the Java line in the block.

### 1.3 The shared block

macOS Terminal runs zsh by default. Start bash first, then set the
folder and paste the shared block:

```bash
bash
CHECKS=~/bioinf-computing-checks/appB
```

The script itself runs with macOS's `/bin/bash` (version 3.2); that
is fine.

**Record:** `block-<machine>.txt` and `run/summary-<machine>.txt`.

### 1.4 Java when nothing else is on PATH

Only if 1.2 showed a system or Homebrew Java: run FastQC with a bare
`PATH`, so only the environment's Java can be found:

```bash
cd ~/bioinf-computing-checks/appB
env PATH="/usr/bin:/bin:$HOME/.pixi/bin" pixi run -e tools bash -c \
  'command -v java; java -version 2>&1 | head -n 1; fastqc --version'
```

**Record:** the three lines. On the Intel Mac this found
`/usr/bin/java` (Apple's stub, which follows `JAVA_HOME`) and ran
Java 27 from the environment.

::: {.callout-note}
## Result (2026-11-30): done, all cards pass

Run over SSH from the Intel Mac (borrowed M-series Mac, macOS 27.2.1,
arm64, 8 cores, run with 2 threads; pixi 0.85.0 installed for the
check). Same tool versions as osx-64; every sanity check matches the
Intel Mac exactly (fastp 95,212; STAR 81.79 %; Salmon 82.882 %, ISR;
minimap2 138/138; bcftools 3 of 5). Numbers in the results table.

**Java on macOS is settled:** the Mac had an old system Java 11
(AdoptOpenJDK), yet FastQC ran on the environment's Java 27, with
and without a bare `PATH`. `/usr/bin/java` is Apple's stub, which
follows the `JAVA_HOME` the environment sets. So on both Macs the
Java package is enough; Linux (Part 2/3) is still open.

Script note: the summary file had every timing line, but the screen
showed only three, because cards that send stdout to a log took their
timing line with them. Fixed: timing lines now go to stderr as well
(`scripts/appB_cards.sh`).

Cleaned up afterwards: check folder, `~/.pixi`, the rattler cache,
and the temporary SSH key on both machines.
:::

### 1.5 Clean up (it's IT's Mac)

```bash
rm -rf ~/bioinf-computing-checks
```

If pixi was **not** there before 1.1, also remove it and its cache:

```bash
rm -rf ~/.pixi ~/Library/Caches/rattler
```

---

## Part 2: Linux (Nova compute node)

Needs: a Nova login. About 10 minutes. Run on a **compute node**, not
the login node: the install unpacks thousands of files and STAR uses
two threads for about half a minute.

Your `PIXI_CACHE_DIR` on Nova is already set to your `/work` folder,
so the install doesn't fill your home quota.

```bash
srun --cpus-per-task=2 --mem=4G --time=00:30:00 --pty bash -l
CHECKS=/work/<group>/<netid>/bioinf-computing-checks/appB
```

Then paste the shared block. I'll give you the line with your real
folder.

**Also record:**

```bash
command -v java || echo "no system java"
/usr/bin/time --version 2>&1 | head -n 1 || echo "no GNU time"
```

What Nova settles:

- **Java on Linux:** whether the environment puts `java` on `PATH`. If
  the block's Java line says `none` and FastQC fails, the fix is one
  line in `pixi.toml` (I'll make it); if Nova has a system Java, FastQC
  may quietly use that one instead, which the Java line shows.
- **Peak memory on Linux** from GNU `time` (the script falls back to
  times without memory if `/usr/bin/time` is missing).
- **bcftools 1.25** (Linux's version) behaving like 1.24.

::: {.callout-note}
## Result (2026-11-30): done, all cards pass; Java on Linux settled

Run by Claude over SSH in a 2-CPU compute job (AlmaLinux 9.6, pixi
0.84.2). Same tool versions as the Macs except bcftools 1.25; every
sanity check identical (95,212; 81.79 %; 82.882 %, ISR; 138/138; 3 of
5). Numbers in the results table.

**Java:** on `linux-64` the conda `openjdk` **does** put `java` in the
environment's `bin/` (`PATH java: <env>/bin/java`, OpenJDK
**23.0.1-internal**, `JAVA_HOME <env>/lib/jvm`), and Nova has no
system Java. So FastQC works on Linux with nothing extra; no
`pixi.toml` change is needed. The Java version differs by platform
(23 on Linux, 27 on macOS). `/usr/bin/time` is GNU time 1.9.

Cleaned up with `rm -rf "$CHECKS"`.
:::

Clean up: `rm -rf "$CHECKS"`.

---

## Part 2b: Ceres (SCINet), added by Claude

::: {.callout-note}
## Result (2026-11-30): done, all cards pass
The shared block in a 2-CPU Ceres compute job (RHEL 9.8, pixi 0.84.2),
`CHECKS` under `/project/<project>/<user>/`. Same results as Nova: the
environment's own Java (OpenJDK 23.0.1-internal), no system Java,
bcftools 1.25, GNU time, every sanity check identical. The install
took 5 m 52 s because two other check installs were using the same
cache at once; not a reader-typical figure. Folder removed afterwards.
:::

---

## Part 3: WSL (optional, but a clean Linux)

The Windows PC's Ubuntu 26.04 probably has **no Java at all**, which
makes it the cleanest test of the Java question. Same as Part 2,
without `srun`:

```bash
CHECKS=~/bioinf-computing-checks/appB
```

Then the shared block and the two "also record" lines from Part 2.
Ubuntu 26.04's uutils core tools (Chapter 7 §9) may print different
messages; the script only needs `find`, `ls`, `du`, `awk`, and `grep`.

::: {.callout-note}
## WSL result (2026-12-01): done, all cards pass; no system Java needed

Run by Claude over SSH (Ubuntu 26.04.1 LTS under WSL2, kernel
6.18.58.1-microsoft, x86_64, 16 CPUs seen, run with 2 threads; 7.2 GB
RAM; pixi 0.84.2). Setup files and script copied from the working
tree (commit 2530369) into `~/bioinf-computing-checks/appB`; inputs
from the pinned commits, checksums identical to the Macs. Same tool
versions as Nova and Ceres (bcftools 1.25); every sanity check
identical (95,212; 81.79 %; 82.882 %, ISR; 138/138; 3 of 5). Numbers
in the results table. Another check run (Chapters 11–13) was using
the same machine at the time (load average 3.3), so timings may be a
little high.

**Java:** the cleanest test, since WSL has **no system Java**
(`command -v java` finds nothing). FastQC ran on the environment's own
`<env>/bin/java` (OpenJDK 23.0.1-internal, `JAVA_HOME <env>/lib/jvm`),
as on Nova and Ceres. The Java question is settled on every platform.

Other notes:

- **pixi is not on `PATH` in a non-interactive shell** (`ssh <machine>
  'pixi …'`): Ubuntu's `~/.bashrc` returns early (line 8) and the
  installer's `PATH` line comes after it (line 119). The block was run
  with `export PATH="$HOME/.pixi/bin:$PATH"` first. Same as finding 2
  in `book_folder_setup_checks.md`.
- **Install:** 24 s, with packages shared with the default
  environment already cached and the tools-only ones (STAR, Salmon,
  OpenJDK, …) downloaded during the run. `du` says 2.8 GB, the largest
  of the five machines.
- **GNU time** is installed by default (Ubuntu package `time`
  1.9-0.4), but `/usr/bin/time --version` prints `time (GNU Time)
  UNKNOWN`. The script's `-v` test still detects it.
- uutils core tools caused no problems: the script ran unchanged.
- **Script note:** the screen again showed only three timing lines
  (`samtools_sort`, `samtools_index`, `bcftools`). The other cards'
  lines are in the summary, but on screen they went into each card's
  own log (`logs/fastqc.out` ends with `fastqc  4.2 s  277 MB peak`),
  because the `> log 2>&1` on a `measure` call also catches its
  stderr. The 2026-11-30 fix does not reach the screen; the summary
  file is complete, so nothing is lost. **Fixed 2026-12-01:** the
  script now saves the screen as fd 3 at the start (`exec 3>&1`) and
  writes each timing line there, which a card's `> log 2>&1` does not
  catch (checked with `bash -n` and a small test, not a full rerun).

Folder left in place (2.8 GB): `~/bioinf-computing-checks/appB`.
:::

Clean up: `rm -rf ~/bioinf-computing-checks/appB`.

---

## Part 4: In a browser

These official pages refused automated access, so the facts from them
are still unchecked. Open each and record what it says.

1. **GATK HaplotypeCaller page** on gatk.broadinstitute.org (search
   the site for "HaplotypeCaller"): the one-line description, and any
   memory guidance (`--java-options "-Xmx…"`). The README's example
   is `-Xmx4g`.
2. **GATK "How to cite"** page: which paper(s) GATK asks you to cite,
   with DOI.
3. **NCBI BLAST+ user manual** (NCBI Bookshelf, "BLAST Command Line
   Applications User Manual"): the current version on the page
   (expected 2.17.0) and the citation it gives.
4. **ENA accession for the chloroplast reads:** at
   <https://www.ebi.ac.uk/ena/browser/>, search `ddAraThal4`. Record
   the study (PRJEB…) and the PacBio run accession(s), so
   `data/README.md` can cite the Darwin Tree of Life data properly.

::: {.callout-note}
## Part 4 result (2026-12-06): done; Austin in the browser, ENA details by Claude
1. **HaplotypeCaller page** (breadcrumb "GATK / Tool Index / 4.7.0.0 -
   Current", updated 2026-08-20): one line "Call germline SNPs and
   indels via local re-assembly of haplotypes"; category Short Variant
   Discovery. Memory: no separate guidance, only the usage examples,
   all `gatk --java-options "-Xmx4g" HaplotypeCaller …` (matches the
   README). "How HaplotypeCaller works" gives four steps: active
   regions → De Bruijn-like graph per region, haplotypes realigned
   with Smith-Waterman → PairHMM read likelihoods → genotype by
   Bayes' rule. Not for somatic calling (use Mutect2).
2. **"How should I cite GATK in my own publications?"** (updated
   2024-07-08): **cite the book** Van der Auwera GA & O'Connor BD
   (2020), *Genomics in the Cloud: Using Docker, GATK, and WDL in
   Terra*, O'Reilly (no DOI) "for work using GATK"; **Poplin et al.
   2017**, bioRxiv 201178, doi 10.1101/201178, "detailed description
   of HaplotypeCaller; best reference for germline joint calling";
   also McKenna 2010 (10.1101/gr.107524.110), DePristo 2011
   (10.1038/ng.806), Van der Auwera 2013 (10.1002/0471250953.bi1110s43;
   the page says prefer the 2020 book). DOIs checked with scite
   (2026-12-06), all verified. Suggestion for the card: Poplin 2017 +
   the 2020 book.
3. **BLAST+ manual** (NBK279690; Austin saved the PDF): "Cite this
   Page" gives the manual itself: *BLAST® Command Line Applications
   User Manual [Internet]. Bethesda (MD): National Center for
   Biotechnology Information (US); 2008–.* No paper requested. No
   explicit "current version" line; the newest version it mentions is
   **2.17.0** (makeblastdb compressed FASTA input; zstd/bzip2/zlib),
   none newer. Introduction last updated 2021-01-07, Installation
   2024-05-16. Camacho et al. 2009 (10.1186/1471-2105-10-421) verified
   with scite.
4. **ENA:** searching `ddAraThal4` finds only the assembly projects
   (**PRJEB51511** / ERP136142, primary; PRJEB51512 alternate
   haplotype; assembly GCA_933208065, "ddAraThal4.1"). The reads are in
   the sister data project **PRJEB50917** (ERP135516, "Arabidopsis
   thaliana, genomic and transcriptomic data"), under the umbrella
   PRJEB50931. **One PacBio run: ERR8705874** (Sequel IIe, WGS,
   14.1 Gb, public 2022-02-22), sample **SAMEA7522149** (tolid
   ddAraThal4, specimen KDTOL10116, Royal Botanic Gardens Kew, project
   DTOL; "sample same as" SAMEA7522056, the assembly's sample). The
   other runs are Illumina WGS, Hi-C and RNA-seq. nf-core's 138
   chloroplast reads must come from ERR8705874 (the only HiFi run), but
   nf-core's commit does not name it. Data under the Darwin Tree of
   Life Open Data Release Policy.
:::

---

## Results table

Fill in, or paste outputs into the chat and I'll fill it in.

| Check | Intel Mac (osx-64), 2026-11-30 | Apple silicon (osx-arm64, macOS 27.2.1), 2026-11-30 | Nova (Linux, compute node, 2 CPUs), 2026-11-30 | Ceres (Linux, compute node, 2 CPUs), 2026-11-30 | WSL (Ubuntu 26.04.1, x86_64), 2026-12-01 |
|:------|:--|:--|:--| :-- |:--|
| `pixi install -e tools --locked` | ok, 21 s (warm cache), 2.3 GB | ok, 20 s (cold cache), 2.2 GB; pixi 0.85.0 | ok, 51 s (warm `/work` cache), 1.9 GB; pixi 0.84.2 | ok, 5 m 52 s (shared cache busy with two other installs), 2.6 GB || ok, 24 s (shared packages cached, tools-only ones downloaded), 2.8 GB; pixi 0.84.2 |
| `java` FastQC uses | Homebrew 26.0.2.1 (first on PATH); bare PATH: `/usr/bin/java` → env's 27.0.1.1 | `/usr/bin/java` → env's 27.0.1.1 (system Java 11 present but not used); same with bare PATH | **env's own** `<env>/bin/java`, OpenJDK 23.0.1-internal; no system Java | env's own `bin/java`, OpenJDK 23.0.1-internal; no system Java || env's own `<env>/bin/java`, OpenJDK 23.0.1-internal; no system Java |
| FastQC | 4.5 s, 216 MB | 3.5 s, 215 MB; 2 reports | 6.3 s, 231 MB; 2 reports | 5.7 s, 220 MB || 4.2 s, 277 MB; 2 reports |
| fastp | 0.9 s, 1,118 MB; 100,000 → 95,212 | 0.3 s, 1,108 MB; 100,000 → 95,212 | 1.3 s, 1,109 MB; 100,000 → 95,212 | 0.9 s, 1,112 MB; 100,000 → 95,212 || 1.3 s, 1,109 MB; 100,000 → 95,212 |
| STAR index / align | 0.2 s, 13 MB / 33.4 s, 219 MB; 81.79 % unique | 0.1 s, 15 MB / 19.4 s, 220 MB; 81.79 % unique | 0.2 s, 14 MB / 43.2 s, 272 MB; 81.79 % unique | 0.3 s, 14 MB / 37.0 s, 274 MB; 81.79 % unique || 0.1 s, 15 MB / 27.0 s, 273 MB; 81.79 % unique |
| samtools sort, index | 0.2 s, 37 MB; `.bai` written | 0.1 s, 37 MB; `.bai` written | 0.3 s, 34 MB; `.bai` written | 0.3 s, 36 MB; `.bai` written || 0.2 s, 35 MB; `.bai` written |
| Salmon index / quant | 0.1 s, 17 MB / 0.2 s, 17 MB; 82.9 %, ISR | 0.1 s, 23 MB / 0.1 s, 23 MB; 82.9 %, ISR | 0.6 s, 54 MB / 0.4 s, 63 MB; 82.9 %, ISR | 1.5 s, 45 MB / 0.5 s, 64 MB; 82.9 %, ISR || 0.2 s, 54 MB / 0.2 s, 59 MB; 82.9 %, ISR |
| minimap2 | 0.4 s, 122 MB; 138/138 mapped | 0.2 s, 128 MB; 138/138 mapped | 0.7 s, 137 MB; 138/138 mapped | 0.6 s, 150 MB; 138/138 mapped || 0.3 s, 124 MB; 138/138 mapped |
| bcftools | 0.0 s; 3 of 5 kept | 0.0 s, 4 MB; 3 of 5 kept | 0.0 s, 6 MB; 3 of 5 kept (1.25) | 0.1 s, 7 MB; 3 of 5 kept (1.25) || 0.0 s, 10 MB; 3 of 5 kept (1.25) |
| MultiQC | 5.0 s, 199 MB; report built | 2.0 s, 214 MB; report built | 4.1 s, 201 MB; report built | 11.9 s, 235 MB; report built || 2.6 s, 222 MB; report built |
| Peak-memory timer | BSD `time -l` | BSD `time -l` | GNU `time` 1.9 (`-v`) | GNU `time` 1.9 || GNU `time` 1.9 (prints `UNKNOWN` for `--version`) |
