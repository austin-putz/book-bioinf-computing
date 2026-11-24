---
title: "Chapter 11 plan — Codex review"
subtitle: "Advisory review · corrections, gaps, and suggested improvements"
date: 2026-11-24
---

Reviewed [chapter_11.md](chapter_11.md) against the repository and series
instructions, [chapter outline](PLAN_CHAPTERS.md), chapter template,
shared theme style guide, earlier Codex plan reviews, the current book
environment and lockfile, relevant written shell chapters, and the
Chapter 12–13 plans. Locations below refer to the plan's section numbers
and named tables as reviewed on 2026-11-24. This is an advisory review;
the source plan, book, main outline, environment, and Austin's notes are
unchanged.

**Overall assessment:** the main topics are already present, and the
sequence largely works. Keep the familiar tools, the surprising `R`
launcher, the platform explanation, and the emphasis on choosing R or
Python through packages and collaborators. The most important changes
are to repair the script/compiled distinction, bound the counting
example, make the build advice precise, and keep an overview chapter
from becoming several installation and programming tutorials. There is
no need to add more languages or substantially reorder the chapter.

## Corrections before drafting

### 1. Inspect the launcher without claiming to classify every program

**Priority: high. Locations:** outcome/check; learning goals 1–2;
sections 2 and 9; `fig-script-vs-binary`, `tbl-file-output`,
`tbl-language-summary`; section 2 self-checks.

The plan promises that readers can classify **any** program as either a
script or a compiled program. The four-program check actually exposes
three different questions:

| Question | What answers it? | Example |
|:---------|:----------------|:--------|
| Which command/file will run? | Resolve it inside the intended environment. | The book's `R`, rather than a system installation. |
| What kind of file is that launcher? | `file -L`; inspect the first line when it is text. | `R` is a shell script; `python` is a native executable on the checked Mac. |
| What implements the tool behind it? | Its official documentation/source. | The Python interpreter is itself compiled; R's shell launcher starts the R runtime. |

Teach those questions explicitly. Otherwise a student can correctly
observe that `python` is machine code and incorrectly conclude that
their Python script no longer needs an interpreter. Likewise, `file`
does not generally tell whether a native executable came from C, Go,
Rust, or Haskell. The repository lookup and the file inspection answer
different questions.

Replace “a compiled program (a binary, an executable)” with “a native
executable contains machine code for a target platform.” **Executable**
also describes scripts, while binary files include many things that are
not executable programs. Keep the terminology anchored to programs here;
binary data formats belong in Part IV.

Remove the proposed rule that an executable without a shebang is
usually compiled, and replace the “`head` prints garbage” self-check.
I ran an executable text file with no shebang successfully through
Bash. No shebang does not establish native code, and unreadable bytes
do not establish a runnable program. Ask instead: “`file` identifies
this file as an ELF executable for x86-64; what have you learned, and
what have you **not** learned about its implementation language?”

Also restate Chapter 7's invocation distinction: the shebang selects
the interpreter for direct execution; an explicit command such as
`bash script.sh` selects Bash itself. `#!/usr/bin/env python3` searches
the invocation's `PATH`, while an absolute shebang names a particular
path. The [Bash script documentation](https://www.gnu.org/software/bash/manual/html_node/Shell-Scripts.html)
supports that distinction.

Keep Java as the short middle case, but call the JVM a **runtime**
that executes bytecode and can compile it to machine code during a
run. Avoid implying that Python reads and executes source line by line
without compilation: CPython also uses bytecode. Julia's usual execution
also involves just-in-time compilation. Two sentences are enough; no
compiler survey is needed. See the [Python bytecode glossary](https://docs.python.org/3.12/glossary.html#term-bytecode)
and [Julia JIT documentation](https://docs.julialang.org/en/v1/devdocs/jit/).
Change the summary table's “script or compiled” column to **“how you
normally run it”** so SQL, Julia, and Java do not need misleading labels.

### 2. Describe portability as compatibility, not a guarantee from OS and CPU

**Priority: high. Locations:** section 3; learning goal 2;
`tbl-platform-errors`; `binary-runs-anywhere`; optional exercise 2;
checks to capture 5–6.

The Mac-to-Linux example is useful and should stay. Revise the general
claim to: **a native executable needs a compatible OS, CPU architecture,
and runtime libraries/system versions.** OS and CPU are the first checks,
not sufficient proof that a program will run. The existing missing-library
and glibc rows already illustrate the extra requirements; make the prose
agree with them. Add only a short recognition note that CPU instruction
requirements can matter even within `x86_64`; do not introduce an ABI lesson.

`file` can identify the native format and architecture; it does not
certify the complete Conda platform contract or all runtime dependencies.
On Linux it may report a **PIE executable**, with wording that differs
from the anticipated `ELF 64-bit LSB executable`. Grade the interpretation,
not an exact string. Provide an OS/architecture mapping rather than
requiring readers to deduce `linux-64` from undocumented naming rules.

Change “scripts travel between platforms” to “script source is often
portable, provided its interpreter, packages, external commands, paths,
and line endings are compatible.” This reuses Chapters 7–9 without
re-teaching them. Java bytecode also needs a compatible Java version
and any native dependencies; “wherever a JVM does” is too broad.
[Nextflow's installation requirements](https://docs.seqera.io/nextflow/install)
are a practical example of a supported Java-version range.

Keep Rosetta as a qualified exception to native architecture matching;
drop the blanket performance claim “slowly.” Pixi documents Intel
packages running through Rosetta on Apple Silicon; this is not evidence
that every program has the same slowdown. Link the
[Pixi platform documentation](https://pixi.prefix.dev/v0.61.0/reference/pixi_manifest/)
and retain a real Apple-silicon capture as a remaining check.

Do not expect the WSL-to-cluster test to produce a glibc failure simply
because WSL has a newer distribution. A compiler can target an older
system baseline. The checked-in lockfile itself declares `__glibc=2.28`
for `linux-64`, and conda-forge documents its use of
[sysroots and compatibility targets](https://conda-forge.org/docs/maintainer/knowledge_base/).
Either outcome is informative; do not keep changing builds until an
expected failure appears. A documented, clearly attributed error example
is sufficient for this overview.

### 3. Label the read counters as a comparison on one known input

**Priority: high. Locations:** section 5; section 7's C counter;
examples/data; `pick-the-best-language` and `r-python-too-slow`.

I reran the four supplied AWK, R, Python, and Perl commands on the
existing reader FASTQ; all returned 50000, agreeing with SeqKit. Keep
that successful example, with three explicit limits:

- Dividing the line count by four assumes this known, complete,
  unwrapped four-line-per-record fixture. It is not a general FASTQ
  parser or validator. The format-aware route readers already use is
  `pixi run seqkit stats -T data/raw/SRR6357070_1.fastq.gz`.
- The Python tab uses integer division and silently returns 1 on a
  five-line toy input. The R/AWK/Perl divisions would give 1.25.
  Agreement on the valid fixture does not establish equivalent error
  handling. Do not advertise these as interchangeable production tools.
- The R expression reads the complete decompressed file into memory;
  the Python and AWK versions stream it. Say the R expression is for
  this tiny example, so students do not copy it onto a huge FASTQ.

Put the first limit beside the tabset and beside the C example, linking
forward to Chapter 15. This matters because Chapter 13 already plans
to contrast format-aware parsing with line-count shortcuts. Keep the
comparison's question narrow: **different languages can perform the
same task; choose by the useful packages and working context.** It
does not show that language choice never affects memory, numerical
behavior, or performance.

Use **Bash/AWK, R, and Python** as the main three tabs. Perl and Julia
do not need additional counting implementations to establish that
lesson. Removing the Perl tab also removes a system-Perl prerequisite
from the main reading path. If it is retained as optional material,
label it as using the system Perl; do not say every tab runs through
Pixi when two displayed commands do not.

Keep the decision not to publish timings. Replace “whole-vector
operations are fast and row-by-row loops slow” with “many array and
statistical operations use optimized compiled implementations; avoid
interpreted per-element work when an appropriate library operation
exists.” I/O, algorithm choice, data types, and memory still matter.
The [NumPy introduction](https://numpy.org/doc/stable/user/whatisnumpy.html)
supports the compiled-operations explanation; Chapter 35 owns the
qualification and measurement in depth.

### 4. Make the source-build demonstration complete and the recipes specific

**Priority: high. Locations:** section 7; `tbl-build-systems`;
supplied files; checks to capture 4 and 7; open questions 1–2 and 5.

The tiny `make` example is a good demonstration of source → native
executable → rerun only when needed. Its explicit `--manifest-path`
already handles the scratch folder correctly; keep that detail.
The checked-in lockfile also contains Make and C toolchains for **all
three** declared platforms through R's dependencies. There is no need
to add Java, Julia, or a second compiler environment for this overview.

Before drafting the runnable version:

- Supply the complete C file and Makefile, with a **real recipe tab**,
  and show scratch-directory creation and the pinned download/save
  locations before `cd`. The plan currently specifies the files but
  not a complete reader setup.
- Explain that this particular program reads **decompressed standard
  input**, not `.fastq.gz` directly. The decompressor in the pipe is
  doing a separate job. Use a counter type that will not overflow at
  a few billion newlines, and label the four-line assumption.
- Capture the activated compiler and build on the supported targets.
  An existing compiler in a lockfile does not prove that a fresh Mac
  has the required SDK/developer tools. Keep a captured-output route
  if a reader cannot build. The
  [pandas build guide](https://pandas.pydata.org/docs/development/contributing_environment.html)
  explicitly distinguishes the macOS developer-tools prerequisite
  from installing Conda compiler packages.
- Run the resulting demonstration executable through the same Pixi
  environment, or verify that direct `./count_lines` needs no
  environment-provided runtime library. Do not turn one successful
  Mac build into a promise about every platform.

Make the real-tool table describe **build-system stages**, not generic
commands inferred from a filename. Make runs recipes; the compiler
translates source; CMake configures/generates a build system;
`cmake --build build` invokes the selected build tool. A Makefile does
not even guarantee that its target compiles code. The
[CMake CLI manual](https://cmake.org/cmake/help/latest/manual/cmake.1.html)
documents the configure/build/install distinction.

Also correct “use `--prefix`” into a concrete, **shown-only** example
for a project that supports it:

```bash
./configure --prefix="$PWD/install"
make
make install
```

Here the prefix is supplied to `configure`; it is not a universal
`make install --prefix=…` option. Installed executables go under
`install/bin`, which must be invoked explicitly or placed on `PATH`.
The [SAMtools installation instructions](https://www.htslib.org/download/)
show this exact distinction. Mention build-time requirements such as
compiler/headers separately from runtime requirements such as shared
libraries. Readers normally need the latter when using a packaged tool.

The proposed seqtk failure capture needs particular care. Its current
[Makefile](https://raw.githubusercontent.com/lh3/seqtk/master/Makefile)
sets `CC=gcc` and its own `CFLAGS`, and links zlib with `-lz`.
Consequently it can override the activated compiler selection; an
absent `include/zlib.h` inside Pixi does not prove that another compiler
cannot find an SDK/system copy. Installing headers also does not by
itself prove that this recipe will search their directory. Treat both
the failure and repair as results to establish in the scratch
environment, not guaranteed captures. Do not expand this chapter into
debugging compiler include/link paths.

### 5. Teach resource options as tool interfaces, with a precise Java example

**Priority: medium. Locations:** section 6;
`tbl-language-consequences`; `java-uses-job-memory`; Java self-check;
check to capture 8.

Keep the Java-memory addition: it makes the language landscape useful
immediately after Chapter 10. Correct the explanation to say `-Xmx`
sets the **maximum Java heap**, not actual memory consumption or the
whole JVM's memory. The scheduler's allocation must accommodate the
heap, non-heap/native memory, and other processes in the job. A fixed
“few GB” reserve is an illustration, not a universally safe amount.
Java defaults depend on runtime/system configuration and wrappers;
there is no need to teach one default percentage. The
[Java launcher documentation](https://docs.oracle.com/en/java/javase/21/docs/specs/man/java.html)
defines the heap option and its runtime-dependent default.

Use one labeled command pattern, not a live GATK exercise:

```bash
gatk --java-options "-Xmx6g" ToolName [tool-specific arguments]
```

State that `ToolName` and the bracketed text are placeholders and that
an 8 GB allocation with a 6 GB heap is only an illustrative budget.
The [GATK syntax guide](https://gatk.broadinstitute.org/hc/en-us/articles/360035531892-GATK4-command-line-syntax)
confirms the wrapper syntax. Keep the self-check about an oversized
heap, but distinguish **heap exhaustion** (`Java heap space`) from
**job memory enforcement**, which may kill the process. `-Xmx16g`
does not allocate 16 GB immediately, and a particular Slurm state is
not guaranteed merely by setting that maximum.

Remove “C/C++/Rust/Go tools usually take a threads option” as a
language consequence. Parallelism, option names, defaults, and whether
an option counts total or additional threads belong to the **tool**.
Python/R tools can also run parallel native work. Link back to
Chapter 10's explicit resource-to-tool configuration and show only a
familiar example such as SeqKit's `-j`.

Keep one Java pitfall/callout rather than two that repeat each other.
Defer `-Djava.io.tmpdir` to the existing temporary-storage material
unless the chapter supplies a reason to use it here.

### 6. Use representative implementations without turning them into rules

**Priority: medium. Locations:** sections 5–6 and 8;
`tbl-tool-languages`, `tbl-language-summary`, `fig-language-layers`.

The named C/C++/Java examples are sensible, and adding **Go for
SeqKit** is especially useful. Keep ShellCheck/Haskell as the proposed
one-line aside: readers have already used it, so it illustrates that
they do not need to learn every implementation language.
[ShellCheck's own build instructions](https://github.com/koalaman/shellcheck#compiling-from-source)
explicitly identify Haskell.

Choose **sourmash: Python interface with a Rust core** as the Rust
example, rather than labeling the whole tool simply “Rust.” Its
[official documentation](https://sourmash.readthedocs.io/en/latest/)
identifies both languages, and Chapter 33 already names it. This
reinforces the chapter's mixed-layer lesson without adding an unrelated
tool. Verify remaining tool rows against source/build files and tool
documentation; GitHub's language percentages alone are not a runtime
dependency specification.

Qualify Go's “single self-contained programs” claim as a packaging
possibility, not a language guarantee. SeqKit's own published binaries
are specifically documented as statically linked, so that is a good
[concrete example](https://bioinf.shenwei.me/seqkit/).

Replace “Julia is as easy as Python and close to C speed” with a short
description of a numerical language with JIT compilation and a
bioinformatics ecosystem. Ease and speed are not universal properties.
Describe Perl as something readers still encounter in maintained and
older tools; “the book uses R/Python for new analysis scripts” is more
helpful than a universal instruction never to start Perl work.

Keep the series' R/Python division as a **teaching convention**, not a
claim that each field has one required language. The existing Seurat
and Scanpy examples already make that distinction well. Do not put
Scanpy directly downstream of the book's bulk RNA-seq count example:
if retained in the figure, the single-cell branch needs a clearly
different, labeled input. Alternatively, leave single-cell in the task
table and keep the pipeline figure focused on the running bulk example.

## Missing distinctions worth adding, without adding sections

Most apparent gaps are better resolved with a sentence or small example
inside an existing section than with another topic list.

### Command-line tool, library/package, and runtime

This is the most useful missing distinction. Introduce it when R and
Python packages first appear: `seqkit` is invoked from Bash;
`gzip` is a Python standard-library module; DESeq2 is used through R;
the R/Python runtime executes the analysis script. A package can also
provide command-line commands. These are interfaces and dependencies,
not competing categories of language.

One sentence connects it to practice: **Bash can launch a Python tool,
and a Python script can invoke a compiled tool; the caller's language
does not change the called program's requirements.** This makes
Chapter 8's glue role and Chapter 26's pipelines easier to understand.
No subprocess API or foreign-function interface lesson is needed.

### Required interpreter/runtime versions

The plan discusses missing interpreters but underplays incompatible
versions. Tell readers to check a tool's documented R/Python/Java
requirements rather than assuming any installed runtime suffices.
Name `java -version`, `pixi run python --version`, and
`pixi run Rscript --version` as recognition checks, not three new
installation exercises. Chapter 23 owns resolving the requirements.

### Package source versus installer

Keep the package-source table, but explicitly distinguish CRAN,
Bioconductor, PyPI, and Conda **channels** from Pixi, the installer used
here. Some distributions contain native code and some are platform
independent; a Python package is not automatically pure Python.
Avoid implying that every upstream package/version is available in
every channel on every platform. Then stop: Chapters 12–13 and 23
already own package installation and environment conflicts.

## Teaching sequence and scope

### Keep the order; make the main path smaller

The current inspection → platform → Bash → R/Python → tool internals
→ build sequence has a learning rationale. Keep it. Moving the build
ahead of language choice would make new compiler details a barrier to
the chapter's central decision; a language-history opening would be
less concrete than the existing launcher check.

The current minimum route, however, skips section 3 while the outcome
requires platform understanding. Either include its short core or
remove platform classification from the minimum-route assessment.
Recommended treatment:

| Existing section | Recommended treatment | Learning purpose |
|:-----------------|:----------------------|:-----------------|
| 1 | Brief orientation: you drive tools and write small analysis scripts. | Gives the observations a question to answer. |
| 2 | Inspect `seqkit`, `R`, `python`, and the familiar Bash script; distinguish launcher from implementation. | Makes the language/runtime layers visible. |
| 3 | Keep OS/CPU mapping and one Mac-to-cluster failure in the main path; leave the full error table as reference. | Explains the Chapter 9 reinstall rule. |
| 4–5 | Reuse Chapter 8's glue; compare the one task in three languages; choose by packages and collaborators. | Prepares readers to start R/Python rather than memorize a ranking. |
| 6 | Use a compact representative tool table and one Java memory example. | Shows the practical consequences of dependencies and interfaces. |
| 7 | Keep the source/build explanation and captured tiny build; make running/rebuilding it optional. | Meets “building briefly” without a compiler setup becoming compulsory. |
| 8 | Short recognition box for Perl and Julia; SQL, Groovy/Nextflow, and Fortran as forward links/asides. | Covers the agreed landscape without extra language tutorials. |
| 9 | One reference card and the route into Chapters 12–13. | Gives a usable stopping point. |

The guessing table in section 6 should be a reveal/curiosity prompt,
not an assessment: beginners have little basis to infer a tool's source
language from its name. Assess the **consequence after revealing the
answer**, such as whether the compiler is needed to run a packaged tool.

### Align the outcome with the check

Suggested replacement outcome:

> Readers can inspect the launcher of a familiar command, distinguish
> it from the runtime and implementation behind it, explain why the
> environment is installed separately on each platform, choose R or
> Python for a task using packages and collaborators, and recognize
> when using a packaged tool differs from building its source.

Keep the four-file inspection, but have the notebook record **launcher
kind, interpreter/runtime if known, and OS/CPU information if shown**.
“Not established by this command” is a valid answer. Add two short
transfer questions: “Your lab uses DESeq2; which chapter do you start
with?” and “You have source plus a Makefile but need a routine packaged
tool; what installation route do you check first?” These check goals
that `file` alone cannot assess.

Use `pixi run …` for resolving installed commands, as the plan already
does, and inspect only a known text file with `head`. `2to3` is
available in the locked Python 3.12 environment, so the current example
is not broken, but it is an avoidable maintenance dependency: it was
removed in [Python 3.13](https://docs.python.org/3.13/whatsnew/3.13.html#to3).
Prefer an existing relevant text entry point if available, or omit
this second shebang example; Chapter 8's script and the R launcher
already teach the distinction. Drop the binary-byte `od` curiosity
from the main path.

### Reduce repetition in the visuals

Keep `fig-script-vs-binary`, renamed or captioned to describe **launch
and execution routes**, with the corrected runtime model. Keep
`fig-language-layers` and the stepped build figure: they answer
different questions. Use one compact installation-route table instead
of a ladder SVG that repeats effort, maintenance, platform, and chapter
information already better suited to table columns.

Combine `tbl-tool-languages` and `tbl-language-consequences` into one
small representative table. The full thirteen-tool list and a second
family table repeat information while encouraging memorization. Keep
the language reference card at the end and the R/Python **task** table;
they have separate retrieval purposes. Merge the Bash switching signs
into the glue discussion rather than giving every heuristic a table.
In particular, “past a page” is a warning to reassess complexity, not
a threshold that makes a Bash script inappropriate.

## Recommendations on the open questions

1. **Hands-on build:** retain the tiny worked example with captured
   output and an optional run/rebuild route. It is useful, but a fresh
   compiler/SDK prerequisite should not block an overview chapter.
2. **Environment additions:** none for the main route. Keep Java and
   Julia recognition-only, remove system Perl from required commands,
   and verify the locked compiler setup before offering the optional
   build. If the build later becomes required, declare and support
   its prerequisites explicitly.
3. **Perl tab:** drop it from the counting tabset; keep a short,
   annotated recognition example in section 8. Running a second
   ten-line script in another new language adds little here.
4. **Tool choices:** keep tools already encountered or promised in the
   series, with sourmash's Python/Rust combination as the Rust example.
   No new tool installation is needed to discuss its implementation.
5. **Reader files:** reuse the eventual pinned download convention
   chosen for Chapter 10. Resolve it before publishing runnable build
   instructions; there is no learning benefit in another download
   mechanism.

Keep further reading to 3–6 annotated entries, prioritizing practical
R/Bioconductor, Python, and package-distribution material over language
history and advocacy. The current papers are **candidates**, not
verified references; complete the required scite/DOI workflow only for
the selected final list. No bibliography additions are needed for this
review.

## Verification and remaining limits

Local checks used the existing Intel Mac reader environment without
changing it. I confirmed the planned native `seqkit`/Python/`Rscript`
and shell-script `R` classifications, inspected `R` and `2to3`
shebangs, reran all four supplied language counters, and compared them
with SeqKit's 50000-record result. A disposable `/private/tmp/` example
confirmed that Bash can run executable text without a shebang; a
five-line toy input demonstrated the Python counter's silent integer
division. I also inspected the checked-in manifest/lockfile and the
installed prefix's missing `zlib.h` without assuming that absence
predicts a compiler failure.

Documentation checks used official language, packaging, build-system,
and tool sources linked beside the relevant findings. The C source is
not supplied in the current plan, so its claimed byte size, behavior,
and portability were not independently reproduced. No new cluster
connections, source clones, environment solves, deliberate OOM jobs,
or Java/Julia installations were needed.

Before drafting, narrow the capture list to the finished reader
examples: native-format output on supported platforms, a fresh optional
build including macOS prerequisites, and exact paths/downloads. Cluster
`uname`/Perl checks on every named site are not needed to establish the
core lesson. Retain real site captures where a site-specific claim is
actually made. Do not make a manufactured glibc failure, a live Java
OOM, or an unused Julia one-liner a prerequisite for completing this
overview.
