---
title: "Chapter 11 — The language landscape"
subtitle: "Chapter plan · overview · agreed"
date: 2026-11-24
---

**Part:** III — Languages · **Label:** overview · **Status:** drafted
2026-12-08 (`chapters/11-language-landscape.qmd`; *Drafting notes* at the
end) · agreed
2026-11-24 (open questions decided by Austin, *Decisions*); misconceptions
added to `misconceptions.yml`, topics updated in `PLAN_CHAPTERS.md` and
the chapter stub; the *Checks to capture* come before drafting.
Drafted 2026-11-24; revised the same day after
`chapter_11_codex_review.md` (what changed and why: *Review response*
at the end). Laptop facts marked *observed* were run on the Intel Mac
(osx-64, Xcode installed) in `~/bioinf-computing` on 2026-11-24.
Linux, WSL, Apple silicon, and cluster output was captured
2026-11-30 to 2026-12-01 (`chapter_11_checks.md`, results table);
only check 4 (a Mac without developer tools) could not be run and is
worded from documentation (Decision 8). Final review 2026-12-08
(Decisions 7–8, status and spelling fixes). What a tool is written in
is verified in `appendix_b_tool_facts.md` except ShellCheck, sourmash,
and Nextflow's Java range, which are checked at drafting.

## From `PLAN_CHAPTERS.md`

- Bash as glue for running tools
- R and Python: who uses which, and for what
- Julia (brief)
- Perl as history
- Compiled languages (C/C++, Rust, Java): what your tools are written in
- Building tools from source (`make`, `cmake`) briefly
- The series' division of labor

**Proposed additions** (small; inside existing topics, no new
chapter; `PLAN_CHAPTERS.md` to be updated once agreed):

- **Launcher, runtime, and implementation**: three questions about any
  command (which file runs, what kind of file it is, what the tool is
  written in), answered with `pixi run`, `file -L`, and the tool's own
  documentation. Opens the chapter, because readers can check it on
  tools they already have.
- **Platforms:** a native executable needs a compatible operating
  system, CPU architecture, and runtime libraries, which explains the
  `platforms` line in `pixi.toml` (Chapter 2) and why Chapter 9
  reinstalled the environment on the cluster instead of copying it.
- **Go added to the compiled languages**, because the book's own
  `seqkit` is written in Go; ShellCheck (Haskell) as a one-line aside.
- **One task in three languages** (count the reads in Chapter 1's
  file), so the landscape is something readers run, not a list.
- **Command-line tool, package, and runtime** as three different
  things (one paragraph in §5).
- **Java memory (`-Xmx`)** as one practical consequence of a tool's
  runtime that Chapter 10's resource requests need.

## What this chapter builds on

- **Chapter 1:** `tbl-language-threads` (R, Python, Julia, C/C++/Java
  and threads) already names the languages and says "most heavy
  bioinformatics tools are written in these (samtools, BWA, and STAR in
  C or C++; GATK in Java)". This chapter links back to it and does not
  repeat the threads table.
- **Chapter 2:** the book environment (`pixi.toml`: `python 3.12`,
  `r-base 4.4`, `seqkit`, `nano`, `tree`, `shellcheck`) and its
  `platforms = ["linux-64", "osx-arm64", "osx-64"]` line, with the
  comment that Bioconda does not build for Windows; `fig-pixi-parts`.
  Chapter 2 also promised that setting up R and Python in VS Code
  waits for Chapters 12–13 (not this chapter).
- **Chapter 7:** shebang lines (`#!/usr/bin/env bash`), `PATH`,
  `type -a`, the executable bit, line endings;
  `script-needs-bash` and `which-is-enough`. Restated here in one
  sentence: the shebang picks the interpreter when a file is run
  directly (`./script.sh`); `bash script.sh` picks bash whatever the
  first line says; `#!/usr/bin/env python3` searches `PATH`, while an
  absolute shebang names one fixed path.
- **Chapter 8:** `src/01_count_reads.sh` and friends: bash scripts that
  run tools (seqkit) and glue them together; "bash as glue" is named
  here, with Chapter 8's scripts as the example.
- **Chapter 9:** "copy files, reinstall the environment, recreate
  links": the environment is reinstalled on the cluster, not copied.
  §3 here gives the platform reason.
- **Chapter 10:** modules on the cluster (`module spider samtools`
  showed versions with Python suffixes such as `-py311-…`); resource
  requests (`--mem`) and passing the CPU count to the tool
  (`cpus-sets-threads`, seqkit's `-j`). §6 here adds the Java heap.

**Boundaries.** Chapters 12–13 teach R and Python (this chapter shows
a few lines of each, run but not explained line by line). Chapter 15
owns parsing FASTQ properly (here: a line count on one known file,
labeled as such). Chapter 23 owns environments, package channels,
runtime versions, and lockfiles in depth (here: one table of where
packages come from). Chapter 25 owns Make as a workflow tool (here:
Make building one small program, plus one "up to date" message as a
preview). Chapter 34 owns writing code; Chapter 35 owns speed
(vectorization, profiling); Chapter 36 owns how numbers are stored.
Algorithms inside the tools are Part VII. Biological meaning of the
reads stays in Transcriptomics.

## Outcome and check

- **Outcome:** readers can inspect the launcher of a familiar command,
  tell it apart from the runtime and the implementation behind it,
  explain why the environment is installed separately on each
  platform, choose R or Python for a task by its packages and their
  collaborators, and recognize how using a packaged tool differs from
  building it from source.
- **Check (laptop, no cluster needed):** from the project folder,
  inspect four commands:

  ```bash
  cd ~/bioinf-computing
  pixi run bash -c 'file -L "$(command -v seqkit)" "$(command -v R)" "$(command -v python)"'
  file src/01_count_reads.sh
  head -n 1 src/01_count_reads.sh
  ```

  Expected (Intel Mac, *observed* 2026-11-24; paths shortened):
  `seqkit: Mach-O 64-bit executable x86_64`, `python: Mach-O 64-bit
  executable x86_64` (via the `python` → `python3.12` link,
  *observed*), `R: POSIX shell script text executable, ASCII text`,
  `01_count_reads.sh: Bourne-Again shell script text executable, ASCII
  text`, and the shebang `#!/usr/bin/env bash`. On Linux, WSL, and the
  cluster the native lines read `ELF 64-bit LSB pie executable,
  x86-64, …, dynamically linked, …` and `R` reads `POSIX shell script,
  ASCII text executable` (*captured* on WSL, Nova, Ceres; the rest of
  the line varies with the `file` version); on an Apple-silicon Mac
  `Mach-O 64-bit executable arm64` (*captured*). A short mapping beside the output connects what `file`
  shows to pixi's platform names (`tbl-platform-names`). The surprise
  to name: `R` is a small shell script that starts the compiled R
  program.

  In `NOTEBOOK.md`, one line per command with three fields: **launcher
  kind** (script or native executable), **interpreter or runtime** if
  known, **OS and CPU** if shown. "Not shown by this command" is a
  correct answer (e.g. what language `seqkit` is written in). Then two
  transfer questions, answers folded: "Your lab uses DESeq2: which
  chapter do you start with?" (Chapter 12, R) and "You have a tool's
  source and a `Makefile`, but the tool is a common one: which install
  route do you check first?" (Bioconda via pixi.)

  As an overview chapter it has no required exercises; this check and
  the self-checks are how readers confirm they followed it.

## Learning goals (draft of the opening callout)

By the end of this chapter you should be able to:

1. Find which file a command runs, say whether it is a script or a
   native executable, and say what that does and does not tell you.
2. Explain why a native executable runs only where the OS, CPU, and
   libraries fit, and why the book environment is reinstalled, not
   copied.
3. Say which language each part of a typical analysis uses (shell for
   running tools, R or Python for statistics and plots, compiled
   languages inside many tools) and where each language's packages
   come from.
4. Name what a tool's runtime means when you run it, with Java's
   `-Xmx` as the example.
5. Describe the stages of building a tool from source and choose a
   package, module, or container first.

## Sections

Same pattern as Chapters 1–10: each section opens with something
readers run or look at, then names the idea. Practice in the project
folder `~/bioinf-computing` (laptop; everything here also works on a
cluster login node because nothing is heavy). The optional build in §7
uses the practice folder `~/bioinf-computing/ch11` (inside the book
folder, left out of git and rsync; `plans/book_folder_setup.md`).
Nothing new is added to the project.

**Before you start (callout) and the catch-up script**
(`plans/_chapter_template.md`; checklist in `setup/README.md`,
*Adding a chapter*). Done in the draft, 2026-12-08:

- **Know:** the shebang line (`@sec-linux-system-scripts`), how the
  shell finds a command (`@sec-linux-system-path`), Chapter 8's scripts
  (`@sec-shell-scripts-pipeline`), reinstalling the environment on the
  cluster (`@sec-working-remotely-move-project`), resource requests
  (`@sec-hpc-slurm-resources`).
- **Have:** on the laptop, the book folder as Chapter 10 leaves it:
  the book environment, `data/raw/SRR6357070_1.fastq.gz`, and Chapter
  8's `src/01_count_reads.sh`. The callout ends "Skipped ahead? On the
  laptop: `bash ~/bioinf-computing-setup.sh 11`
  (@sec-book-setup-skipping)".
- **Adds to the project:** nothing (§7's build stays in the practice
  folder `ch11/`), so no snapshot and no manifest rows.
  `LAST_KNOWN` is 12; `tests/catchup/ch12.sh` (Chapter 11's check and
  read counts on the state the script builds) is in CI's chapter list;
  Chapter 2's `tbl-setup-by-chapter` has a row for 12 ("nothing
  more").

**Minimum route.** §2 (inspect a command) → §3's core (OS/CPU mapping
and one Mac-to-cluster failure; the error table is reference) → §5 (R
and Python, the series' division of labor, `fig-language-layers`) →
§6's table. §4, §7's details, and §8 are for recognition and can be
read later.

Visual items in brackets are specified under *Visuals and teaching
aids*.

1. **What this chapter does.** Learning-goals callout. One paragraph:
   so far readers have run programs (seqkit, nano, bash itself) without
   asking what they are made of. Bioinformatics uses many languages,
   but a reader mostly **drives** programs written in other languages
   and **writes** small amounts of bash, R, or Python. Part III's goal
   from `PLAN_CHAPTERS.md`: recognize and adapt a small script in both
   R and Python; sustained practice in one is a fine first pass.
   [key idea "you drive tools in one language that were written in
   another"]

2. **What runs when you type a command?** *Start hands-on (laptop):*
   the commands from the check. *Then name it,* as three questions
   (`tbl-three-questions`):

   | Question | What answers it | Example |
   |:---------|:----------------|:--------|
   | Which file runs? | `pixi run bash -c 'command -v <name>'` (or `type -a`, Chapter 7) inside the environment you mean | the book's `R`, not a system one |
   | What kind of file is it? | `file -L`; `head -n 1` when it is text | `R` is a shell script; `seqkit` is a native executable |
   | What is the tool written in? | its documentation and source | seqkit: Go; R: mostly C and R |

   A **script** is a text file run by an **interpreter** (bash,
   `python`, `Rscript`, `perl`); its shebang names the interpreter when
   the file is run directly (Chapter 7). A **native executable**
   contains machine code for one target platform, produced from source
   code by a **compiler**, usually by whoever packaged it. Two limits
   said plainly: `file` does not tell you the source language (C, Go,
   Rust, and Haskell programs all look like "executable"); and a
   native `python` does not mean your Python **script** needs no
   interpreter: `python` **is** the interpreter, itself compiled.
   *Runtimes, in two sentences* (Background callout): interpreters
   usually compile your code to an internal **bytecode** first
   (CPython does, invisibly); Java and Nextflow ship bytecode that a
   **runtime**, the Java virtual machine (JVM), runs and compiles to
   machine code as it goes; Julia compiles code just before running it
   (just-in-time). That is why "interpreted or compiled" is a
   spectrum, and why the useful question is "what do I need installed
   to run it?". [`fig-launch-routes`, `tbl-three-questions`,
   `tbl-file-output`; self-check]

3. **Platforms: why a program built here may not run there.**
   *Start hands-on:* `uname -sm` on the laptop (*observed*:
   `Darwin x86_64`) and, as captured output, on a cluster login node
   (`Linux x86_64`, *captured* on Nova and Ceres); then `pixi.toml`'s
   `platforms` line. *Then name it:* a native executable needs a
   **compatible** operating system (Linux uses ELF files, macOS
   Mach-O), CPU architecture (x86-64; ARM: `arm64` on Apple-silicon
   Macs, `aarch64` on Linux), and runtime libraries and system
   versions. OS and CPU are the first check, not proof it will run.
   `tbl-platform-names` maps what `uname` and `file` show to pixi's
   names (`linux-64`, `osx-64`, `osx-arm64`). Packages are built once
   per platform, and pixi downloads the one that matches (Chapter 2's
   `fig-pixi-parts`); the lockfile also records the oldest system the
   Linux packages need (`__glibc=2.28` in the book's `pixi.lock`,
   *observed*), which is how one Linux build runs on many clusters.
   That is why Chapter 9 reinstalled the environment on the cluster
   instead of copying `.pixi/` (file counts were the other reason).
   **Main-path example:** a Mac-built program copied to the cluster
   fails with `cannot execute binary file: Exec format error`, exit
   status 126 (*captured* on Nova, 2026-11-30: the Intel-Mac
   `count_lines`; an interactive shell prefixes `-bash: ./count_lines:`). The rest is a reference table
   (`tbl-platform-errors`). One recognition sentence: even on the same
   OS and CPU family, a program built for newer CPU instructions can
   fail on older nodes (no further detail). Scripts: their source is
   often portable, provided the interpreter, packages, external
   commands, paths, and line endings (Chapter 7) fit. Java bytecode
   likewise needs a supported Java version (Nextflow documents a range,
   *to check* the current one). Windows readers: this is also why the
   book uses WSL2 (Linux programs) and `pixi.toml` has no `win-64`.
   Apple silicon: macOS can run Intel (`osx-64`) programs through
   Rosetta 2, and pixi documents this as an option; one qualified
   sentence, no speed claim. [`tbl-platform-names`,
   `tbl-platform-errors`; misconception `binary-runs-anywhere`;
   self-check]

4. **Bash as glue.** *Start with something readers already have:*
   Chapter 8's `src/run_all.sh` and `src/01_count_reads.sh`: they
   compute almost nothing themselves; they check files, run `seqkit`
   (a native Go program), and pass results on. *Then name it:* the
   shell is the language for **running programs and connecting them**
   (pipes, loops over files, job scripts in Chapter 10); this is where
   it is strong. Signs it is time to reassess, in prose rather than a
   table: arithmetic on columns or decimals, joining tables by a key,
   plots, nested data, a script that keeps growing past a page (a
   reason to look again, not a rule), or many steps that should rerun
   only when inputs change. Then the analysis goes to R or Python, and
   the running to a workflow manager (Part VI). AWK (Chapter 6) sits
   in between: a small language of its own, good for one pass over a
   text table.

5. **R and Python: who uses which, and for what.** *Start hands-on:*
   **one task, three languages, one known file.** Count the reads in
   `data/raw/SRR6357070_1.fastq.gz` in a tabset (Bash/AWK · R ·
   Python), each from the project folder (*observed* 2026-11-24: all
   print 50000, the same as `pixi run seqkit stats -T`):

   ```bash
   zcat < data/raw/SRR6357070_1.fastq.gz | awk 'END { print NR / 4 }'
   ```

   ```bash
   pixi run Rscript -e 'cat(length(readLines(gzfile("data/raw/SRR6357070_1.fastq.gz"))) / 4, "\n")'
   ```

   ```bash
   pixi run python -c 'import gzip; print(sum(1 for _ in gzip.open("data/raw/SRR6357070_1.fastq.gz", "rt")) / 4)'
   ```

   (The Python line uses `/`, not `//`, so a file whose line count is
   not a multiple of four shows a fraction in all three languages
   instead of being silently rounded; *observed*: `//` on a five-line
   file prints 1, `awk` prints 1.25. Python's `/` prints `50000.0`
   here; shown as it is, with one sentence: in Python, `/` always
   gives a decimal (float), which Chapter 13 explains; decided
   2026-11-24.)
   **Limits, beside the tabset** (Pitfall callout): dividing lines by
   four works only because this file is known, complete, and has four
   lines per record; it is not a FASTQ parser or validator. The
   format-aware way is the one readers already use (`seqkit stats`),
   and Chapter 15 explains FASTQ properly. The R line reads the whole
   file into memory, fine for this tiny file and not for a large one;
   the AWK and Python lines stream it. Lesson, kept narrow: different
   languages can do the same task; choose by the packages and the
   people you work with. (Language choice can still matter for memory,
   numbers, and speed; Chapters 35–36.) No timings: `pixi run`
   startup dominates on the laptop (*observed*: about 2–3 s for R and
   Python against 0.5 s for the AWK line).
   *Then tools, packages, and runtimes* (one paragraph): `seqkit` is a
   **command-line tool** run from bash; `gzip` in the Python line is a
   **module** from Python's standard library; DESeq2 is an R
   **package** used from R code; `Rscript` and `python` are the
   **runtimes** that run the code. A package can also install
   command-line tools (MultiQC). Bash can start a Python tool, and an
   R or Python script can start a compiled tool; the caller's language
   does not change what the called program needs.
   *Then who uses which,* a table by task (`tbl-r-vs-python`): bulk
   RNA-seq statistics and genomic ranges → R/Bioconductor (DESeq2,
   edgeR, limma, GenomicRanges); single-cell → both (Seurat in R;
   Scanpy in Python); machine learning and deep learning → Python
   (scikit-learn, PyTorch); reading BAM/VCF in a script → Python
   (pysam) or R (Rsamtools, VariantAnnotation); plots → ggplot2 or
   matplotlib/seaborn (the series' rule).
   *Then where packages come from* (`tbl-package-sources`, linking
   Chapter 23): **channels and repositories** (CRAN and Bioconductor;
   PyPI; conda-forge and Bioconda for both languages and for
   command-line tools) are not the same as the **installer** (pixi,
   here). Many packages contain compiled code, so a Python package is
   not automatically pure Python; and not every version is in every
   channel on every platform. Runtime versions matter too: a tool
   documents which R, Python, or Java it supports;
   `pixi run python --version`, `pixi run Rscript --version`, and
   `java -version` (where Java exists) are the recognition checks;
   Chapter 23 resolves conflicts. Both languages hand much heavy work
   to compiled code (R's internals and many packages in C, C++, and
   Fortran; NumPy in C): many array and statistical operations use
   optimized compiled implementations, so prefer a library operation
   to a loop over each element when one exists (Chapter 35 measures
   this).
   *Then the series' division of labor* (series `PLAN.md` §4), a
   **teaching convention**, not a rule for each field, shown on the
   running bulk RNA-seq example in `fig-language-layers`: shell and
   Nextflow run the tools; most tools are compiled programs (with
   MultiQC in Python as a reminder of exceptions); R does bulk
   statistics and genomic ranges. Python for single-cell, machine
   learning, and much of proteomics stays in `tbl-r-vs-python`, not in
   the figure, so single-cell is not drawn as if it came from the bulk
   counts. Side-by-side R/Python tabs appear only in this book.
   *Then advice,* not a verdict: start with the language your lab and
   your field's main packages use; learn the other well enough to read
   it (Chapters 12–13 do both). [`tbl-r-vs-python`,
   `tbl-package-sources`, `fig-language-layers`; misconceptions
   `pick-the-best-language`, `r-python-too-slow`; self-check]

6. **What your tools are written in, and what it means for you.**
   *Start with a reveal, not a test:* "What do you think these are
   written in?" with folded answers: seqkit, ShellCheck, samtools,
   STAR, GATK, sourmash. The point is the consequence asked after the
   reveal ("do you need a Go compiler to run seqkit?" — no, the
   package is already built). *Then one compact table*
   (`tbl-tool-languages`, about eight rows, each *to verify* from the
   tool's documentation and build files, not GitHub's language bar
   alone): tool · language · what you need to run it · note.

   | Tool | Language (to verify) | To run it you need | Note |
   |:-----|:---------------------|:-------------------|:-----|
   | seqkit | Go | the package for your platform | its own downloads are statically linked (documented); the Bioconda build pixi installs is not (`otool -L` shows system libraries on macOS, `file` says dynamically linked on Linux, *observed*), so never say the book's copy is static |
   | ShellCheck | Haskell | the package | you have used it without knowing Haskell |
   | samtools, minimap2 | C | the package (plus htslib's libraries) | |
   | STAR | C++ | the package | |
   | Salmon | Rust from 2.0 (2026); C++ up to 1.x | the package | rewritten in another language; 2.x cannot read 1.x indexes (checked 2026-11-30, `appendix_b_tool_facts.md`) |
   | GATK, FastQC | Java | a supported Java | heap set with `-Xmx` (below) |
   | Nextflow | Groovy on the JVM | a supported Java | Chapter 26 |
   | MultiQC | Python | Python and its packages | a package that installs a command |
   | sourmash | Python interface, Rust core | Python and its packages | a tool in two languages |

   *Then name it:* **C and C++** give speed and control of memory
   (most aligners and file tools); **Java** gives one build that runs
   on any supported JVM; **Rust** (memory safety) and **Go** (simple
   distribution; seqkit's own downloads are single statically linked
   files, a packaging choice, not a guarantee of the language) appear
   in newer tools. Readers install and run these, they do not write
   them. Threads: whether a tool can use several cores, the option's
   name, and its default belong to the **tool**, not its language;
   link back to Chapter 10 (seqkit's `-j`).
   *Then Java memory,* the one runtime detail Chapter 10 needs. `-Xmx`
   sets the **maximum Java heap**, not how much memory Java uses in
   total: the JVM also needs memory outside the heap, and other
   programs in the job need theirs. So the job's `--mem` must cover
   the heap plus that extra. One labeled pattern, shown not run:

   ```bash
   gatk --java-options "-Xmx6g" ToolName [tool arguments]
   ```

   with `ToolName` and the brackets marked as placeholders, and "an
   8 GB job with a 6 GB heap" called an illustration, not a safe rule.
   Two different failures, said apart: the heap fills (`Java heap
   space` in the tool's error) or the whole job passes `--mem` and the
   scheduler stops it (Chapter 10). Java's default maximum heap
   depends on the runtime and the machine, so the chapter does not
   teach one number. `-Djava.io.tmpdir` is left to the temporary-space
   material in Chapter 10 / tool chapters. [`tbl-tool-languages`; one
   pitfall callout on `-Xmx` (merged with misconception
   `java-uses-job-memory`); self-check]

7. **Building a tool from source (briefly).** *Start with a worked
   example, captured output in the text, optional to run:* a tiny C
   program, `count_lines.c` (17 lines with two comment lines: read
   characters from standard input, count newlines in an `unsigned long
   long`, print lines / 4; if the count is not a multiple of four it
   prints a warning to standard error and exits 1 instead of rounding,
   matching §5's pitfall; full source in `chapter_11_checks.md`), and a one-rule `Makefile`:

   ```make
   count_lines: count_lines.c
   	$(CC) -O2 -o count_lines count_lines.c
   ```

   The recipe line starts with a real tab (shown in a file tab and
   annotated). The reader route, in full, for those who run it: make
   the practice folder, then save the two files shown in the page into
   it (VS Code or `nano`, as Chapter 10's job scripts; Decision 7),
   then:

   ```bash
   mkdir -p ~/bioinf-computing/ch11
   cd ~/bioinf-computing/ch11
   # save count_lines.c and Makefile here (copy them from the page)
   pixi run make
   file count_lines
   zcat < ~/bioinf-computing/data/raw/SRR6357070_1.fastq.gz | ./count_lines
   pixi run make
   ```

   No `--manifest-path`: `ch11/` is inside the book folder, so `pixi
   run` finds `~/bioinf-computing/pixi.toml` by looking upward, and
   the command still runs in `ch11/` (*checked* 2026-12-07, pixi
   0.84.2: from `ch11/`, `pixi run which make` gives the book
   environment's `make` and `pixi run pwd` prints the `ch11` path).
   One recognition line beside the Makefile: if the recipe's tab
   became spaces when pasting, `make` stops with `Makefile:2: ***
   missing separator.  Stop.`; retype the tab (VS Code keeps real tabs
   in files named `Makefile`). *To capture* the exact line when
   drafting.

   *Observed* (Intel Mac with Xcode, 2026-11-24): make prints the
   compiler line (`x86_64-apple-darwin13.4.0-clang -O2 -o count_lines
   count_lines.c`; pixi sets `CC` to the environment's compiler);
   `count_lines: Mach-O 64-bit executable x86_64`, 8,584 bytes from a
   17-line source (on this Intel Mac; 33,576 bytes on Apple silicon
   and 22,640 on Linux, *captured*, so the text quotes the size only
   with its platform); it links only to the system library
   (`/usr/lib/libSystem.B.dylib`, `otool -L`), so `./count_lines` runs
   outside pixi; the count is 50000; a five-line input prints
   `count_lines: 5 lines is not a multiple of 4`, status 1; the second `make` says
   `make: 'count_lines' is up to date.` (after `touch count_lines.c` it
   rebuilds). Said beside it: the program reads **uncompressed** text
   from standard input, `zcat` does the decompressing; and the
   four-lines-per-read assumption from §5 applies here too. Why
   optional: the environment has `make` and a C compiler on all three
   platforms (pulled in by `r-base` so that R can compile packages:
   `make` 4.4.1 everywhere, GCC 16 on `linux-64`, clang 23 on both
   Macs, from `pixi.lock`, *observed*), but on a Mac the compiler also
   needs Apple's SDK from the Command Line Tools or Xcode, which a
   fresh Mac may lack. Worded from Apple's and conda-forge's
   documentation, not a capture (Decision 8): if the build fails on a
   Mac, install the Command Line Tools with `xcode-select --install`,
   or just read the captured output. On Linux the environment's `make`
   and `$CC` are the only ones needed (*captured*: Ubuntu 26.04 under
   WSL has no system compiler or `make`, and the build still works).
   Lesson: source → compiler → native executable for **this**
   platform (§3: copy it to the cluster from a Mac and it fails;
   rebuild it there). The "up to date" line previews Chapter 25.
   *Then real tools, shown not run, as stages* (`tbl-build-systems`):
   **configure** (check the system and choose options, e.g. the install
   folder), **build** (compile and link), **install** (copy results to
   a folder). How each build system spells them:
   - autotools: `./configure --prefix="$PWD/install"`, `make`,
     `make install` (programs land in `install/bin`, which you run by
     path or add to `PATH`; samtools' install page shows this);
   - CMake: `cmake -S . -B build` (configure: writes a build system),
     `cmake --build build` (runs it), `cmake --install build --prefix …`;
   - plain `Makefile`: `make` runs whatever recipes it contains (not
     always compiling, and the Makefile may choose its own compiler);
   - Rust `cargo build --release`; Go `go build`.
   The prefix is given to `configure` (or CMake), not to every
   `make install`. Build-time needs (compiler, library **headers**, e.g.
   `zlib.h`) are separate from run-time needs (the shared libraries
   themselves); readers of packaged tools only ever meet the second.
   A recognition box for the first build error readers usually see,
   `fatal error: zlib.h: No such file or directory` (a missing header;
   the fix is the library's development package in the environment,
   not copying files by hand), with no lesson on include paths.
   *Then when to build at all:* almost never first. Order to try, as a
   compact table (`tbl-install-routes`: route · who keeps it updated ·
   laptop and cluster? · chapter): the book environment or Bioconda
   (`pixi add`, Chapter 23) → the site's module (Chapter 10) → a
   container (Chapter 24) → build from source, only when the tool or
   version you need is not packaged, and record the commit you built
   (provenance, Chapter 3). [`fig-build-steps`, `tbl-build-systems`,
   `tbl-install-routes`; misconception `install-means-compile`;
   self-check]

8. **Julia, Perl, and the rest.** *Start with recognition, read not
   run:* a ten-line annotated Perl script of the kind found in older
   pipelines and methods sections (`#!/usr/bin/perl`, `use strict;`,
   a `while (<>)` loop counting FASTA headers); readers say what it
   does. *Then name it:* **Perl** was the main bioinformatics
   scripting language in the 1990s–2000s (BioPerl) and readers still
   meet it in maintained and older tools and helper scripts; it is on
   most Linux systems. The book uses R and Python for new analysis
   scripts. **Julia** (brief): a language for numerical work that
   compiles code just before running it, with a bioinformatics
   ecosystem (BioJulia); not in the book environment. One sentence
   each, recognition only: **Groovy** (inside Nextflow, Chapter 27),
   **SQL** (Chapter 19), **WDL/CWL** (Chapter 28), **Fortran** (inside
   R's and NumPy's linear algebra), **MATLAB** (some imaging and older
   proteomics code). [`tbl-language-summary`; self-check]

9. **Summary and where Part III goes.** `tbl-language-summary`
   (language · how you normally run it · where you meet it · what you
   do with it · chapter) as the chapter's reference card. Chapter 12
   (R) and Chapter 13 (Python) follow; readers may do one first.

## Visuals and teaching aids

### Figures (SVG, §7)

Color roles (STYLE-GUIDE §2): `given` only for data (the FASTQ file,
count output); `good` only for a successful run or a check that passes
(50000); `warn` only for failures and pitfalls (Exec format error,
missing header); programs, compilers, and runtimes in neutral `ink`,
`line`, and `surface`; parts readers do not need to touch `muted`.
Every outcome is also labeled in text and shape, never by color
alone. Text as real SVG text.

| Label | Section | Kind | What it shows |
|:------|:-------:|:-----|:--------------|
| `fig-launch-routes` | 2 | static | Three lanes, one per way a program is run. **Script:** a text page (`#!/usr/bin/env bash`, a few readable lines) → the interpreter named by the shebang (itself a native program) → runs. **Native executable:** source page (`count_lines.c`) → compiler (once, by whoever packaged it) → a page of bytes labeled "machine code for osx-64" → runs directly on the CPU. **Runtime:** Java/Nextflow → bytecode → JVM (compiles to machine code while running). Under each file, the `file` output that identifies it, and a note under the native lane: "`file` does not say which language this came from". |
| `fig-language-layers` | 5 | static | The running bulk RNA-seq example left to right: FASTQ (`given`) → QC → quantification → counts → differential expression → plot. Three bands under it: **you drive it with** (bash, Nextflow/nf-core), **the tool is written in** (FastQC Java, STAR C++, Salmon Rust from 2.0, MultiQC Python; checked 2026-11-30 in `appendix_b_tool_facts.md`), **you analyze in** (R, DESeq2). No single-cell branch. Caption: the series' division of labor as a teaching convention; single-cell and machine learning in Python are in `tbl-r-vs-python`. |
| `fig-build-steps` | 7 | stepped (5 steps) | (1) a folder with `count_lines.c` and `Makefile`; (2) `make` reads the rule: target, the file it depends on, the recipe (tab-indented, labeled); (3) the compiler turns source into `count_lines` (machine code for this platform); (4) `zcat … \| ./count_lines` gives 50000 (`good`); (5) `make` again → "up to date", because the program is newer than the source; editing the source makes it rebuild (pointer to Chapter 25). |

Considered and dropped: an install-routes ladder SVG (its columns fit
a table better, `tbl-install-routes`); a timeline of languages in
bioinformatics (every date needs a source and it teaches nothing
readers act on).

### Interactive figure (Observable JS)

- None proposed. Considered: a "which platform will this run on?"
  picker. `tbl-platform-names`, `tbl-platform-errors`, and the §3
  self-check teach the same with less code.

### Tables (§5)

| Label | Section | Columns |
|:------|:-------:|:--------|
| `tbl-three-questions` | 2 | Question · what answers it · example (shown in §2 above) |
| `tbl-file-output` | 2 | What `file` prints (Linux and macOS wording, captured) · what it is · how it runs — ELF / Mach-O executable (incl. `pie executable`); `Bourne-Again shell script`; `POSIX shell script`; `Python script`; `Perl script`; `symbolic link to …` (use `file -L`); `Java archive` (`.jar`, run with `java -jar`) |
| `tbl-platform-names` | 3 | `uname -sm` · what `file` shows · pixi platform — `Linux x86_64` / ELF x86-64 / `linux-64`; `Darwin x86_64` / Mach-O x86_64 / `osx-64`; `Darwin arm64` / Mach-O arm64 / `osx-arm64`; `Linux aarch64` / ELF ARM aarch64 / `linux-aarch64` (not in the book's environment) |
| `tbl-platform-errors` | 3 | Message · what happened · fix — `Exec format error` (wrong OS or CPU); `GLIBC_2.xx not found` (built for a newer Linux than this one; quoted and attributed); `cannot open shared object file: libz.so.1` (a run-time library is missing: install the program with its environment or module); `bad interpreter: No such file or directory` (the shebang names an interpreter that is not there, e.g. a copied pixi script; Chapter 7) |
| `tbl-r-vs-python` | 5 | Task · R (packages) · Python (packages) · series book that teaches it — bulk RNA-seq DE, genomic ranges, single-cell, reading BAM/VCF in code, machine learning, plots, reports (Quarto in both) |
| `tbl-package-sources` | 5 | Language · main repository · bioinformatics repository · installer the book uses — R: CRAN, Bioconductor; Python: PyPI; both and command-line tools: conda-forge, Bioconda; installer: pixi (Chapter 23) |
| `tbl-tool-languages` | 6 | Tool · language · to run it you need · note (about eight rows, shown in §6 above) |
| `tbl-build-systems` | 7 | Build system (file that shows it) · configure · build · install — autotools (`configure`), CMake (`CMakeLists.txt`), plain Make (`Makefile`), Cargo (`Cargo.toml`), Go (`go.mod`) |
| `tbl-install-routes` | 7 | Route · who keeps it updated · works on laptop and cluster? · chapter — book environment / Bioconda; site module; container; build from source |
| `tbl-language-summary` | 9 | Language · how you normally run it · where you meet it · what you do with it · chapter — bash, AWK, R, Python, Perl, Julia, C/C++, Java/Groovy, Rust, Go, SQL |

### Code (§6)

- **Where commands run:** `filename="Terminal (laptop)"` for
  everything; the same commands work on a login node (nothing is
  heavy), said once in §1. §3's cluster `uname -sm` is captured output.
- **Tier:** the `file`, `head`, read-count, and `make` commands are
  *precomputed* on the laptop (captured output in `.console` blocks,
  dated, user name replaced by `<user>`), plus captured Linux output
  for the `file` lines. Julia, Perl, GATK, and the real-tool build
  recipes are *shown, not run*. `tbl-platform-errors` rows come from a
  real capture where one is easy (Exec format error, check 3) and are
  otherwise quoted and attributed; no failures are manufactured.
- **Annotations** on the `file` command, the `Makefile` rule (target,
  dependency, tab, recipe, `$(CC)`), and the `--java-options` line.
- **Tabset** for the one-task, three-languages block (§5), as series
  `PLAN.md` §4 allows in this book only.
- **Supplied files:** `count_lines.c` and `Makefile` for §7 only, shown
  in full in the page for readers to save (Decision 7), like Chapter
  10's job scripts; the Perl script is printed, read not run. No
  download, so Decision 4's reader-files URL is not created yet.

### Plots

- None. Nothing measured needs plotting (timings are deliberately
  left out, §5).

### Animation (manim)

- None. The build is a short sequence the reader steps through
  (`fig-build-steps`).

### Callouts (§3, at most ~3 per screen)

| Section | Type | Content |
|:-------:|:-----|:--------|
| 1 | Learning goals | the five goals above |
| 1 | Key idea | You mostly drive programs written in other languages; the language you write in is chosen by your field's packages and your lab. |
| 2 | Background | Bytecode, the JVM, and just-in-time compilation in three sentences: "interpreted or compiled" is a spectrum; ask what must be installed to run it. |
| 3 | Misconception | `binary-runs-anywhere` |
| 5 | Pitfall | Lines ÷ 4 works only on this known file; the R line reads the whole file into memory. Use `seqkit stats` (Chapter 15). |
| 5 | Misconception | `pick-the-best-language` |
| 5 | Misconception | `r-python-too-slow` |
| 6 | Misconception | `java-uses-job-memory` (the `-Xmx` pitfall, written as the misconception) |
| 7 | Misconception | `install-means-compile` |
| 7 | Tip | If you must build on a cluster: a compute node, an install folder in project storage, and the commit recorded. |

§5 has three callouts: put the pitfall beside the tabset, then
`pick-the-best-language` after `tbl-r-vs-python`, then
`r-python-too-slow` after the package paragraph, so no screen holds
more than three.

### Self-checks and exercises (§4)

- **Self-checks** (one per concept section, answer folded):
  - §2: `file` says a program is `ELF 64-bit LSB pie executable,
    x86-64`. What have you learned, and what have you **not** learned?
    (Learned: a native Linux program for x86-64. Not learned: what
    language it was written in, or whether its libraries are present.)
  - §2: A script starts `#!/usr/bin/env python3`. You run it as
    `./tool.py`, then as `bash tool.py`. What runs it each time? (The
    first `python3` found on `PATH`; then bash, which fails on Python
    code.)
  - §3: You copy `seqkit` from your Mac to the cluster and run it.
    What happens, and what do you do instead? (`Exec format error`;
    install it on the cluster from the environment, Chapter 9.)
  - §5: Your lab's bulk RNA-seq code is in R and a collaborator sends
    a Scanpy notebook. Which do you learn first? (The one your daily
    work uses, R here; read enough Python to follow the notebook.)
  - §5: The Python counting line prints 1250.25 on a new file. What
    does that tell you? (The line count is not a multiple of four: the
    file is not plain four-line FASTQ or is cut short; check it with
    `seqkit stats`.)
  - §6: A job has `--mem=8G` and runs GATK with `-Xmx8g`. What can go
    wrong? (The heap may grow to 8 GB, and the JVM needs memory beyond
    the heap, so the job can pass its limit and be stopped; give the
    heap less than the request.)
  - §7: A README says `cmake -S . -B build` then `cmake --build build`.
    Which file tells you this is a CMake project, and what do you try
    before building? (`CMakeLists.txt`; Bioconda via pixi, a module, a
    container.)
  - §8: A methods section lists `fix_headers.pl`. What do you need to
    run it? (Perl, usually already on Linux, plus any modules it
    `use`s.)
- **Exercises:** none required (overview). Two optional ones:
  1. **(Optional) Inspect your own tools.** Record the three fields
     (launcher kind, interpreter or runtime, OS and CPU) for every
     program the book has used so far (`seqkit`, `shellcheck`, `nano`,
     `tree`, `python`, `Rscript`, `R`) and, on a cluster, for one
     `module load`ed tool. Then look up each tool's language in its
     documentation and add it.
  2. **(Optional) Build, change, rebuild.** Run §7's build; edit
     `count_lines.c` to print lines instead of reads; predict what
     `make` does, run it, and check the new number (200000). On a
     cluster, rebuild it there with the environment's compiler and
     compare `file` on the two programs.

## Examples and data

- **Toy examples:** `count_lines.c` and its `Makefile` (§7); a printed
  Perl script and a three-record FASTA in the page (§8); the `file`
  outputs of the environment's programs; a five-line text file to show
  the counting limit (§5 self-check).
- **Running dataset:** `data/raw/SRR6357070_1.fastq.gz` (`WT_REP1`,
  read 1, 50,000 reads; already in the project since Chapter 3, so no
  new download and no new row in `data/README.md`). Counted with AWK,
  R, Python, and C: 50000 each, matching `seqkit stats -T`
  (*observed* 2026-11-24, Intel Mac).
- **Book environment:** no change needed. `make` and a C compiler are
  already in it on all three platforms through `r-base` (*observed* in
  `pixi.lock`). Not in it: Perl, Java, Julia, zlib headers (`zlib.h`
  absent in `.pixi/envs/default/include`, *observed*); none is needed
  because those parts are shown, not run.
- **Where commands run:** laptop for everything; the optional
  exercises also on a login node.

## Misconceptions

New entries for `misconceptions.yml` (add when the plan is agreed):

- `binary-runs-anywhere`: "A program that runs on my laptop will run
  on the cluster if I copy it over." Reality: a native executable needs
  a compatible operating system, CPU, and libraries; copy the
  environment's files (`pixi.toml`, `pixi.lock`) or the source, and
  install there. Script source often travels, but its interpreter,
  packages, and tools must be installed on each machine. Probe: you
  copy `.pixi/envs/default/bin/seqkit` from a Mac to Nova and run it.
  What happens? (`Exec format error`.) [§3 callout,
  `tbl-platform-errors`, self-check]
- `pick-the-best-language`: "I have to find the best language before I
  start." Reality: the languages here can all do the everyday tasks
  (one count, three languages, 50000 each); choose by the packages your
  field uses and what your lab writes, and learn the other well enough
  to read it. Probe: a lab's analyses are all DESeq2 and GenomicRanges.
  Which language should a new student practise first? (R.) [§5
  callout, tabset]
- `r-python-too-slow`: "R and Python are too slow for real genomic
  data." Reality: the heavy steps usually run in compiled tools, and
  many R and Python operations run optimized compiled code underneath;
  they get slow mainly when code loops over each element where a
  library operation exists (Chapter 35). Probe: summing a column of 10
  million numbers with `sum(x)` in R or `x.sum()` in pandas: fast or
  slow? (Fast: compiled underneath.) [§5 callout]
- `java-uses-job-memory`: "If my job asks for 8 GB, my Java tool can
  safely use an 8 GB heap." Reality: `-Xmx` sets the maximum heap only;
  the JVM needs memory beyond it, and the job's limit covers
  everything, so give the heap less than the request (how much less
  depends on the tool). Probe: `--mem=8G` and `-Xmx8g`: safe? (No.)
  [§6 callout, self-check]
- `install-means-compile`: "Installing a tool means downloading its
  source and compiling it." Reality: for almost every bioinformatics
  tool, a package (Bioconda via pixi), a module, or a container is
  faster and easier to reproduce; build only when no package exists,
  and record what you built. Probe: a tool's README starts with
  `./configure && make`. What do you try first? (Search Bioconda; then
  modules; then a container.) [§7 callout, `tbl-install-routes`]

Existing entries revisited (add `11-language-landscape` where they
appear): `script-needs-bash` (§2: the shebang picks the interpreter
when run directly), `which-is-enough` (§2: find the file first, then
inspect it), `installed-everywhere` (§3: installed on the laptop is not
installed on the cluster, now with the platform reason).

## Links to other chapters and books

- Builds on: Chapter 1 (`tbl-language-threads`), Chapter 2
  (`pixi.toml`, platforms, `fig-pixi-parts`), Chapter 6 (AWK), Chapter
  7 (shebang, `PATH`, `type -a`, line endings), Chapter 8 (scripts as
  glue), Chapter 9 (reinstall, don't copy), Chapter 10 (modules,
  `--mem`, passing CPUs to the tool).
- Leads to: Chapter 12 (R) and Chapter 13 (Python; format-aware
  parsing vs line counts); Chapter 15 (FASTQ properly); Chapter 19
  (SQL); Chapter 23 (package channels, runtime versions, environments,
  lockfiles, `pixi add`); Chapter 24 (containers carry their own
  platform: images are `linux/amd64` or `linux/arm64`); Chapter 25
  (Make as a workflow tool, starting from §7's "up to date"); Chapter
  26–27 (Nextflow, Java, Groovy); Chapter 33 (sourmash); Chapter 34
  (writing code); Chapter 35 (vectorization, why loops are slow);
  Chapter 36 (numbers inside the machine).
- Other books: Transcriptomics and Genomics use R, Python, and
  compiled tools as `fig-language-layers` shows and link here for "why
  this tool needs this"; the Statistics book uses R.

## Official links to include

- Languages: [GNU Bash manual](https://www.gnu.org/software/bash/manual/)
  (incl. [Shell Scripts](https://www.gnu.org/software/bash/manual/html_node/Shell-Scripts.html)),
  [R project](https://www.r-project.org), [CRAN](https://cran.r-project.org),
  [Bioconductor](https://bioconductor.org),
  [Python](https://www.python.org) (glossary: bytecode),
  [PyPI](https://pypi.org), [Julia](https://julialang.org) (JIT
  docs), [BioJulia](https://biojulia.dev) (*to check* URL),
  [Perl](https://www.perl.org), [BioPerl](https://bioperl.org),
  [Rust](https://www.rust-lang.org), [Go](https://go.dev),
  [OpenJDK](https://openjdk.org), Java launcher documentation
  (`-Xmx`).
- Package channels and installer: [conda-forge](https://conda-forge.org),
  [Bioconda](https://bioconda.github.io), [pixi](https://pixi.sh)
  (platforms reference, incl. Rosetta).
- Build tools: [GNU Make manual](https://www.gnu.org/software/make/manual/),
  [CMake command-line manual](https://cmake.org/cmake/help/latest/manual/cmake.1.html),
  [GCC](https://gcc.gnu.org), [Clang](https://clang.llvm.org),
  [Cargo book](https://doc.rust-lang.org/cargo/).
- Tools in `tbl-tool-languages`: each tool's own site (seqkit
  `bioinf.shenwei.me/seqkit`, samtools/htslib `www.htslib.org`
  (download and install page), GATK `gatk.broadinstitute.org`
  (command-line syntax article), Nextflow `nextflow.io` / Seqera docs
  (Java requirement), MultiQC `multiqc.info`, sourmash
  `sourmash.readthedocs.io`, ShellCheck repository), checked at
  drafting.
- `file` command: the [file(1) project](https://www.darwinsys.com/file/)
  (*to check* it is the official home).
- All links rechecked at drafting.

## Further reading (candidates)

To verify with scite and fetch BibTeX from the DOI before adding; final
list 3–6, weighted toward practical R/Bioconductor, Python, and
package distribution rather than language history:

- Huber et al. (2015), "Orchestrating high-throughput genomic analysis
  with Bioconductor", *Nature Methods*: what Bioconductor is and why it
  is R. *DOI to fetch.*
- Cock et al. (2009), "Biopython: freely available Python tools for
  computational molecular biology and bioinformatics",
  *Bioinformatics*. *DOI to fetch.*
- Grüning et al. (2018), "Bioconda: sustainable and comprehensive
  software distribution for the life sciences", *Nature Methods*: why
  installing is not compiling (§7). *DOI to fetch.*
- Stajich et al. (2002), "The Bioperl toolkit: Perl modules for the
  life sciences", *Genome Research*: Perl's place in the field's
  history. *DOI to fetch.*
- Bezanson et al. (2017), "Julia: a fresh approach to numerical
  computing", *SIAM Review*: only if Julia stays more than one
  sentence. *DOI to fetch.*
- Perkel, J. M. (2020), "Why scientists are turning to Rust", *Nature*
  (news feature): newer compiled tools. *Check* it is openly readable.

## Checks to capture

Narrowed to what the finished reader examples need. Austin's run sheet:
`chapter_11_checks.md` (2026-11-24).


**Status (2026-12-08):** 1–3 done (WSL, Nova, Ceres, Apple silicon;
results in `chapter_11_checks.md`); 4 not possible (no Mac without
developer tools), replaced by documentation (Decision 8); 5 partly
done in `appendix_b_tool_facts.md`, the rest at drafting (ShellCheck,
sourmash, Nextflow's Java range, a source for the `GLIBC_… not found`
row, since the WSL-built program ran on Nova).

1. `file -L` on `seqkit`, `python`, `Rscript`, `R`, `shellcheck` in
   the environment on **Linux/WSL** (Ubuntu 26.04) and on one cluster
   login node, plus `uname -sm` there: exact wording for the check,
   `tbl-file-output`, and `tbl-platform-names`. Also on an
   Apple-silicon Mac if one is available.
2. The `count_lines` build on **linux-64** (WSL and one cluster) with
   `pixi run make` (the checks used `--manifest-path`, no longer
   needed now that `ch11/` is inside the book folder): does `$(CC)` resolve to the
   conda GCC? Does `./count_lines` run outside pixi there (`ldd`)?
3. Copy the Mac-built `count_lines` to Nova and run it: capture the
   exact `Exec format error` line.
4. The build on a **Mac without Xcode or the Command Line Tools** (or
   after confirming in pixi/conda-forge docs what the compiler needs):
   what error appears, and what the reader installs. Decides the
   wording of §7's "why optional".
5. Verify `tbl-tool-languages` against each tool's documentation and
   build files, and the Nextflow Java range.
Dropped from the list (review): uname and Perl on all three sites, a
manufactured GLIBC failure, a live Java out-of-memory job, and a Julia
one-liner (Julia is no longer shown as code). Also dropped (Austin,
2026-11-24): building seqtk to capture the `zlib.h` error; the
recognition box quotes the message instead.

## Austin's notes

-

## Decisions (Austin, 2026-11-24)

1. **Build:** captured output in the text, with an optional run for
   readers whose compiler works (a fresh Mac may need Apple's developer
   tools first). A missing SDK never blocks the chapter.
2. **Book environment:** add nothing. Perl, Java, Julia, and the
   real-tool build are shown, not run.
3. **Example tools:** tools readers meet in this series: FastQC,
   Salmon/STAR, and MultiQC (nf-core/rnaseq); samtools; GATK (Genomics
   book); seqkit; ShellCheck; sourmash (Chapter 33).
4. **Reader files:** one pinned URL for all supplied chapter files: a
   single reader-files variable in `_variables.yml`, pointing at a
   tagged folder in the book repo with one subfolder per chapter
   (`ch10/`, `ch11/`, …). Applies to Chapter 10's job scripts too;
   the variable's name and folder are set when the first reader-facing
   download command is written.
5. **Python's `/` output:** show `50000.0` with one sentence (Python's
   `/` always gives a float; Chapter 13).
6. **seqtk capture:** skipped; the `zlib.h` recognition box quotes the
   message.

## Decisions (Austin, 2026-12-08, final review)

7. **§7's files are saved from the page**, as Chapter 10's job
   scripts are (the plan had assumed Chapter 10 downloaded them; it
   does not). One recognition line on `missing separator`. Decision
   4's pinned reader-files URL waits for the first chapter whose files
   are too long to copy by hand.
8. **Mac without developer tools:** check 4 could not be run; §7's
   "why optional" is worded from Apple's and conda-forge's
   documentation (`xcode-select --install`), not a capture.

## Open questions

- None at the moment.

## Review response (2026-11-24)

`chapter_11_codex_review.md` read in full; its testable claims were
re-run before changing anything (*observed* 2026-11-24): `pixi.lock`
declares `__glibc=2.28` for `linux-64`; `make` and clang are locked for
`osx-arm64` as well as `osx-64`; Python's `//` gives 1 and `awk` 1.25 on
a five-line file; an executable text file with no shebang runs (bash
treats it as a shell script); this Mac has Xcode, which is where the
compiler found its SDK; `count_lines` links only `libSystem`; `seqkit
stats -T` gives 50000. All points accepted; what changed:

- **Script vs compiled repaired (review 1).** Three questions (which
  file, what kind, what language) in `tbl-three-questions`; "native
  executable" replaces "binary/compiled program"; the no-shebang rule
  and the "garbage" self-check removed; `file` does not show the source
  language; Chapter 7's `./script` vs `bash script` restated; bytecode
  and JIT in a two-sentence Background callout; summary column "how you
  normally run it". `2to3` (removed in Python 3.13) and the `od`
  curiosity dropped.
- **Portability as compatibility (review 2).** OS, CPU, and libraries;
  `tbl-platform-names` mapping; Linux `pie executable` wording expected;
  scripts "often portable, provided…"; Java needs a supported version;
  Rosetta without a speed claim; the lockfile's glibc baseline
  mentioned; no manufactured GLIBC failure.
- **Read counters bounded (review 3).** Three tabs (Perl tab removed);
  Python uses `/` so it does not silently round; limits in a pitfall
  callout beside the tabset (known file, not a parser, R reads all into
  memory; `seqkit stats` and Chapter 15); vectorization wording
  softened.
- **Build demo and recipes (review 4).** Captured worked example with
  optional run; full reader setup; reads uncompressed stdin;
  `unsigned long long` counter; Mac SDK prerequisite; runs outside pixi
  (checked); build systems as configure/build/install stages;
  `--prefix` given to `configure`; build-time vs run-time needs; seqtk
  capture made optional with its caveats.
- **Java memory precise (review 5).** `-Xmx` = maximum heap; heap
  exhaustion vs the job limit; one placeholder GATK pattern; no default
  percentage; threads described as a tool property; one callout, not
  two; `-Djava.io.tmpdir` deferred.
- **Representative tools (review 6).** One merged, eight-row table;
  sourmash (Python + Rust) as the Rust example; Go's static linking as
  seqkit's packaging choice; Julia and Perl reworded; the division of
  labor called a teaching convention; single-cell removed from
  `fig-language-layers`.
- **Added distinctions.** Tool / package / runtime paragraph; runtime
  versions as recognition checks; channels vs installer.
- **Scope.** Minimum route now includes §3's core; the §6 guessing
  table is a reveal; `fig-install-routes` SVG replaced by
  `tbl-install-routes`; `tbl-when-bash` merged into prose;
  `tbl-language-consequences` merged into `tbl-tool-languages`;
  outcome and check rewritten with two transfer questions; checks
  narrowed.

Where this plan goes slightly differently from the review:

- **Counter overflow** (review 4): `long` is already 64-bit on all
  three supported platforms, so the original program could not
  overflow there; `unsigned long long` is used anyway because it costs
  nothing and states the intent.
- **Perl recognition** (review open question 3): kept as a printed,
  annotated script that readers read rather than run, as the review
  suggests; no download.

## Drafting notes (2026-12-08)

Drafted in `chapters/11-language-landscape.qmd`, with
`figures/launch-routes.svg`, `language-layers.svg`, and
`build-steps.svg` (stepped, five steps). Outputs recaptured on the
Intel Mac on 2026-12-08 (all as in this plan); Linux `file` lines
recaptured on Nova the same day. Catch-up script: `LAST_KNOWN` 12,
`tests/catchup/ch12.sh`, chapter 12 in CI; `make check` and
`tests/catchup/run.sh 12` pass. Facts checked against official pages
the same day (a subagent; quotes kept in the session).

Where the draft differs from or adds to the plan:

- **`file` and the source language.** On Linux, `file` prints `Go
  BuildID` for seqkit, so the text says `file` does not *in general*
  show the language, with that hint as the exception.
- **`R`'s launcher** is `#!/bin/sh`, 307 lines, ending in `exec` of
  `lib/R/bin/exec/R`; shown with one `grep`.
- **GLIBC row:** no official page prints the message; the rule is
  attributed to PEP 513 instead.
- **Nextflow:** Java 17 up to 26 (install page, 2026-12-08), dated in
  the text. Nextflow is "Groovy and Java" in `tbl-tool-languages`.
- **Rosetta:** quoted from pixi's platform table, no speed claim.
- **`missing separator`:** make 4.4.1 adds "(did you mean TAB instead
  of 8 spaces?)"; quoted as captured.
- **`tbl-r-vs-python`** gained pyranges and tidymodels so neither
  column is empty except bulk DE.
- **Perl section:** Trim Galore's move from Perl to Rust (v2) added as
  one sentence (Appendix B facts).
- **Check** is its own short section, *Check your understanding*,
  before the optional exercises.
- **Further reading:** Huber 2015, Cock 2009, Grüning 2018, Stajich
  2002, Perkel 2020 (scite-verified; Bezanson 2017 left out, Julia is
  one sentence).
- **Links:** BioJulia is `https://biojulia.dev` (`biojulia.net` now
  redirects to an unrelated site: never link it).

## Draft review response (2026-12-09)

`reviews/chapter_11_codex_review.md` (of revision `eba21a4`) read in
full; every testable claim re-run first. Confirmed: the C program
prints `1`, status 0, for five lines with no final newline (AWK, R,
Python give 1.25); a failed `zcat` still lets AWK print a count;
minimap2's locked builds depend on `libzlib` and `k8`, not HTSlib; the
lock records `__linux=4.18`, macOS baselines, and per-package glibc
floors (minimap2 `>=2.17`); the default environment has `libzlib` but
no `zlib.h`, `tools` has `zlib`; Chapter 9's rsync excludes
`/ch[0-9][0-9]/`; changing the Makefile's options leaves `make` "up to
date"; PyDESeq2 exists ("A python implementation of DESeq2", scverse);
nf-core/rnaseq calls the STAR/Salmon step "alignment and
quantification". All six findings and the teaching points accepted,
with one partial difference: the tiny `count_lines` build stays fine
on a login node (about a second); the compute-node tip is now scoped
to real tools instead of moving Exercise 2 into an interactive
session.

Changes: C program's contract (newline-terminated input, checks only
divisibility) in its comment and prose; read-count pitfall adds that a
whole number does not prove a good file, and the pipeline status;
separate samtools and minimap2 rows; `ELF` and the `file` table
qualified ("for the book's examples", loader and libraries); baselines
described per platform with per-package floors; GLIBC row reworded;
Java remedies conditional on the observed failure, wrappers differ by
tool, `OUT_OF_MEMORY` "on the book's clusters"; final check now asks
path, kind, and evidence, reuses `head` on `R`, asks where to find the
language, and adds the copy and Java questions; Exercise 2 copies only
the two sources to a fresh `ch11/` on the cluster; `make` rebuild rule
stated exactly; prefix scoped to autotools (CMake either way); zlib
note names the default and `tools` environments; R/Python table says
"common examples", adds PyDESeq2; performance claim scoped, with the
misconception's reality and probe updated in `misconceptions.yml`;
CPython caches imported modules; `/` scoped to two whole numbers; Perl
`strict`/`warnings`/`$` corrected; prerequisites name `src/run_all.sh`
and the Chapter 10 update; duplicated "install page" removed;
`fig-language-layers` step renamed "alignment and quantification" and
its caption separates gene counts from per-file read totals.
