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

Clean up: `rm -rf "$CHECKS"`.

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

---

## Results table

Fill in, or paste outputs into the chat and I'll fill it in.

| Check | Intel Mac (osx-64), 2026-11-30 | Apple silicon | Nova (Linux) | WSL |
|:------|:--|:--|:--|:--|
| `pixi install -e tools --locked` | ok, 21 s (warm cache), 2.3 GB | | | |
| `java` FastQC uses | Homebrew 26.0.2.1 (first on PATH); bare PATH: `/usr/bin/java` → env's 27.0.1.1 | | | |
| FastQC | 4.5 s, 216 MB | | | |
| fastp | 0.9 s, 1,118 MB; 100,000 → 95,212 | | | |
| STAR index / align | 0.2 s, 13 MB / 33.4 s, 219 MB; 81.79 % unique | | | |
| samtools sort, index | 0.2 s, 37 MB; `.bai` written | | | |
| Salmon index / quant | 0.1 s, 17 MB / 0.2 s, 17 MB; 82.9 %, ISR | | | |
| minimap2 | 0.4 s, 122 MB; 138/138 mapped | | | |
| bcftools | 0.0 s; 3 of 5 kept | | | |
| MultiQC | 5.0 s, 199 MB; report built | | | |
| Peak-memory timer | BSD `time -l` | | | |
