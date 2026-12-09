# Chapter 12 — Codex review

Reviewed 2026-12-09  
Chapter reviewed — [R essentials](../chapters/12-r-essentials.qmd)  
Revision `cb1e4d1`. Chapter SHA-256  
`b98bce28bbb9500791db2e0093f7805ee4ed200c9e5960142e3dd9f3d9ed6f8d`

Two issues block the main workflow. The rendered chapter drops the R code readers need to copy into their report, and four catch-up files exist locally but are missing from the committed revision. The supplied R script produces the expected summary from the locked environment. Keep the toy matrix before the real totals, the AWK cross-check, and the exercise that changes a setting and traces it into the report. Those examples give a new R user concrete ways to tell whether a run worked. This review covers the written draft and its dependencies. [Earlier plan review](../plans/chapter_12_codex_review.md)

## Findings

### 1. The rendered report listing loses its runnable R chunk

**High priority.** Lines 2071–2095 and 2472–2487.

Knitr executes the nested `{r}` fences while building the book. The rendered HTML in the working copy shows a literal Markdown table and cell wrappers in the report listing where the R code should be. In Exercise 5, the listing shows a link to the book's generated plot. A student who copies the report from the rendered chapter gets static numbers. Changing `min_count`, rerunning the script, and rendering again cannot update that table. The separate catch-up report contains the intended code, so the current smoke test bypasses the reader-facing failure.

**Suggested correction.** Use Quarto's double-brace escape for the inner R opening fences in both listings. Rebuild the chapter and update its committed freeze results. Then copy the displayed report listing from HTML into a scratch reader project, render it at thresholds 10 and 1, and check that the table changes. Check that Exercise 5's displayed addition also contains a complete executable chunk. [Quarto's documentation for unexecuted examples](https://quarto.org/docs/computations/execution-options.html#unexecuted-blocks) · [Catch-up report](../setup/snapshots/ch12/reports/count_summary.qmd) · [Chapter 13 catch-up check](../tests/catchup/ch13.sh)

### 2. Four files needed for catch-up to Chapter 13 are missing from the commit

**High priority.** Lines 48–57 and the Chapter 12 entries in the setup manifest.

A clean export of `cb1e4d1` fails `make check`. The manifest names `data/counts/gene_counts.tsv`, `data/counts/deseq2_results.tsv`, `data/counts/checksums.md5`, and `data/meta/count_samples.tsv` under `setup/snapshots/ch12/`. All four exist locally. The snapshot's reader-facing `.gitignore` also applies inside the source checkout and excludes the whole `data/` subtree. The copies under `data/derived/` are tracked, but the catch-up script looks for the paths in the snapshot manifest. Restoring the four files to a disposable export made `make check` pass.

**Suggested correction.** Track those four paths explicitly while keeping the reader project's `data/` ignore rule. Verify the file list and run `make check` and the Chapter 13 catch-up test from a clean checkout of the resulting revision. [Snapshot manifest](../setup/snapshots/index.tsv) · [Snapshot ignore file](../setup/snapshots/ch12/.gitignore) · [Catch-up CI](../.github/workflows/catchup.yml)

### 3. The optional cluster recipe skips directories and environment setup

**Medium priority.** Lines 2249–2280 and 2500–2513.

Chapter 9's transfer deliberately excludes `results/` and `logs/`. Chapter 12 first runs the R script interactively and only then makes `logs/`. It never makes `results/` on this route. I replayed the transfer's relevant exclusions to an empty destination. The script read the table and printed all five summaries, then stopped when it tried to write the first temporary file under `results/`. A cluster folder from an earlier chapter can already have the directory, which hides the missing step. That folder can also have an environment from before Chapter 12 added its R dependencies.

**Suggested correction.** Before the interactive test, have readers open the cluster project folder, run the locked environment install in the compute session after the transfer, and create `results/` and `logs/`. Name those steps in Exercise 6. Present the expected matching checksum as a check to perform. The drafting notes record that the final job was yet to be run on a cluster. [Chapter 9 project transfer](../chapters/09-working-remotely.qmd#sec-working-remotely-move-project) · [Chapter 12 drafting notes](../plans/chapter_12.md)

### 4. Qualify the supplied script's input checks and output guarantees

**Medium priority.** Lines 840–860, 1237–1261, and 1604–1652, 1699–1714.

The console lesson says the checks precede matrix conversion in the script. The shape and column-type checks do. The finite, non-negative, and whole-number checks operate on `m` after conversion. In the console, a student who tries a different `counts` table can forget to rebuild `m` and check the previous table's values. The metadata code checks that every count column has a corresponding label and that metadata labels are unique and nonmissing. It permits extra metadata rows and shuffled rows, which is fine for this script because it never joins the tables. The exercise would benefit from making that limited contract explicit and from distinguishing checking label order from aligning the rows. For example, DESeq2's matrix input expects the metadata rows to agree with the count columns and can reject an order mismatch.

The script also publishes the TSV before saving the PNG. If saving the plot fails, the report can combine a fresh table with an older plot. An alternate input supplied at the command line also writes the same output paths, while the report text always names the original fixture. The chapter's alternate-input exercise uses an identical copy, so it avoids this problem in the demonstrated run.

**Suggested correction.** Show the checks and conversion in the same order in both lessons. State what the label checks establish, and use `meta[["sample"]]` in the script to model the exact-column access taught at lines 1039–1048. Explain that temporary files protect each output individually and have readers render only after both `wrote` messages. If the alternate-file option is meant for general reuse, make the report's source explicit or give that run its own output paths. [Summary script](../setup/snapshots/ch12/src/04_count_summary.R) · [DESeq2 documentation](https://bioconductor.org/packages/DESeq2/)

### 5. The VS Code instructions need a versioned path and a real backend check

**Medium priority.** Lines 259–364 and 2139–2140.

The R extension installed on the review machine is 3.4.0. Its settings metadata marks `r.rterm.*`, `r.rpath.*`, and `r.plot.useHttpgd` as deprecated, with compatibility settings still present. The chapter gives the older keys as its primary recipe. `R.home()`, `find.package()`, and `.libPaths()` run in the interactive terminal and establish what that terminal uses. They do not establish which R the background language server or Quarto Preview launches. The setup also promises three files and names two. Its example opens a new `ch12/try.R` and sends code without explicitly saving the file or instructing readers to check that a plot opens.

**Suggested correction.** Use `r.consolePath`, `r.executablePath`, and `r.plot.backend` for a tested 3.x release, with a short legacy note if a supported remote VS Code installation still needs the old keys. Name the two files, save `try.R`, and test terminal path, completion, and plot display separately. Keep `pixi run quarto render` as the verified invocation in the lesson. Qualify Preview as an editor option whose Quarto and R need to come from the project environment. [R extension settings](https://github.com/REditorSupport/vscode-R/wiki/Extension-settings) · [Quarto's R executable selection](https://quarto.org/docs/computations/r.html) · [Quarto in VS Code](https://quarto.org/docs/tools/vscode/)

## Teaching and presentation improvements

- **Make the main check sufficient to follow on its own.** At lines 90–97, the minimum route assigns eight full sections, including extra package and syntax material, while the final check principally tests fresh execution, a numeric cross-check, and whether the report follows an edit. Start with the required commands and files, and mark the reference tables and extra demonstrations where they occur. The existing check on missing values and the incomplete-metadata exercise give quick evidence of the other learning goals.
- **Give terminal readers named steps to get back to R.** The new session at lines 1397–1408 discards `counts`, `m`, and `res`. Several end exercises use those names again as if they were still defined. Add a short reset recipe or link each exercise to the setup lines it needs, including `library(dplyr)` for Exercise 1. At lines 2466–2470, make the intended Git exercise explicit. If learners restore the previously committed script before committing, there may be no change to commit, and the rendered report can still show the experimental threshold until it is rendered again.
- **Keep the decimal comparison runnable.** At lines 894–915, the text gives `all(m == round(m))` as the failing whole-number check after loading `cf`. The reader's `m` still refers to the original counts and passes. Run the check on a separate numeric matrix made from `cf` after removing `gene_id` and `gene_name`, then show the existing captured DESeq2 error. Keep the distinction between a numeric storage type and a whole-valued count.
- **Correct the package-install destination.** At lines 1462–1481 and in the package figure, `install.packages()` defaults to the first library path. In an interactive session it may offer a personal library when that destination is unwritable. It does not scan for the first writable entry. At lines 124–128, a missing package or wrong R version can also mean the wrong executable or library was selected. Reuse the chapter's path checks before attributing either symptom to the age of the manifest. [R installation reference](https://stat.ethz.ch/R-manual/R-devel/library/utils/html/install.packages.html) · [Package routes figure](../figures/package-routes.svg)
- **Qualify the comparison table and clean up the displayed examples.** At line 1080, `slice_max(n = 1)` can return multiple tied rows by default, while `which.max()` returns the first maximum. At lines 2012–2020, use four backticks around the reprex transcript so the closing inner fence stays inside the console block. At lines 741, 1225, 1326, and 2227, use the series' American forms `license`, `labeled`, and `summarize()`. [dplyr slice reference](https://dplyr.tidyverse.org/reference/slice.html) · [Series writing rules](../../CLAUDE.md)
- **Match the data registry to the generated contrast.** The generator sets `WT` as the reference and calls `results(dds)`, so its default fold-change direction is RAP1 relative to WT. Give that direction explicitly in the data registry and the table instead of “WT vs RAP1_UNINDUCED.” Keep the chapter's practice-only framing for a fixture that combines multiple runs and different counting units. [Table generator](../scripts/ch12_count_tables.R) · [Data registry](../data/README.md) · [DESeq2 documentation](https://bioconductor.org/packages/DESeq2/)

## Verification performed

- Tested the committed Intel macOS lock in a disposable Pixi installation from cached packages. R was 4.4.3, ggplot2 was 4.0.5, and Quarto was 1.11.9. The supplied script returned 124 genes and five samples, and its default TSV matched MD5 `0e7923422ad761de39352a9176ed1630`. The fixture gave 18 missing adjusted p-values and 4, 22, and 4 rows from the three filter forms.
- Replayed the four deliberate script errors in locked R. Each exited with status 1 and the expected diagnostic. The syntax-error case printed the earlier check lines before it halted.
- Ran `make check` from a clean export of the reviewed commit. It failed on the four missing snapshot files. It passed after copying the locally present files into the disposable export. Confirmed the relevant ignore rule and reproduced the missing `results/` failure after a simulated transfer.
- Inspected the existing chapter HTML and reran knitr on the chapter source from the clean export. The report and optional exercise chunks both executed during the book build, confirming what the rendered listings show.

## Verification limits

The default Quarto render got through knitr but Sass compilation aborted in the tool sandbox. The clean-checkout test establishes the missing catch-up assets. I did not complete the full network-dependent Chapter 13 catch-up run, rerun the author-only table generator, submit a Slurm job, or test the VS Code and Observable interactions live. The working-tree changes to the later Python environment were outside the reviewed revision.
