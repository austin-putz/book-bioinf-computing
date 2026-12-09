# Chapter 11 — Codex review

Reviewed 2026-12-08  
Chapter reviewed — [The language landscape](../chapters/11-language-landscape.qmd)  
Revision `eba21a4`. Chapter SHA-256:
`808cdffe3093c6128b86bec1de905a0d748d67aea025c93b8ac51322b48a3908`.

The opening command inspection, the three-language read count, and the
optional local C build work on the tested Intel Mac. The main fixes are
to complete the cluster half of the build exercise, clarify what the
line-count examples check, and correct the runtime and package guidance.
The chapter works as an overview. Keep the `R` launcher reveal, the
observed Mach-O failure on Linux, and the use of the same input for
AWK, R, Python, and C. Those examples give the reader a reason to care
about the distinctions in the tables. This review covers the written
chapter and its current dependencies. The earlier review of the outline
is in [plans](../plans/chapter_11_codex_review.md).

## Findings

### 1. The optional cluster rebuild is missing its source-transfer step

**Medium priority.** Chapter 11 lines 65–69, 765–782, 917–920, and
1107–1120. Chapter 9 lines 1457–1462 and 1593–1614.

The reader makes `ch11/` on the laptop and is then told to rebuild on
the cluster with `pixi run make`. The book's normal project transfer
excludes `/ch[0-9][0-9]/`, and the catch-up setup creates no Chapter 11
practice files. A reader who follows the preceding transfer instructions
has no `Makefile` there. Copying the whole practice folder introduces a
second problem. It can bring over the Mach-O output with a newer
timestamp than its source. Make compares timestamps and can consider
that target current on Linux. The chapter's opening location guidance
also says everything works on the login node, while its build tip
directs cluster builds to an interactive compute session.

**Suggested correction.** In Exercise 2, have readers create a fresh
`ch11/` on the cluster, copy or save just `Makefile` and
`count_lines.c` there, then run the build from that directory in the
interactive session described in Chapter 10. Take care to copy the
edited C source if the expected output is 200,000 lines. Compare the
two `file` outputs on their respective machines. Qualify the opening
location note to match. The chapter's records already show that the
same sources built successfully on Linux. [Chapter 9](../chapters/09-working-remotely.qmd)
· [Chapter 11 platform captures](../plans/chapter_11_checks.md)

### 2. The examples use two definitions of line count

**Medium priority.** Lines 401–466, 592–600, and 729–752.

The C program counts newline characters. AWK and Python count a final
nonempty line even if it lacks a newline. R's `readLines()` can also
return that final line, with an incomplete-line warning. The chapter's
claim that the C program warns when the line count is out of range is
therefore too broad. On the published, complete gzip file, this
distinction has no effect. It matters for the specific failure mode the
chapter invites students to reason about.

**Reproduction.** On a toy stream of five lines, the extracted C
program reported five newlines and exited 1 when all five lines were
terminated. With the fifth line lacking its final newline, it printed
`1` and exited 0. The chapter's five-line test in the capture plan
covers the first case.

**Suggested correction.** Keep the C listing small and state its
contract directly in the comment and prose: this demo expects
newline-terminated input and checks only whether the number of newline
characters is divisible by four. In the read-count pitfall, add that a
whole-number quotient can also come from invalid or incomplete input.
If retaining `seqkit stats` as the diagnostic example, point to the
earlier lesson about checking its diagnostics and result rows. The
Bash pipeline can also print a count for partial input when `zcat`
fails and the shell uses the last command's status. The main comparison
can stay on the known fixture. [Chapter 8](../chapters/08-shell-scripts.qmd)
· [Chapter 11 platform captures](../plans/chapter_11_checks.md)

### 3. The tool table assigns HTSlib to minimap2

**Medium priority.** Lines 625–645.

The shared `samtools`, `minimap2` row says the package brings HTSlib.
That describes SAMtools. The three locked minimap2 2.31 builds list
`libzlib` and `k8` among their dependencies, with no HTSlib
dependency. Upstream minimap2's Makefile links zlib and its own
library. This is a concrete error in a table whose purpose is to tell
readers what a specific tool needs to run.

**Suggested correction.** Give each tool its own row, or keep the
shared C row and restrict the HTSlib note to SAMtools. A separate
minimap2 row can simply say the package supplies its runtime
dependencies. [Book lockfile](../setup/pixi.lock) ·
[Minimap2 build file](https://github.com/lh3/minimap2/blob/v2.31/Makefile) ·
[SAMtools and HTSlib](https://samtools.github.io/)

### 4. The compatibility explanation still promises more than the checks establish

**Medium priority.** Lines 148–159, 218–227, and 267–331, plus the final
answer at 1058–1066.

- `ELF` identifies a file format also used outside Linux. The generic
  `file` line in the self-check establishes the object format and
  architecture. In the supplied example the package and host context
  establish that it is a Linux build.
- The table says a native file runs directly on a matching CPU, and
  the Intel Mac answer gives `seqkit` “none needed” as its runtime.
  These formulations obscure the OS loader and library dependencies
  the next section and the SeqKit row explicitly teach. “No separate
  language interpreter” is the distinction the answer is reaching for.
- `__glibc=2.28` is a virtual-package baseline for the book's locked
  Linux platform. The entry does not say that every executable needs
  exactly glibc 2.28, or that glibc is the whole system requirement.
  The same lockfile records a Linux kernel baseline and macOS
  baselines. The loader diagnostic means the selected glibc lacks a
  required symbol version. An older host is a common cause, and
  the loaded library is what matters. Avoid using “Bioconda's are”
  as a general promise for arbitrary packages.

**Suggested correction.** Qualify the short `file` table or its
caption with “for the book's examples,” and distinguish the file's
architecture from whether its loader and libraries are available.
Keep the Mach-O example and report the glibc number as one locked
baseline. [Book lockfile](../setup/pixi.lock) ·
[Pixi manifest reference](https://pixi.prefix.dev/latest/reference/pixi_manifest/) ·
[PEP 513 compatibility rationale](https://peps.python.org/pep-0513/)

### 5. The Java section should tie the memory fix to the observed failure

**Medium priority.** Lines 665–714.

The heap versus whole-job distinction is worth keeping. The remedies
are too unconditional. A Java heap error can warrant a larger heap
when the workload needs more space, but a job may already have
headroom for that increase, and raising the cap will not necessarily
fix a leak or an oversized workload. Lowering `-Xmx` after a
whole-job OOM is useful only if the tool still fits in the smaller
heap. Whole-job enforcement and the accounting result depend on the
site's Slurm configuration, so use `OUT_OF_MEMORY` as a diagnostic
readers may see. The opening runtime guidance also groups two Java
tools without showing whether their own wrappers forward JVM flags
the same way. The syntax shown is specifically GATK's.

**Suggested correction.** Ask readers to check the tool's error and the
job's state first. For a heap error, consider a higher cap and check
whether `--mem` still leaves enough space outside the heap. For a
job-limit error, consider a larger allocation or a smaller memory
footprint. Keep 6 and 8 as illustrative values and state explicitly
in the answer that the difference may be insufficient. [Java launcher
manual](https://docs.oracle.com/en/java/javase/21/docs/specs/man/java.html)
· [GATK launcher example](https://github.com/broadinstitute/gatk) ·
[Chapter 10](../chapters/10-hpc-slurm.qmd)

### 6. The final check changes the task and leaves two goals untested

**Medium priority.** Lines 8–22, 161–170, and 1041–1080.

The chapter opens with three questions about a command: which file was
selected, what kind of file it is, and what the tool is written in.
The final check instead asks for kind, runtime, and OS/CPU, then offers
original language as an example answer to a field it did not ask for.
It also asks readers to identify `R`'s interpreter without repeating
the earlier command that actually reads `R`'s first line. The checklist
practices classification and the two decision questions cover field and
install-route choice. The learner can finish it without explaining the
Mac-to-Linux failure or applying the Java memory distinction. Both
ideas already have self-checks earlier in the chapter.

**Suggested correction.** Ask for one row per command with the
resolved path, file type, and runtime or platform evidence. Reuse the
earlier `head` command for the `R` launcher. Ask once where the
reader would verify a source language and include the expected answer.
Either link the existing portability and Java self-checks from the
final check or use them as two quick transfer questions. Preserve the
overview label and the optional status of the build.

## Teaching and presentation improvements

- **Explain the compiler step without overpromising Make's behavior.**
  At lines 791–800 and in the final animation step, say that this rule
  rebuilds if its target is missing or `count_lines.c` is newer.
  Touching the file demonstrates timestamp comparison. Changing only
  the compiler, flags, or Makefile does not make this particular rule
  automatically rebuild. This would also support the cluster exercise.
  At lines 862–889, scope the configure-time prefix guidance to
  Autotools and reconcile the zlib note with the lockfile. The default
  environment has `libzlib`, while the optional `tools` environment
  also locks `zlib`. Name the default environment when explaining the
  missing header. [Build figure](../figures/build-steps.svg) ·
  [Book lockfile](../setup/pixi.lock)
- **Keep the R/Python table descriptive.** At lines 493–507, change
  “most-used” to “common examples” unless the chapter adds a usage
  source. Replace the bulk differential-expression row's “mostly
  called from R” with “PyDESeq2, a Python reimplementation” and keep
  the book's choice of R explicit. The Java and Python tool rows
  already model the idea that team practice and a package's
  requirements matter. [PyDESeq2 project page](https://pypi.org/project/pydeseq2/)
- **Give alignment its own name in the pipeline figure.** The
  quantification box at lines 555–573 and its SVG put STAR and Salmon
  under one heading. The prose later calls STAR an aligner. Rename the
  box “alignment and quantification,” and describe the named tools as
  examples from a supported route. Also distinguish the chapter's
  per-file read totals from the gene-by-sample counts in that figure.
  [Pipeline figure](../figures/language-layers.svg) ·
  [nf-core/rnaseq pipeline steps](https://github.com/nf-core/rnaseq#pipeline-summary)
- **Limit the performance claim to what the example shows.** At lines
  540–552, element-by-element interpreted loops are one common cost.
  Data movement, allocations, and I/O can dominate even with compiled
  library calls. In this chapter the clean contrast is that the R
  command keeps the full file in memory and the other two stream it.
  Revise the matching registry probe to ask why a built-in column
  operation can avoid interpreter overhead. The current “fast or slow”
  answer depends on hardware, representation, and the workload.
  [Misconception registry](../misconceptions.yml)
- **Tighten the runtime examples.** At lines 205–215, describe CPython
  as compiling to bytecode and normally caching imported modules.
  Directly running a script does not write its cache as described.
  At lines 436–437, scope the float explanation to division of the two
  integers in the example. For the Perl annotation at lines 954–957,
  say `strict` rejects some common mistakes and `warnings` reports
  suspicious behavior. Ordinary warnings can continue execution.
  `$` marks the scalar variables in the example. [Python tutorial on
  compiled modules](https://docs.python.org/3/tutorial/modules.html#compiled-python-files)
  · [Perl warnings](https://perldoc.perl.org/warnings) ·
  [Perl data types](https://perldoc.perl.org/perldata)
- **Make the prerequisites and promise of the overview precise.**
  At lines 34–36 and 375–382, identify the read-count script as the
  Chapter 8 script updated in Chapter 10, and name `src/run_all.sh`
  if readers are expected to open it. Keep the optional `ch11/`
  build artifacts in practice. The final notebook instruction is a
  reader note, so it need not generate catch-up state. At line 866,
  remove the repeated “install page.” [Chapter 10](../chapters/10-hpc-slurm.qmd)
  · [Setup conventions](../setup/README.md)

## Verification performed

- Replayed the inspection and data commands in a disposable working
  directory on Intel macOS 15.7.9. Pixi 0.84.2 activated the existing
  locked reader environment in place via its manifest. Its manifest
  and lockfile matched the repository copies. It reported Python
  3.12.16, R 4.4.3, and SeqKit 2.14.0. `file` and the launcher
  inspection matched the presented Mac output. The R sample-sheet
  smoke check found four rows.
- Verified the FASTQ SHA-256 against the data registry. AWK and R
  printed 50,000, Python printed `50000.0`, and SeqKit reported
  `num_seqs=50000`, `sum_len=5050000`, and 101 bases per read.
  The read-count script in the Chapter 10 snapshot had the shebang
  shown in the chapter. A toy three-header FASTA printed
  `3 records` with the chapter's Perl listing. [Data registry](../data/README.md)
- Replayed the optional C build with the chapter's listings and the
  environment compiler. The output was a Mach-O x86-64 executable
  linked to the system `libSystem`. Checked the untouched second
  build, the source-edit rebuild, and both line-ending cases.
- `make check` passed in a disposable copy. Chapter 11's setup
  callout targets 11, setup's `LAST_KNOWN` is 12, and CI includes the
  Chapter 12 smoke test. No Chapter 11 snapshot is called for because
  the chapter adds no mandatory project files. [Catch-up test](../tests/catchup/ch12.sh)
  · [CI matrix](../.github/workflows/catchup.yml)
- Checked all 11 Bash fences with `bash -n`, including the
  intentionally incomplete GATK command template for syntax only.
  Found source targets for all 55 distinct chapter, table, and figure
  cross-references, and bibliography entries for all five citation
  keys. All three SVG files parsed and had accessible titles. The
  disposable Quarto render produced 43 HTML pages. Chapter 11's HTML
  contains the three language tabs, the stepped figure markup, and
  no unresolved chapter, table, or figure reference markers.

## Verification limits

The independent fresh-home catch-up attempt stopped during the locked
Pixi install because package-host DNS resolution failed. The smoke
commands above used the existing locked environment, and the chapter's
drafting notes record the author's successful end-to-end catch-up run.
I used the author's platform captures for Nova, Ceres, WSL, and Apple
silicon. I did not rerun those sessions or test a Mac without the
developer tools. I checked the generated HTML and SVG sources without
testing browser interaction, mobile layout, or dark mode.
The chapter source hash matched at the end of the review.
