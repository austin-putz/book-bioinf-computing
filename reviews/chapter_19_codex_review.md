# Chapter 19 — Codex review

Reviewed [Databases (basics)](../chapters/19-databases.qmd) on 2026-12-15 at commit `1516036`. Line numbers refer to that draft. The earlier [plan review](../plans/chapter_19_codex_review.md) covers the outline.

The opening question gives the SQL a purpose, and the missing-value, join, and SQLite examples expose mistakes that can produce plausible answers. Keep the progression from 124 results to 4 filtered genes, then from 620 count rows to 868 after the faulty join. The revisions I would make first are to give readers an exact cluster transfer command, protect the Parquet exercise against partial input, and carry Chapter 12's distinction between fixture labels and biological samples through Exercise 1.

## Findings

### 1. Give readers the transfer command for the optional SLURM job

**Medium priority · lines 1771–1818.** The job needs `db_job.sbatch`, `job_settings.sql`, and the completed `yeast.duckdb` under `ch19/` on the cluster. The linked Chapter 9 project sync explicitly excludes `/ch[0-9][0-9]/`. A reader who repeats that command will reach `sbatch` without the script. The first cluster-specific action also asks them to submit an account placeholder unless they infer the edit from the comment.

**Suggested correction.** Show a short, separate `rsync` from the laptop that sends the three files to the cluster project's `ch19/` directory, after closing any writers. Say in prose to replace `<project>` on SCINet or remove the account line on Nova, and point to the environment update before submitting. [Chapter 19 job](../chapters/19-databases.qmd#sec-databases-cluster) · [Chapter 9 transfer rules](../chapters/09-working-remotely.qmd#sec-working-remotely-transfer)

### 2. A failed read extraction can still produce a Parquet file

**Medium priority · lines 1089–1127 and 2097–2143.** In a normal Bash session, the extraction pipeline reports the exit status of `awk`. With a missing FASTQ, I reproduced a SeqKit error followed by pipeline status 0. If the other mate works, the loop leaves a valid-looking TSV with only that mate. Section 6 prints the expected line count, but the file writer can still run. Exercise 5 writes Parquet inside the loop without checking either mate, then queries every file under the glob, including any leftover files from earlier runs.

**Suggested correction.** Require both extractions to succeed and check 50,000 rows per mate before writing Parquet. Reuse one short guarded pattern in the worked example and in Exercise 5. Have the exercise query a fresh output folder or the four expected filenames so the result has known inputs. [Parquet example](../chapters/19-databases.qmd#sec-databases-parquet) · [Exercise 5](../chapters/19-databases.qmd#sec-databases-exercises)

### 3. Check the assumptions behind “one row per gene and sample”

**Medium priority · lines 347–390, 546–583, 589–632, and 752–776.** The declared keys guarantee uniqueness, and the two anti-joins show that existing count rows have a gene and sample. The schema figure also connects counts to results, which those checks never query. Neither check establishes that every expected gene–sample pair exists. DuckDB's simplified `UNPIVOT` drops a `NULL` count by default. I reproduced this with one gene and two sample columns, of which only the nonmissing count survived. The builder accepts that omission, and an inner join could silently drop a filtered gene without a count or annotation. The fixture produces the stated 620 and 20 rows.

**Suggested correction.** Label the 620 rows as a property of this complete fixture. Before interpreting the worked join, check that each of the four filtered IDs has its annotation and five counts. If the builder is meant to be reused, validate the expected count columns and choose how to handle missing counts before reshaping. Call the unenforced links in the diagram prospective foreign keys to match the distinction in the prose. [Schema and keys](../chapters/19-databases.qmd#sec-databases-tables) · [Schema figure](../figures/ch19-schema.svg) · [DuckDB UNPIVOT](https://duckdb.org/docs/1.5/sql/statements/unpivot)

### 4. Carry the fixture labels and count units through Exercise 1

**Medium priority · lines 50–64, 494–521, 647–649, and 1958–1959.** Chapter 12 calls the five columns fixture labels, because some combine runs with distinct GEO sample IDs. Chapter 19 calls the contrast “two samples each” and says that the raw `WT_REP1` and `WT_REP2` counts can be compared because they share a unit. Sharing a unit lets students report both values as read pairs. It does not establish comparable sequencing depth or prove why every count is higher. The example's opening caveat is accurate and worth carrying through to the answer.

**Suggested correction.** Say “two fixture count columns per group” in the opener. In the answer, report that the four `WT_REP1` counts are larger and that the fixture combines two runs under that label. Keep the exercise focused on SQL filtering and count units. [Chapter 12 count metadata](../chapters/12-r-essentials.qmd) · [Fixture labels and accessions](../setup/snapshots/ch12/data/meta/count_samples.tsv)

### 5. State the condition that lets Parquet skip a group

**Medium priority · lines 1154–1156, 1189–1193, 1231–1293, and 1873–1874.** The walkthrough correctly distinguishes candidate row groups, rows returned by the scan, and the newer engine's explicit scan counter. The recap then treats min/max statistics as universal and different ranges as required. A group can be eliminated whenever its available statistics rule out the predicate. Identical ranges entirely above the cutoff would let every group be skipped. Sorting helps place similar values together, and the fraction skipped depends on the predicate and the values. The “projection” sentence should include columns used in filters, joins, and aggregates as well as displayed columns.

**Suggested correction.** Say that these files have min/max statistics and that DuckDB can skip any group whose statistics exclude the filter. Keep the ten-versus-one result specific to this query and these files. Make the answer to the self-check conditional on where the cutoff falls after sorting. [DuckDB Parquet tips](https://duckdb.org/docs/1.5/data/parquet/tips) · [Parquet metadata](https://parquet.apache.org/docs/file-format/metadata/)

### 6. Make the TxDb inspection fail clearly if the build fails

**Medium priority · lines 1593–1669 and 2053–2089.** The chapter gives a recovery for the missing Bioconductor data package. If a reader starts inspecting before retrying the build, the SQLite CLI opens in create mode. I reproduced a missing-table error and found that it left a new empty file behind. The read-only CLI flag failed immediately without creating anything. The exercise opens in create mode too. Also, “only the message tells you which” misses the chance to use the anti-join lesson. The chapter's capture script already compares the identifiers from both outputs and finds YAL069W.

**Suggested correction.** Tell readers to continue after the R command succeeds, then use `-readonly` for the CLI and read-only connections in the exercise. In the annotation discussion, say the warning identifies the dropped transcript, and mention that comparing IDs can verify it in this one-transcript-per-gene fixture. [TxDb section](../chapters/19-databases.qmd#sec-databases-bioinformatics) · [Value-capture script](../scripts/ch19_values.sh) · [SQLite CLI](https://sqlite.org/cli.html)

## Smaller improvements

- **Lines 728–754, 862–881, and 891–904.** Explain that the left-join anti-join idiom checks a right-hand column guaranteed to be nonmissing in matched rows. Add one sentence that ordinary SQL equality does not match two missing keys, while pandas and local dplyr joins do by default. In the 200-to-180 self-check, “if a name does repeat” should specify a repeated name that actually matches the input list. Give the pandas TSV export as `to_csv(..., sep="\t", index=False)`. [dplyr joins](https://dplyr.tidyverse.org/reference/mutate-joins.html) · [pandas merge](https://pandas.pydata.org/docs/reference/api/pandas.DataFrame.merge.html)
- **Lines 948–979 and 1026–1030.** Say that dplyr dispatches to dbplyr when it works with the database. The query is lazy, but `tbl()` can already query column names, and printing a lazy table can fetch a preview. Describe `collect()` as bringing the requested result into R and scope the data-frame return to the APIs that request one. [dbplyr lazy queries](https://dbplyr.tidyverse.org/reference/tbl.src_dbi.html)
- **Lines 1057–1063 and 1747–1757, 1820–1844.** Scope the DuckDB compatibility example to a new 2.0.1 file with the default storage format. In the cluster section, describe the memory fallback as observed when DuckDB lacks usable Slurm memory variables. Defaults and enforcement are site-dependent. With no database file the default spill directory is relative to the working directory. Specify that readers open a finished, closed database and that the project-storage claim is based on the named sites' tests. [DuckDB storage versions](https://duckdb.org/docs/current/internals/storage) · [DuckDB configuration](https://duckdb.org/docs/1.5/configuration/overview) · [Slurm memory options](https://slurm.schedmd.com/sbatch.html) · [SQLite over a network](https://sqlite.org/useovernet.html)
- **Lines 1326–1330, 1440–1499, and 1875–1877.** Keep the SQLite 0 → 22 → 4 sequence. Scope “everything is text” to a new table created by the import shown. The `NULLIF` repair handles this fixture's one missing marker. For other inputs it leaves malformed non-`NA` values exposed to SQLite's permissive cast. A strict-table import can also leave a partial table. In my three-row check, the command exited 1 and committed both valid rows around the rejected one. [SQLite CLI import](https://sqlite.org/cli.html#csv) · [SQLite type affinity](https://sqlite.org/datatype3.html)
- **Lines 1627–1634 and 1883–1914.** Give the `file` example the Bash transcript class so prompts and output are excluded from the copy control. For the main self-check, move the complete query under the answer and let the reader retrieve the four IDs and CDC19's coordinates first.

## Verification

- `make check` passed on the reviewed commit in a temporary checkout.
- The full Quarto book rendered in that checkout. All 55 Chapter 19 cross-references resolved to rendered targets.
- Ran the shell value-capture sequence and both language scripts in a scratch project with the existing Intel macOS Chapter 19 packages. Reproduced the four filtered genes, 620 count rows, 868 rows in the faulty join, 7,301 reads below Q20, the SQLite 0/22/4 sequence, and the TxDb's 123 transcripts. Platform results for WSL, the three clusters, and Apple silicon come from the [chapter check notes](../plans/chapter_19_checks.md).
- Rechecked the two Parquet files with DuckDB 2.0.1. It reported 10 of 10 groups scanned for the unsorted file and 1 of 10 for the sorted file.
- The full Chapter 20 catch-up test passed in a fresh temporary home, including the Chapter 19 smoke tests and the check that a second setup run made no file changes.
