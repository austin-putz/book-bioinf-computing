---
title: "Chapter 12 plan — Codex review"
subtitle: "Advisory review · corrections, gaps, and suggested improvements"
date: 2026-11-24
---

Reviewed [chapter_12.md](chapter_12.md) against the repository and series
instructions, [chapter outline](PLAN_CHAPTERS.md), chapter template,
shared theme style guide, relevant written chapters, Chapter 11–13 plans,
environment manifest, publishing workflow, data registry, and
`scripts/ch01_file_sizes.R`. Locations refer to the plan as reviewed on
2026-11-24. This is a separate proposal: the book, source plan, main
outline, environment, and Austin's notes are unchanged.

**Overall assessment:** keep the practical count-table example, base R
first with ggplot2, missing-value filtering, and the clean-session story.
These fit readers who need to use and adapt existing code. The main
repairs are two incorrect claims about `Rscript`, an unclear metadata
contract, and the missing worked step from a count table to its summary.
The chapter can become easier to learn without adding more subject areas:
teach that summary before asking readers to understand the finished
script, and make the report consume the script's results.

## Corrections before drafting

### 1. Correct what `Rscript` prints and when syntax errors stop execution

**Priority: high. Locations:** sections 1 and 11; exercise 1;
`tbl-r-run-modes`; `fig-r-error-anatomy` and `fig-clean-session`.

`Rscript` **does auto-print visible top-level results**. The plan's
two-line hello script prints only because it calls `cat()`, but that
does not establish that a bare expression would be silent. I ran this
file with `Rscript --vanilla`:

```r
x <- sqrt(16)
x
sqrt(16)
```

It printed `[1] 4` twice. Assignment itself is invisible. By contrast,
`source("file.R")` does not auto-print by default. Change the lesson to
“assignment stores a result; explicit `print()` and `cat()` make intended
script output clear.” Remove exercise 1's prediction that its three
answer expressions print nothing. If `source()` is used for the stale
console demonstration, explain its current-session behavior briefly.
See the official [`Rscript`](https://stat.ethz.ch/R-manual/R-devel/library/utils/html/Rscript.html)
and [`source()`](https://stat.ethz.ch/R-manual/R-devel/library/base/html/source.html)
documentation.

The statement “a parse error: nothing ran” is also wrong for the proposed
`Rscript` route. A file containing a complete `cat()` expression followed
by an incomplete expression printed the message before exiting with a
syntax error. `source()` parses the whole file first; `Rscript` can
already have executed earlier complete expressions. Make the broken
script's expected behavior specific to the way it is launched. This
matters if earlier lines create or overwrite results.

Keep “new R process” as the contrast with the console, but soften
“nothing remembered” to “does not inherit your console objects.”
`Rscript` disables workspace restoration, yet still reads startup
configuration unless told otherwise. A final check with
`pixi run Rscript --vanilla src/04_count_summary.R` is useful for this
self-contained example; routine `Rscript` and `--vanilla` are not
identical guarantees. [R startup documentation](https://stat.ethz.ch/R-manual/R-devel/library/base/html/Startup.html).

Finally, lead the error exercise with the **first useful diagnostic**,
not invariably the first `Error in` line. Its own object and syntax
failures start with `Error:`. File-reading warnings can contain the
missing pathname before the final error. `Execution halted` is a common
ending under this route, not the cause or a universal last line under
all error handlers.

### 2. Give the count columns their own clear metadata contract

**Priority: high. Locations:** outcome/check; sections 6–7 and 10;
exercise 2; Examples and data; Checks to capture 4.

The plan correctly notices repeated fixture labels and their biological
meaning. Preserve that lesson, but distinguish these two questions:

| Question | Appropriate evidence |
|:---------|:---------------------|
| Which reads and biological runs are in my project? | Existing `reads.tsv` and `samples.tsv`, with run accessions and archive metadata |
| What does each column of this supplied fixture count table represent? | Count-table metadata and the upstream fixture's run-to-label mapping |

Chapter 10 currently extends `samples.tsv` to four runs. Chapter 12 then
adds three runs **without adding their read files**, changing the scope
of that existing table. Membership becomes `TRUE`, but no new biological
validation has occurred: five columns still represent seven biological
samples grouped for testing. Do not present this as repairing a valid
analysis design.

**Recommended:** supply `data/meta/count_samples.tsv`, with one row per
fixture count-column label, clearly identified as fixture metadata. Keep
the upstream run-to-label mapping as its provenance; omit invented
biological replicate numbers for merged labels. Leave the local-run
registry intact. Readers can compare the count labels with existing
`samples.tsv` to discover the mismatch, then inspect the supplied
count-table metadata. The final script checks the latter.

If extending `samples.tsv` is retained instead, explicitly redefine its
scope as including upstream inputs whose reads are not stored locally,
and check Chapter 13's assumptions about it. Do not silently turn
`reads.tsv`/`samples.tsv` equality into an invalid downstream requirement.

In either route, `all(colnames(counts) %in% samples$sample)` only checks
membership. It does not check uniqueness, order, or biological identity.
Name the printed check accordingly. For one-row-per-count-column
metadata, also inspect duplicates and missing IDs. State that model
inputs must eventually have matching order; Chapter 14 can own the
actual alignment/join procedure. A shuffled toy metadata table is enough
to show why membership alone is insufficient.

Make the exercise repeatable. Section 7 already changes the metadata;
exercise 2 cannot later expect the original failure unless it supplies
an intentionally incomplete **scratch copy**. Also state the starting
project state: readers with Chapter 3 alone have more than the two
advertised missing labels. Supply all five count-metadata rows so the
local exercise does not depend on having completed the cluster chapter's
data expansion.

### 3. Keep the count requirement specific to the tool and input route

**Priority: high. Locations:** section 4; learning goal 3;
`counts-are-just-numbers`; the `countFile.tsv` example.

The useful distinction is **storage type versus the meaning and origin
of the values**. Keep `is.integer(c(12, 7))` returning `FALSE`, and keep
the DESeq2 error. However, avoid teaching that all count-based tools,
including edgeR, universally require integer-valued input. edgeR has
documented routes allowing fractional counts; DESeq2 also has a
documented import route for estimated counts. Phrase this as “the
ordinary DESeq2 count-matrix constructor requires nonnegative whole
counts; quantifier output needs its documented import workflow.”
[DESeq2 input guidance](https://bioconductor.org/packages/release/bioc/vignettes/DESeq2/inst/doc/DESeq2.html),
[edgeR reference manual](https://bioconductor.org/packages/release/bioc/manuals/edgeR/man/edgeR.pdf).

Do not imply that a decimal table alone contains everything tximport
needs. Trace it back to the original quantifier output and its metadata;
the Transcriptomics book teaches that route. Avoid converting arbitrary
normalized values or rounded values into apparently acceptable counts.

I downloaded the pinned `countFile.tsv` and confirmed 17 rows, two
annotation columns (`gene_id`, `gene_name`), and five numeric count
columns. Explicitly exclude **both annotation columns** before the
captured constructor call. Otherwise the example can fail on dimensions
or character data before reaching the intended integer error. With the
numeric columns and matching five-row metadata, the installed DESeq2
1.50.2 reproduced `some values in assay are not integers`.

The script's proposed `all(m == round(m))` is not a complete count-data
check: negative whole numbers pass, `Inf` can pass, and missing values
produce an unknown result. After verifying every imported count column
is numeric, form a numeric matrix and check nonempty dimensions, finite
values, nonnegativity, and whole values. Show the checks as supplied code
with readable stop messages. Do not quietly coerce a character column
with `as.integer()`: it truncates decimals and can create missing values.

Move the long DESeq2 error story after readers have actually read and
inspected a numeric table, or make it a compact later pitfall. The first
lesson on R types need not introduce a quantifier, a model constructor,
and tximport before readers have used a data frame.

### 4. Teach the summary calculation and define its outputs precisely

**Priority: high. Locations:** outcome/check; sections 5, 7, 10, and 12;
exercises 1 and 5; Plots.

The promised script calculates column totals and the number of genes
passing a threshold, but no section actually works through `colSums()`
or `rowSums()`. These are the bridge from indexing to a useful result.
Add a short worked example after selection, first on a two-gene,
two-sample table whose sums readers can check by hand, then on the real
table:

```r
min_count <- 10
totals <- colSums(counts)
genes_ge_min <- colSums(counts >= min_count)
summary_df <- data.frame(
  sample = names(totals),
  total_counts = unname(totals),
  min_count = min_count,
  genes_ge_min_count = unname(genes_ge_min)
)
```

Explain which margin is being collapsed: columns are samples, rows are
genes. Introduce `rowSums(counts) == 0` for the exercise's all-zero genes,
and `which.max()` for the largest count, or supply these expressions for
readers to adapt. Exercises should not require discovering unintroduced
functions from a blank file.

Then show writing and reading back the small result:

```r
write.table(summary_df, "results/library_sizes.tsv",
            sep = "\t", quote = FALSE, row.names = FALSE)
```

Explain these arguments here; `write.table()` defaults do not produce
the promised plain TSV without row names. Re-reading the file also
connects the later report to a concrete artifact. Retain the independent
`awk` total as a good check, but name the sample in column 2 rather than
assuming every imported file has the same order.

`genes_detected` currently means “at least 10 counts,” then changes
meaning when a setting changes. Record the threshold in the output and
use an explicit name such as `genes_ge_min_count`. Update the opening
schema and report to match if this proposal is accepted. Lowering the
threshold cannot decrease the count; promise a strict increase only
after checking that the fixture contains counts in the affected range.

Also correct the plot's units. The generating script counts paired
fragments for three fixture labels and single-end reads for two, over
the chromosome-I annotation. These sums are **gene-assigned counts in
the supplied subset**, not total sequenced reads or directly comparable
sequencing depths. Use an axis such as “Sum of gene counts (thousands)”
and a short caption explaining the mixed fixture. Keep the plot a
computing exercise without interpreting condition differences.

### 5. Make the report consume results and settle the working directory

**Priority: high. Locations:** outcome/check; section 13;
`fig-quarto-render`; Decision 4; exercise 5.

The prose calls the report a product of the script's results, but its
three chunks instead read raw tables, repeat the names check, and remake
the plot. That creates two implementations, particularly once readers
change `min_count` in the script.

Use one explicit flow:

```text
gene_counts.tsv + count metadata
    -> 04_count_summary.R
    -> library_sizes.tsv + library_sizes.png
    -> count_summary.qmd
    -> count_summary.html
```

Have the report read `results/library_sizes.tsv`, display the five-row
table with `knitr::kable()`, and include the saved PNG. State that it
must be rendered after the script. The optional distribution plot can
read the original counts for a separate illustration, but should not
reimplement the summary. This follows the existing project habit that
results can be rebuilt from saved code.

Decision 4(a) is straightforward once the reader's project actually
contains this configuration:

```yaml
project:
  type: default
  execute-dir: project

format:
  html:
    embed-resources: true
```

Supply it as the reader's `~/bioinf-computing/_quarto.yml`, clearly
distinguished from the textbook repository's book configuration. The
option belongs under `project`. I rendered a temporary project with a
report in `reports/` and confirmed that its R chunk read `data/toy.tsv`
from the project root. A relative pathname is then shared naturally
between script and report. [Quarto working-directory documentation](https://quarto.org/docs/projects/code-execution.html#working-dir).

Keep `echo` and chunk labels, but briefly distinguish a plain displayed
code fence from an executable R chunk. For this report, disable caching
and freezing so its fresh render reflects the newly written TSV. Check
that the final embedded HTML still displays the table and PNG when
copied away from the project.

## Missing essentials worth adding inside the existing lessons

These are small additions needed to read the proposed examples, not
new sections on programming or analysis.

### Explain indexing results, not just indexing syntax

**Locations:** sections 5–7; `tbl-indexing`; `fig-r-structures`.

- **R starts at 1.** Say so explicitly before `lib[2]` and `1:3`;
  contrast with Python only when Chapter 13 introduces its indexing.
- Explain `x["name"]` versus `x[["name"]]` on the sample list: the
  first retains a list, the second extracts its contents. For a data
  frame, `counts["WT_REP2"]` retains a one-column data frame;
  `counts[, "WT_REP2"]` returns a vector. Show
  `counts[, "WT_REP2", drop = FALSE]` before a matrix-shaped object
  is required downstream.
- `$` can **partially match** a unique column name as well as return
  `NULL` on a miss. I reproduced `f$WT` returning `WT_REP2`'s values
  in a one-column example. Keep the recommendation for exact column
  selection in scripts; do not describe every `$` typo as `NULL`.
- State that `read.delim(..., row.names = 1)` returns a **data frame**,
  even when the file represents a count matrix. Show `as.matrix()`
  only after checking its columns: including text makes a whole
  matrix character. A data frame's row names are labels, not another
  column, and must be deliberately restored as `gene_id` on export.
- Extend recycling by one example: `1:6 + c(10, 20)` recycles **without
  a warning**. The existing unequal-length warning alone could imply
  that R always warns. A filter should have one logical value per row.

These behaviors are described in the official
[data-frame extraction reference](https://stat.ethz.ch/R-manual/R-devel/library/base/html/Extract.data.frame.html).
Keep the data-structure visual, but call vectors “atomic vectors” where
the one-type rule is introduced; lists are also vectors in R's wider
terminology. Factors belong as a small categorical-data aside, not a
fifth dimension/type container beside matrices and lists.

### Teach package namespaces and correct the library-location explanation

**Locations:** section 8; `fig-package-routes`; `tbl-package-sources`;
`installed-means-loaded`; Decisions 1–2.

The plan uses `parallel::detectCores()`, `reprex::reprex()`, and
`Rsubread::featureCounts()` without explaining `::`. Show
`ggplot2::ggplot()` alongside `library(ggplot2); ggplot()`. A package
must be installed in an accessible library; attaching it with
`library()` is needed for its **unqualified** function names, not for
every possible use. A one-line example with `dplyr::filter()` also
explains how to resolve a function-name conflict without a lesson on
R's full search path.

`install.packages()` does not invariably write to a separate personal
library. By default it targets the first `.libPaths()` entry, and may
offer a personal library if that location is not writable. Inside a
writable Pixi R installation it can instead modify the environment's
library without updating `pixi.lock`. Existing personal libraries can
also appear on the search path. Change the figure from fixed
destinations to “destination depends on the active library paths;
manual installs are outside Pixi's dependency record.” Capture
`find.package("ggplot2")` as well as `.libPaths()` to show which copy
was actually found. [R installation reference](https://stat.ethz.ch/R-manual/R-devel/library/utils/html/install.packages.html),
[library-path reference](https://stat.ethz.ch/R-manual/R-devel/library/base/html/libPaths.html).

Keep the supported reader route concrete: update the book environment
through Pixi, restart R, then load the package. If “install a package”
remains a learning goal, include an actual small Pixi addition or the
documented manifest-update/install step; loading preinstalled ggplot2
alone does not assess it. Explain that CRAN/Bioconductor are upstream
repositories and conda-forge/Bioconda provide another packaging route.
Avoid “each Bioconductor release is tied to one R version” as a strict
one-to-one rule; teach a compatible release combination.
[Bioconductor installation guidance](https://bioconductor.org/install/).

### Give beginners the few console conventions they need immediately

**Locations:** sections 1–4 and 11.

Explain `>` as the R input prompt, `[1]` as the printed position of the
first element on that output line, and `+` as “R is waiting for the rest
of an expression,” often a missing quote or bracket. Show how to cancel
unfinished input in the chosen terminal/editor. Explain `#` comments
and quote character strings before the settings block. These belong in
the first working example, not only in the operator reference table.

Keep the floating-point example but replace “never compare decimals
with `==`” with “computed floating-point values often require a
meaningful tolerance.” Exact equality is appropriate for IDs, logicals,
and the small whole counts here. `all.equal()` compares whole objects;
it is not an elementwise near-equality filter, and its default tolerance
is not automatically the right scientific threshold. Also qualify
“whole numbers compare exactly” to integers within double precision's
exact range; Chapter 36 can explain the limit.

Replace “anything touching `NA` is unknown” with “many operations
propagate `NA`”: for example, `NA & FALSE` is `FALSE`, and `NA | TRUE`
is `TRUE`. Teach `&` and `|` as elementwise operators for filtering,
parenthesize combined comparisons, and distinguish the scalar `&&`/`||`
readers may encounter in the supplied script's `if` checks. Keep one
canonical safe filter, `!is.na(...) & ...`, in the main example; put
`which()` and `subset()` alongside it as alternatives.

## Reorganization that would improve learning

The current “minimum route” omits structures and packages but still
expects a script using tables and ggplot2. It also omits the plot and
report while the stated chapter check requires them. Replace it with a
complete route to one product: **a verified summary table, plot, and
short report produced from saved code**.

| Suggested order | Existing material | Why this position helps |
|:----------------|:------------------|:------------------------|
| 1. First console calculation and tiny script | §1 | Establish where code goes, assignment, and actual printing behavior |
| 2. Use the same R in VS Code | §2 | Keep the promised setup; retain the terminal route as a working fallback |
| 3. Objects, calls, vectors, basic types | §3–§5, compact | Introduce `c()` and vector operations before coercion and conditions depend on them |
| 4. Read and inspect the count table | §6 plus data-frame/matrix examples | Give structures a concrete purpose; check shape, names, and types immediately |
| 5. Select, filter, check labels, and calculate summaries | §7 plus the worked summary | Produce a useful answer and catch silent errors before packaging it as a script |
| 6. Load packages and save one plot | §8 then §12 | Explain dependencies before plotting; use the summary just made |
| 7. Read, run, and adapt the supplied script | §10, local part | Readers now recognize its work rather than reading 40 unfamiliar lines |
| 8. Diagnose errors and prove a fresh run works | §11 | Apply troubleshooting to code they understand |
| 9. Render the small report | §13 | Present the saved results without duplicating the analysis |
| 10. Compare styles; optional cluster route; exercises | §9, cluster part of §10, §14 | Keep recognition and scaling material from interrupting first success |

Keep lists and factors as short recognition examples beside the data
structures, with a reference table for later. Move integer-range details,
ties-to-even rounding, and the full base/tidy comparison out of the
first-pass narrative. They can stay in compact asides. This change does
not require adding loops, writing functions, statistical tests, or a
full DESeq2 analysis. Keep those boundaries.

The proposed visuals are well matched to the concepts. Retain the
stepped indexing and stale-session figures, and the static object shapes.
Fix `fig-r-indexing`'s “5 steps” specification, which actually describes
six. Give the `NA` comparison a fixed worked answer even if the
interactive version is delayed. Put the large operator/help/error tables
near the end as references; readers need not master every row before
reading their first table.

## Practical details to close before the chapter is written

### Environment and VS Code

The current `setup/pixi.toml` has R but none of the proposed R packages
or Quarto. Keep Decision 1 as a prerequisite for the final end-to-end
check. Package-page availability is not proof that the combined
R-4.4-pinned environment solves on all three platforms: solve and smoke
test the complete manifest, then measure its size and publish the
updated setup bundle. DESeq2/Rsubread can remain author-only dependencies
for generating the supplied files; that is a sensible scope choice.

Opening `pixi shell` in a terminal does not by itself prove that the
already-running VS Code extension host uses that environment. Check
the R terminal and background language server separately. The current
extension's configuration distinguishes `r.rterm.*` for terminals from
`r.rpath.*` for background R processes and already defaults terminal
arguments to `--no-save`, `--no-restore`. Its source also exposes more
than one plot backend, so do not make httpgd compulsory without checking
the selected route. [Extension configuration source](https://github.com/REditorSupport/vscode-R/blob/main/package.json).

Use `R.home()`, `R.version.string`, and `find.package("languageserver")`
to verify the selected interpreter and package location; matching version
numbers alone do not prove it is the same installation. Capture a
workspace-level recipe for macOS and Linux/WSL, with remote settings on
the remote side. The old [Getting Started wiki](https://github.com/REditorSupport/vscode-R/wiki/Getting-Started)
now directs readers to the maintained documentation site; update that
link when drafting. These are configuration/source checks, not a claim
that the GUI route has been tested here.

### Supplied script, plotting, and optional cluster job

- Put `#!/usr/bin/env Rscript` **first** if the file is to be launched
  directly; the descriptive header follows it. The current anatomy
  lists the header ahead of the shebang.
- Prepare `results/`, `reports/`, and optional `jobs/`/`logs/`
  explicitly. Give the argument override a complete invocation from
  the project root, using the scratch file's absolute path; this keeps
  both Pixi discovery and relative output paths predictable.
- Do not hide `file.rename()` failure. Check its logical result before
  printing success, use a temporary file in the destination directory,
  and verify rerun behavior. Explain these lines as supplied safeguards
  rather than asking beginners to design file-publication logic.
- Save an explicit plot object: `p <- ggplot(...) + ...`, then
  `ggsave(..., plot = p, ...)`. The current `ggsave()` implicitly saves
  the last plot, which becomes fragile as soon as readers add the
  second plot. The optional count-distribution exercise needs a supplied
  small reshaping example or prepared plotting table; moving a wide
  matrix into a ggplot boxplot is not yet taught.
  [ggsave reference](https://ggplot2.tidyverse.org/reference/ggsave.html).
- Describe ordinary R evaluation as generally single-threaded, while
  native libraries/packages may use multiple threads. Reading
  `SLURM_CPUS_PER_TASK` does not itself configure BLAS or start workers.
  Keep this summary script at one requested CPU; show a separate named
  package option if claiming to demonstrate parallel use. `detectCores()`
  is not allocation-aware and can return `NA`; change the self-check to
  “suppose it returns 96,” not a guaranteed hardware observation.
  [R core-detection reference](https://stat.ethz.ch/R-manual/R-devel/library/parallel/html/detectCores.html).
- Reuse Chapter 10's actual working-directory, manifest, log-directory,
  and account pattern in the full wrapper. Compare the TSV after copying
  the new tables, metadata, and script to the cluster. Require matching
  inputs/settings and a defined row order for a byte comparison.
- Keep hand-written toy data as the reliable minimal-example route.
  `reprex` can take a file and has fallback behavior when no clipboard
  is available; avoid saying it requires a clipboard. The manual route
  avoids making another package a core dependency.
  [reprex reference](https://reprex.tidyverse.org/reference/reprex.html).

### Book execution, data provenance, and cross-chapter consistency

Accept executed small examples if the build procedure is made explicit.
`freeze: auto` concerns project renders, compares document source rather
than only individual chunks, and does not automatically invalidate on
external input changes. Single-file renders execute code. A no-R CI path
therefore depends on committing current frozen results; any execution
path still needs R and the packages. Add a deliberate rerender when the
supplied TSV changes. Do not describe freeze as checking the correctness
or freshness of data dependencies. [Quarto freeze guidance](https://quarto.org/docs/projects/code-execution.html#freeze).

Pin the author-side regeneration inputs and package versions as already
proposed. `scripts/ch12_count_tables.R` and its generated outputs do not
yet exist; the Chapter 1 size script still uses a branch URL. If its
replacement changes dimensions or bytes, reconcile the earlier size
claims during implementation rather than forcing the new output to match
an old measurement. Keep the source license and attribution attached to
third-party inputs and derived tables; do not automatically label all
derived data as solely book-owned CC content. The repository's existing
`data/README.md` explicitly preserves third-party terms.

Finally, Chapter 13's actual draft uses run metadata, GTF feature counts,
FASTQ quality summaries, and `05_read_quality.py`; it is **not** a mirror
of these three count tables. Remove that promise here unless the two
plans are deliberately reconciled later. Likewise, pandas' ordinary
`NaN` comparison/filtering does not reproduce base R's extra all-`NA`
rows; describe it as a comparison of missing-value semantics, not “the
same `padj` trap.” Keep useful language equivalents without forcing the
two chapters into an identical structure.

## Verification and remaining limits

I ran focused examples in a fresh `/private/tmp/` directory with the
installed R 4.5.3, rather than changing or solving the book environment.
They reproduced top-level auto-printing under `Rscript`, silence under
default `source()`, execution before a later syntax error, `$` partial
matching, dimension dropping, factor-to-number codes, integer truncation,
and the two non-propagating logical cases involving `NA`.

I downloaded only the small pinned `countFile.tsv`, inspected its schema,
and reproduced the intended error with installed DESeq2 1.50.2 after
selecting numeric columns. I also rendered a toy Quarto project to verify
`project.execute-dir: project`, and inspected the current VS Code R
extension's configuration source. Technical references above are official
R, package, Bioconductor, Quarto, or project sources.

I did not regenerate the 124-gene matrix/results (Rsubread is not installed
in the tested R), validate its final totals or missing-value counts, test
the VS Code GUI, solve the expanded Pixi environment, connect to a
cluster, or submit a job. Those remain implementation checks. Before
drafting, capture the complete reader sequence in a clean project copy:
download and verify inputs, run the summary, inspect the TSV/PNG, change
the threshold, rerun, render the report, and prove that the displayed
result reflects the changed setting. Keep intentionally broken examples
in scratch copies so repeating the chapter does not depend on undoing
real project metadata.
