# Chapter 13 — Codex review

Reviewed 2026-12-09  
Chapter reviewed — [Python essentials](../chapters/13-python-essentials.qmd)  
Revision `ca35ea1`. Chapter SHA-256  
`23129bc46dc597135684ab1492cef3045cd7bc545fb830eae545716ccae7ec67`

The main lesson works as a progression from inspecting an interpreter to running a saved script on real data. The revisions that matter most are to keep the quick test from replacing full results, explain which file state determines the pandas examples, and correct two interpretations of the fixture. Keep the comparison with the shell's GTF counts and the distinction between SeqKit's quality statistic and the arithmetic mean of the Phred scores. Those checks teach readers how to verify a result and how to explain a disagreement. [Earlier plan review](../plans/chapter_13_codex_review.md)

## Findings

### 1. The quick run can replace full results, and its instructions switch inputs without saying so

**Medium priority.** Lines 1616–1658, 1684–1685, and 1725–1744.

Following the instructions in order leaves `INPUT` on read 2 when the reader changes `MAX_READS` to 1,000. The example output shows read 1. Replaying the instructions produced a 1,001-line read-2 TSV, including the header, at the path that held the 50,001-line result. The limit also leaves the output names unchanged, so the next run replaces the full TSV and PNG for whichever input is selected. The printed note distinguishes the results in the terminal, but the saved files carry no such distinction. A reader opening them later can mistake a thousand rows for the full run. The loop also fetches and parses one more record before checking that it has enough rows. A malformed next record can therefore stop a quick run even when the requested records were already read. A toy file with one valid record and a truncated second record failed with `MAX_READS = 1`.

**Suggested correction.** State which mate to use for the quick run and send its outputs to a separate folder or append the limit to their names. If `MAX_READS` is meant to cap records consumed, apply it to the iterator before the loop body, for example with `itertools.islice` when a limit is set. Use the actual row count in the message for a file shorter than the requested limit. Keep the final fresh run with the default settings. [Supplied script](../setup/snapshots/ch13/src/05_read_quality.py)

### 2. Eight FASTQ files do not guarantee eight rows in the saved table

**Medium priority.** Lines 38–45, 1003–1049, and 1063–1084.

The first pandas example reads a saved Chapter 8 output. An existing reader can use catch-up to add the six files from Chapter 10 and still have an older two-row `results/read_counts.tsv`. The setup script skips regenerating the earlier results whenever both expected output files exist. The chapter promises eight rows after catch-up and gives both file states in the introduction, but the subsequent indexing and filtering transcript only shows the two-row case. With an eight-row table, the column and selection displays have more rows. Also, the result of filtering by a minimum read count depends on the values in the saved table.

**Suggested correction.** Explain that `.shape` describes the saved table and ask readers to compare its `file` column with the FASTQs in `data/raw/`. Point to the Chapter 10 rerun from the project folder if they intend to summarize all eight files. Label the displayed indexing transcript as the two-file example and tell readers with eight rows what to compare, such as the selected columns and the first record. This respects catch-up's existing behavior of preserving reader results. [Setup script](../setup/bioinf-computing-setup.sh) · [Chapter 10 local data step](../chapters/10-hpc-slurm.qmd)

### 3. Repeated fixture labels do not establish repeated sequencing of one biological sample

**Medium priority.** Lines 1095–1126 and 2089–2100.

The text says the labels repeat because “those samples were sequenced in two runs.” Chapter 3 traces the seven accession rows to seven different biological samples. The upstream test sheet groups some of them under the same fixture label and omits the mate file for three runs, even though the archive describes them as paired-end. This exercise is an opportunity to reinforce why the book keys its metadata on run accessions.

**Suggested correction.** Describe the two repeated names as labels reused by the test fixture. Describe the three missing values as rows the fixture treats as single-end. In Exercise 2, call the exported rows “runs listed with both mates in the fixture.” The counts and the pandas code can stay. [Chapter 3 provenance](../chapters/03-organizing-projects.qmd#sec-organizing-projects-metadata) · [Data registry](../data/README.md)

### 4. Equal read length supports the quality average, with a different weighting rule for GC

**Medium priority.** Lines 1442–1466 and 1706–1711.

All 50,000 reads have 101 quality scores, so the mean of their per-read score averages equals the arithmetic mean over individual scores. The GC calculation excludes `N` from each read's denominator. I counted 280 non-ACGT bases across 63 reads in the read-1 fixture. Its per-read GC calculation therefore averages fractions with different denominators even though the raw reads all have the same length. The mean of the read fractions was 40.2517259%, and the pooled fraction over called bases was 40.2515783%. Both round to the displayed 40.25%. This is a distinction in what the statistic measures, and the chapter's use of a cross-check makes it worth stating.

**Suggested correction.** Attach the equal-length explanation to mean Phred quality. Define the GC result as an equal-weight mean of per-read fractions. A pooled GC calculation instead divides the total number of G and C calls by the total number of included bases. Scope the agreement with SeqKit to this fixture. Biopython's default also has rules for letters such as `S` and `W`, so the A/C/G/T formula is a description of the example's alphabet. [Biopython GC documentation](https://biopython.org/docs/latest/api/Bio.SeqUtils.html#Bio.SeqUtils.gc_fraction) · [SeqKit fx2tab documentation](https://bioinf.shenwei.me/seqkit/usage/#fx2tab)

### 5. The VS Code route can overwrite settings and keep an earlier interpreter selection

**Medium priority.** Lines 254–304, 322–347, 395–398, 1715–1723, and 2071–2084.

The chapter asks readers to replace the shared `.vscode/settings.json` with a complete copy that includes R settings. This can undo unrelated settings or newer R configuration. VS Code's `python.defaultInterpreterPath` applies on first setup and changes are ignored after an interpreter has been selected for the workspace. A reload alone will not change that selection. The fallback starts from the displayed version, which can be identical for two environments. The terminal-only route also promises every step, but its Git command fails if the reader never made `.vscode/settings.json`, and Exercise 1 requires an editor run.

**Suggested correction.** Have readers merge the two Python and Jupyter keys into an existing file, and stage that file only if they made it. Keep a full settings example for a new project if it uses the same R keys as Chapter 12. Treat the actual `sys.executable` from the editor as the test. If it differs, use the existing absolute-path fallback even when the version matches. Print the editor run's working directory as well, since the examples depend on relative paths. Mark the editor portion of Exercise 1 as conditional if the terminal route remains supported. [VS Code Python settings reference](https://code.visualstudio.com/docs/python/settings-reference) · [Settings snapshot](../setup/snapshots/ch13/.vscode/settings.json)

## Teaching and presentation improvements

- **Keep the REPL examples in step with reader state.** At lines 903–915 the aliasing example appends a fifth item to `runs`. In that same session, `runs[4]` returns `"SRR6357073"`, although the later answer expects an `IndexError` on the original four-run list. Ask the question before mutating the list or explicitly reset it. Put a blank line before `print(kept)` in the REPL listing at lines 941–949 so the copyable example terminates the compound statement.
- **Scope the numeric rules to the inputs on the page.** At lines 766–772 and in the summary, `/` produces a float for the shown real built-in numbers, and `//` with two integers returns an integer rounded toward negative infinity. Bash's integer division truncates toward zero. The positive example agrees, while `-7 // 2` is `-4` in Python and Bash gives `-3`. Float operands can give a float even with `//`. [Python division specification](https://peps.python.org/pep-0238/)
- **Explain the early-closing SeqKit preview.** The command at line 1454 printed the three expected records on the locked environment. The pipeline statuses were `141 0` because `head` closed the pipe early. In a shell with `pipefail`, the preview exits nonzero. A full-output command with a separate preview preserves the producer's status. Chapter 8 has already taught readers to pay attention to this distinction. [Chapter 8](../chapters/08-shell-scripts.qmd)
- **Make the success check cover both deliverables.** The catch-up smoke test checks the console summary, TSV row count, and TSV hash, then removes the PNG without checking it exists. Check the plot was created too, and reserve the expected TSV checksum for the full default run at the end of the lesson. The prose already explains that a saved file can outlive a failed run. [Chapter 14 catch-up check](../tests/catchup/ch14.sh)
- **Make the cluster transfer and the first setup recovery explicit.** At lines 506–520, add the same missing-package recovery as Chapter 12 for learners holding an older Pixi manifest and lock. At lines 1927–1935, name the locked install on the compute side after the transfer. The Python script already creates `results/`, and the given `mkdir -p logs` handles the Slurm log directory. At lines 1950–1967, say “logical CPUs” for `os.cpu_count()` and affinity, and describe the two-thread observations as measurements of the tested libraries and job configurations. [Chapter 9 project transfer](../chapters/09-working-remotely.qmd#sec-working-remotely-move-project) · [Platform captures](../plans/chapter_13_checks.md)

## Verification performed

- Installed the committed Intel macOS lock offline in a disposable Pixi project. Confirmed Python 3.12.16, pandas 3.1.2, matplotlib 3.11.2, seaborn 0.13.2, Biopython 1.88, pysam 0.24.1, and ipykernel 7.4.0. Replayed the core pandas snippets with the two-file state, including the toy TSV write and the nullable count column. The GTF feature counts matched the saved shell counts and the shell strand check counted 64 plus-strand and 60 minus-strand transcripts.
- Ran `make check` from a clean export of `ca35ea1`. The Chapter 13 script, job file, and VS Code settings in the listings match their snapshots after stripping Quarto's code annotations. Checked all Bash fences for syntax and all five SVGs for XML parsing and titles. All 66 distinct section, table, and figure cross-references had source targets.
- Verified both FASTQ checksums against the setup manifest. The fresh default run produced 50,001 TSV lines, MD5 `9400ad7be7e0fde59c7e5bb06804b10b`, and a 900 × 600 PNG. The supplied job wrapper also ran locally with Bash and the headless plot backend. I replayed the read-2 and limited runs, reproduced all three deliberate errors, and matched 50,000 distinct read IDs to SeqKit's GC output within the rounding tolerance.
- Inspected the chapter's rendered HTML and the author's captures. Replayed the Biopython and pysam practice script and the SeqKit preview, and checked the REPL's behavior without a blank line after a compound statement.

## Verification limits

The platform-specific VS Code, JupyterLab, WSL, and Slurm behavior is based on the author's captures. I did not run a fresh network-dependent catch-up install and did not rebuild the site for this review. The chapter source matches the reviewed revision. The working-tree edits elsewhere were outside this review.
