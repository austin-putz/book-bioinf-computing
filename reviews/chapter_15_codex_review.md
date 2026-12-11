# Chapter 15 — Codex review

Reviewed [Chapter 15, Sequence formats: FASTA and FASTQ](../chapters/15-fasta-fastq.qmd) on 2026-12-10.

Working-tree draft based on `88b8d17`. Chapter SHA-256
`4fbd9618d3f35462e66b5edad357e9b150c14f7e8c9fafcd11c309930dc9f81e`.

Keep the two sittings. Finding base 121 by hand makes the index useful before the chapter defines it, and the stale-index example shows why correct-looking output deserves a check. The five-base quality example makes the two averages easy to explain. The highest-priority revisions are in the capstone, where malformed inputs can receive a passing result, and in the manual reference install, where an incomplete installation can survive a rerun. [Earlier plan review](../plans/chapter_15_codex_review.md)

## Findings

### 1. The FASTQ check can lose an invalid quality byte before examining it

**High priority.** Chapter lines 1526–1544, 1573–1578, and 1624–1627.

With otherwise well-formed gzipped toy records, SeqKit 2.14.0 accepted an embedded tab in a four-byte quality string. The script returned status 0 with `structure ok`: `cut -f 3` took the portion before the embedded tab and hid the offending byte. With an embedded NUL, GNU grep's binary handling allowed the byte through the check, and Bash warned that it discarded the NUL when reading the minimum quality character. A space and an embedded carriage return did fail. The chapter promises validation of every quality byte, so a test that catches the printed space fixture is insufficient.

**Suggested correction.** Validate the quality bytes before projecting them through a tab-delimited representation. If the bytes come from SeqKit's TSV output, preserve the full remainder after the two field separators and examine it in byte mode, with an explicit failure on read errors. A parser that keeps quality fields intact is another route. Keep the chapter's stated limits for the checks the script actually performs, and test tab and NUL along with the existing space case. [Supplied checker](../setup/snapshots/ch15/src/07_check_fastq.sh) · [SeqKit tabular output](https://bioinf.shenwei.me/seqkit/usage/#fx2tab-tab2fx) · [GNU grep binary handling](https://www.gnu.org/software/grep/manual/html_node/File-and-Directory-Selection.html)

### 2. Validate the two TSVs before interpreting runs and counts

**High priority.** Chapter lines 1596–1612, 1646–1655, and 1750–1764.

A valid run followed by a final row without a newline passed with the summary `1 run (2 files): all passed`. The final row specified a missing FASTQ but neither Bash loop examined it. An extra leading empty field before an otherwise valid row also passed because Bash's tab IFS collapses whitespace separators. In the count table, a present row with a blank count became `pending`. A duplicate path with a valid first count and a blank second count became `match` because command substitution stripped the trailing newlines. Both outcomes contradict the table contract taught here and in Chapter 14.

**Suggested correction.** Use one tab-aware pass to validate the run table and preserve exact fields, including the final record. Check that every data row has four fields and that required values are present. For reconciliation, count rows by path independently of the value in the count field. Treat zero matches as pending, more than one as a duplicate, and a single blank or malformed count as an input error. Include the path in the diagnostic. Add these cases to the checker tests so a missing run or a duplicate count cannot receive a passing status. [Chapter 14 TSV guidance](../chapters/14-tabular-data.qmd#sec-tabular-data-read-write) · [Supplied checker](../setup/snapshots/ch15/src/07_check_fastq.sh)

### 3. The success message can outlive a missing or misplaced report

**High priority.** Chapter lines 1610–1611, 1657–1669, 1711–1720, and 1788–1819.

With an existing directory named `fastq_checks.tsv` in the output directory, `mv` placed the temporary file inside that directory. The checksum command reported `Is a directory`, but the surrounding `echo` succeeded and the checker exited 0. The shared temporary filename also lets two checks aimed at the same output directory overwrite each other's intermediate rows. The interactive example runs `cat` even if the check fails, so a table left by a previous invocation can look current. Conversely, a run-level failure normally publishes a complete diagnostic table before returning 1, while an early table error leaves the existing report alone. The distinction matters for a reader trying to interpret the file.

**Suggested correction.** Use a unique temporary file in the destination directory, publish to the exact target, and check publication and checksum status before printing a success summary. State which outcomes publish a diagnostic table. For the first example, gate the report inspection on a successful check. Add an output-path failure test and show where the breakage exercise's diagnostic output goes. If using the suggested one-run-per-array-task workflow, give each task its own output directory. [GNU mv](https://www.gnu.org/software/coreutils/manual/html_node/mv-invocation.html) · [Supplied checker](../setup/snapshots/ch15/src/07_check_fastq.sh)

### 4. Make the shared-reference install recover from a partial state

**High priority.** Chapter lines 501–559 and 1942–1952. Catch-up lines 631–671.

The manual install checks only for `genome.fa` before skipping the copy. If the FASTA exists but the index is absent and the manifest still has the original two entries, the block prints `already installed: nothing to do` and both listed files pass checksums. The prose tells readers to count the four expected lines. The commands themselves leave the next step with no index. A failed copy or manifest append can produce that state. Catch-up has a repair branch for missing or stale indexes, but its conflicting-reference branch records a kept file and skips indexing. The existing conflicting-reference test checks that the user's file survives and leaves the readiness status unasserted.

**Suggested correction.** Prepare the FASTA, index, and complete four-entry manifest together. Verify all three before accepting the existing state or installing anything. Recover an index for the verified book FASTA, report a conflicting reference, and restore read-only permissions on failure as well as success. Use one procedure for manual and catch-up readers where practical. Make the catch-up readiness message and status reflect whether Chapter 16's required reference is available. Qualify the group-storage claim to match the setgid/ownership conditions tested on the clusters. [Catch-up install](../setup/bioinf-computing-setup.sh) · [Existing-state tests](../tests/catchup/states.sh) · [Author's cluster checks](../plans/chapter_15_checks.md)

### 5. Distinguish sequence identity from reference compatibility

**Medium priority.** Chapter lines 670–781, 1873–1876, and 1898–1902.

The table correctly calls a recorded accession provenance. Several other passages say that it confirms identity. An accession and version say which reference was intended. Checking the actual bases against a trusted digest for a named contig verifies the content represented by that digest. Neither step by itself establishes what reference an unprovenanced BED or GTF was built against. The default `seqkit sum` is a digest for a file's sequences and ignores IDs. I swapped the sequences under two equal-length labels and obtained the same digest from both FASTAs, though a query by name would retrieve different bases. The chapter's one-contig toy still demonstrates the consequence of a single changed base.

**Suggested correction.** Keep the toy and label its digest as a file-level comparison. For compatibility, compare annotation provenance, contig names and lengths, and, when available, a per-contig digest keyed by name. Use `@SQ M5` for the SAM example and explain that an alias changes the name only. Update the misconception answer, summary, and command table to use the same distinctions. Link the chromosome-name table to the Ensembl assembly record it names. [SeqKit sum](https://bioinf.shenwei.me/seqkit/usage/#sum) · [SAM specification](https://samtools.github.io/hts-specs/SAMv1.pdf) · [Ensembl yeast assembly](https://www.ensembl.org/Saccharomyces_cerevisiae/Info/Annotation)

### 6. Teach what the mate checks establish

**Medium priority.** Chapter lines 1330–1358, 1384–1427, 1542–1544, and 1602–1605.

Ordered ID comparison finds out-of-step records in this fixture. A hash of compressed bytes detects a byte-identical copy, but two gzip streams can contain the same records and have different headers. The checker gave `all passed` when both inputs contained identical decompressed records compressed with different gzip timestamps. Sorting or filtering one mate can also leave IDs aligned by chance on duplicate IDs, so the check depends on the identifier convention. The optional suffix example prints the counts of invalid IDs but runs `cmp` regardless. Its process substitutions also hide parser exit statuses. These are worth addressing in a chapter whose capstone teaches readers to check command status before trusting output.

**Suggested correction.** Scope the claim to the book's mate convention and describe what the compressed checksum measures. If detecting identical records after recompression is part of the intended check, compare a digest of the decompressed records. Distinguish mate label checks from the ordered-ID check. In the optional example, save each ID list only after a successful parser run, then require the expected suffixes before comparing normalized IDs. Explain that interleaved input alternates within one file and that “single-end” describes how fragments were read. A pipeline can consume one mate of originally paired data in single-end mode, as the upstream sample sheet does. [SeqKit paired-read processing](https://bioinf.shenwei.me/seqkit/usage/#pair) · [Book dataset provenance](../data/README.md)

### 7. Complete the historical encoding ranges and handle the calculator's accepted input

**Medium priority.** Chapter lines 1057–1088, 1160–1223, 1640–1645, and 1880–1882.

The encoding table gives lower bounds only, but its wording treats all bytes at or above 64 as possible in all three variants. Cock et al. list ranges of 33–126, 59–104, and 64–104 for Sanger, Solexa, and Illumina 1.3+ FASTQ, respectively. For example, a string containing `~` fits the stated Sanger range and exceeds both historical upper bounds. The script's comment also says Phred+64 can fit from `;` (59), where only Solexa+64 overlaps with Phred+33. Separately, the calculator accepts Q0–93 but fixes its plot to a Q0–50 axis. A `~` gives a negative SVG rectangle height and puts the mean line below the plotted range.

**Suggested correction.** Show the full ranges or state the assumptions behind the minimum-byte table. Have the note consider both observed limits, or label it as a minimum-only observation. Keep encoding provenance as a separate step. Set the calculator's plotted range to include the observed scores and mean for all accepted characters. Preserve the default toy and its static fallback. [FASTQ variants and score ranges](https://doi.org/10.1093/nar/gkp1137) · [Chapter calculator](../chapters/15-fasta-fastq.qmd#fig-quality-calculator)

## Teaching and presentation improvements

- **Keep the shell path self-contained.** The chapter labels both language paths optional, then requires every reader to enable a workspace-wide pixi setting and reinstall an R data package. Put the manual step on the R path or explain beside the prerequisites that the project requires the setting for later chapters. Give readers with a working Biostrings installation a quick load check before reinstalling. The current command suppresses all diagnostics when the library cannot load, which makes the most important setup failure hard to diagnose. [Chapter 2 setup](../chapters/02-book-setup.qmd) · [Pixi configuration](https://pixi.prefix.dev/latest/reference/pixi_configuration/#run-post-link-scripts)
- **Tighten two explanations of measurements.** At lines 1018–1021 and 1042–1055, ten extra Phred points mean one tenth the estimated error probability. The equal marginal totals for `N` and `#` do not establish that they occupy the same positions, although the capture script explicitly confirms the correspondence. Describe the position-by-position check beside the table. In the averages section, both calculations weight bases equally in their respective units. The low score matters more in the probability average because the conversion is nonlinear. [Capture script](../scripts/ch15_values.sh)
- **Make the code and exercises agree with their checks.** At lines 376–380 the five index columns include a name and four numeric values. In the first Check your understanding, accept the documented `pending` state and ask readers how to reconcile it. `printf` can show a character code, while the error probability comes from the formula. In Exercise 3, the code checks sequence-name membership and the upper end coordinate. If the exercise claims full interval validation, also check that the BED start is nonnegative and the interval has the required ordering. In Exercise 5, pair each toy with a second toy if the exercise asks about mate correctness as well as structural errors. [Chapter exercises](../chapters/15-fasta-fastq.qmd#sec-fasta-fastq-exercises)
- **Pin the documented observations and apply the chapter style.** Specify SeqKit 2.14.0 alongside the parser exit-status comparison, including the table's broad claim that the exit status of `seqkit stats` catches nothing. Show an index-only `samtools faidx` rebuild so readers do not mistake a query for a rebuild. In the misconception on opening files, use the uncompressed scale of a reference and omit the literal “on one screen” claim. Add the theme's `**Reality.**` lead-in to the misconception callouts and link directly to the Illumina header documentation named in the table caption. [Samtools faidx](https://www.htslib.org/doc/samtools-faidx.html) · [Illumina FASTQ header fields](https://help.basespace.illumina.com/files-used-by-basespace/fastq-files) · [Theme style guide](../../book-bioinf-theme/STYLE-GUIDE.md)

## Verification performed

- Ran `make check` on the working-tree draft. It passed 13 download checks, 38 snapshot checks over 37 files, and the 48-tool registry and 13 generated tables.
- Ran `tests/catchup/run.sh 16` in a fresh temporary macOS home. It installed the locked project environment, built the four-run project and indexed reference, ran the Chapter 15 checker and region query, and passed the second setup run's file-integrity check.
- Replayed the shell capture against locally available, checksum-verified inputs using the locked SeqKit 2.14.0 binary. Confirmed the FASTA and index hashes, the stale-index result and repair, both methods for retrieving `ACCCTCCATT`, the missing GTF name, the quality alphabet and both means, and all four ordered mate ID lists. The checker reproduced MD5 `7988d9fba65f0ec84fc7320aaecb1a96` on the four-run report and the expected one-run, stale-count, and absent-count summaries. Replayed the printed breakage block separately. All four cases returned 1. The additional checker and partial-reference cases above ran on scratch copies.
- Ran both capture scripts with the fresh catch-up environment. R and Python agreed on the FASTA region, the missing GTF name, and both quality averages. Biostrings rejected the wrapped FASTQ with the printed diagnostic and Biopython read both records.
- Checked that the annotated checker listing matches the supplied snapshot. All 33 Bash, six R, and six Python listings parsed. All eight SVGs parsed with accessible titles. Rendered all 43 book pages from a scratch copy of the draft and resolved all 103 cross-reference links on the Chapter 15 page. Ran the calculator cell's JavaScript against the default and edited strings, empty input, a space, and Q93.

## Verification limits

I used the author's notes for cluster permissions and Linux transcript details. I inspected the rendered HTML and ran the calculator logic directly in JavaScript. I did not check the interactive controls in a browser.
