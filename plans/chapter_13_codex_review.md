---
title: "Chapter 13 plan — Codex review"
subtitle: "Advisory review · corrections, gaps, and suggested improvements"
date: 2026-11-24
---

Reviewed [chapter_13.md](chapter_13.md) against the repository and series
instructions, [chapter outline](PLAN_CHAPTERS.md), chapter template,
shared theme style guide, earlier Codex plan reviews, the current
[Chapter 12 plan](chapter_12.md), relevant written Chapters 2–4, 8,
and 10, the environment manifest, data registry, and publishing workflow.
Section numbers below refer to the source plan as reviewed on 2026-11-24.
The source plan, main outline, book, and Austin's notes are unchanged.

**Overall assessment:** keep the practical direction: use the book's
Python, inspect familiar tables, read real FASTQ records with a library,
save a plot, and adapt a supplied script. The GTF comparison with the
shell is particularly useful. The plan needs several corrections before
drafting, especially its scratch-directory commands, editor prerequisites,
quality-score cross-check, and assumptions about readers' existing files.
It also needs a little more Python syntax and a shorter required route
through the reference material. A wholesale redesign is unnecessary.

## Corrections before drafting

### 1. Make the scratch examples runnable and introduce imports before use

**Priority: high. Locations:** minimum route; §§2–4, 6–7.

`hello.py` lives in `~/bioinf-computing-ch13`, outside the Pixi workspace.
From the project root, `pixi run python hello.py` cannot find that file.
From the scratch folder, a fresh `pixi run python hello.py` cannot discover
the project's manifest. I reproduced the latter failure in a fresh
manifest-free temporary directory: Pixi exited 1 before starting Python.

Use one explicit recipe throughout:

```bash
cd ~/bioinf-computing
pixi run python ~/bioinf-computing-ch13/hello.py
```

The executable-file example should likewise use the actual path:
`pixi run ~/bioinf-computing-ch13/hello.py`, after adding the shebang
and execute permission. Keep `explore.py` in the scratch folder if desired,
but launch it from the project root and explain that its data paths still
start there. An explicit manifest is an alternative when working elsewhere;
it should not replace explaining the working directory.
[Pixi run reference](https://pixi.prefix.dev/latest/reference/cli/pixi/run/).

Section 4 calls `math.isclose`, `np.nan`, and `pd.isna` before §6 teaches
the necessary imports and installs pandas. A reader following the minimum
route reaches undefined names. Introduce the small import vocabulary
before these examples, put `import math` beside its first use, and use
`float("nan")` for the initial scalar example. Teach `pd.isna` when pandas
is introduced. Each independently runnable block or supplied script needs
its imports; it must not depend on an earlier hidden console state.

Make the console/script difference explicit in §2: a bare expression
displays its value in the REPL, but a script needs `print()` to show it.
Run the same two-line example both ways. This prevents silent confusion
when readers put `counts.shape` and `counts.head()` into `explore.py` and
run it from the terminal.

### 2. Complete the VS Code route and distinguish interpreter from kernel

**Priority: high. Locations:** §2; minimum route; open question 4.

The plan mentions `ipykernel` only as a notebook requirement, but its
proposed main workflow uses `# %%` cells in the Interactive Window.
Those cells also require IPyKernel. Include Microsoft's Jupyter extension
for this route and explicitly select the book environment in the
Interactive Window/notebook kernel picker. Checking **Python: Select
Interpreter** alone is not a sufficient verification that an existing
notebook uses that environment. The
[Interactive Window documentation](https://code.visualstudio.com/docs/python/jupyter-support-py)
and [kernel-selection guide](https://code.visualstudio.com/docs/datascience/jupyter-kernel-management)
describe these separate controls and prerequisites.

Run this diagnostic in the actual terminal, editor execution, and kernel
used for the lesson:

```python
import sys
print(sys.executable)
```

Check the working directory there too (`Path.cwd()`), especially for the
scratch-folder file. Label the exact command **Run Python File in
Terminal**, rather than relying on an ambiguous triangle icon or another
extension's Run action. Keyboard behavior can depend on settings; capture
the tested command and its shortcut during the editor checks.

Resolve open question 4 consistently: **keep `ipykernel` if Interactive
Window cells are part of the required route**, or make both cells and
notebooks optional and use ordinary script/REPL execution throughout the
core. My recommendation is to keep cells available after the first
successful script and make the `.ipynb` conversion exercise optional.
There is no need to install the full Jupyter distribution merely to use
a local Python kernel in VS Code.

### 3. Settle the locked environment route and make failure demonstrations conditional

**Priority: high. Locations:** §§2, 6, 10; misconceptions
`one-python` and `pip-fixes-modulenotfound`; open question 3.

The checked development state really does lack pandas: the existing
project Python is 3.12.16 and cannot find pandas, Biopython, or IPyKernel.
However, that is not the state readers should encounter once these
packages ship in Chapter 2's book environment. The plan cannot both
preinstall pandas and promise that its first import fails.

Accept open question 3's recommended direction: provide the required
packages in one tagged manifest/lockfile pair, use the established locked
installation route for the main lesson, and demonstrate `pixi add` with
one optional extra in a disposable practice workspace. Readers can
inspect the manifest and lockfile diff there. Independent unpinned
`pixi add` solves do not establish that everyone obtained the book's
tested versions. Keep PyPI installation through `pixi add --pypi` as a
recognized route; it need not become a second installation exercise.

Also change these absolutes:

- `ModuleNotFoundError` means an import could not be resolved in the
  current interpreter/search path. It can mean the package is absent,
  the interpreter is wrong, the import name is misspelled, or an internal
  dependency is missing. Teach **check which Python first**, without
  claiming the wrong interpreter is usually the cause in every setting.
- A bare `python3` may already be the book's Python, or may have Bio
  installed. It is therefore not a reliable broken variant. Supply a
  captured genuine wrong-interpreter traceback and make reproducing it
  conditional on the reader having that second interpreter. Diagnose
  with `sys.executable`; do not uninstall anything to force failure.
- Replace “packages follow every Python of that version” with “a user
  site directory can be shared by compatible Python installations when
  user-site loading is enabled.” Virtual environments normally exclude
  that directory. The quota/conflict risk remains useful, but the
  isolation claim must be accurate.
  [Python site configuration](https://docs.python.org/3.12/library/site.html),
  [virtual-environment isolation](https://docs.python.org/3.12/library/venv.html).

Preserve the PEP 668 explanation, using existing captured messages or a
disposable environment for checks. There is no need to attempt a real
system-wide installation: an unexpectedly unprotected interpreter could
actually install the package instead of producing the desired error.

### 4. Correct the quality cross-check and define GC precisely

**Priority: high. Locations:** outcome/check; §8; script outline;
checks to capture 7.

`statistics.mean(record.letter_annotations["phred_quality"])` is the
arithmetic mean of the base Phred scores within one read. Averaging those
per-read values over this fixture gives **35.212136…**, confirming the
planned displayed value **35.21**.

However, `seqkit fx2tab -q` averages error probabilities and converts
back to a Phred score. Its per-read results are a different statistic.
On the existing fixture, averaging the emitted values from SeqKit
2.14.0 gives about **32.05**, not 35.21. The first read alone gives
36.603960… by arithmetic mean versus SeqKit's displayed 36.39.
This difference is documented in the
[SeqKit usage reference](https://bioinf.shenwei.me/seqkit/usage/).

Keep the arithmetic mean as a simple programming exercise and label it
**arithmetic mean base Phred score per read**. Do not require it to match
`fx2tab -q`, and do not turn this chapter into a second Phred lesson.
Cross-check the read count and explicitly defined GC calculation with
SeqKit instead. Chapter 15 can explain why quality summaries differ.

For GC, choose and state the denominator and output unit. The fixture
contains **280 `N` bases**, so the choice is observable:

| Definition averaged over reads | Result on the fixture |
|:-------------------------------|----------------------:|
| `(G + C) / read_length` | 0.402493465… |
| `(G + C) / (A + C + G + T)` | 0.402517259… |

Both round to the promised 40.25%, so the summary alone hides the
difference. For one read containing five `N`s, the two values are
30.6931% and 32.2917%; SeqKit reports 32.29%. Biopython's
[`gc_fraction`](https://biopython.org/docs/latest/api/Bio.SeqUtils.html#Bio.SeqUtils.gc_fraction)
also has an explicit ambiguous-base policy. Use matching definitions,
compare per-read IDs as well as values, and allow for SeqKit's printed
rounding. `fx2tab -i -n -g` gives IDs without the full FASTQ description.

State that `gc` in the TSV is a **fraction**, while the printed summary
is a percentage. Also state that these are averages over reads; with
variable read lengths an average of per-read values need not equal a
base-weighted file-wide average. The equal 101-base reads make that
distinction invisible in this fixture.

### 5. Make the required input state independent of cluster and R choices

**Priority: high. Locations:** builds-on list; §§7, 10;
exercises 2 and 4; examples/data; parallel with Chapter 12.

The plan describes Chapter 10's extra files as if every reader has them,
although it promises a laptop-only route and permits a first pass in
Python without Chapter 12. Distinguish these states at the beginning:

| Input | Required baseline | Additional state |
|:------|:------------------|:-----------------|
| FASTQ | Chapter 3's SRR6357070 read 1 and read 2 | Three more paired runs from Chapter 10's setup |
| `reads.tsv` | One run after Chapter 3 | Four runs after Chapter 10's setup |
| `read_counts.tsv` | Two file rows from Chapters 3/8 | Eight if the all-file script was rerun after adding reads |
| `stats_<run>.tsv` | Not required | Four one-row results from the Chapter 10 array |

Chapter 10's array results have four data rows in total; the current
written script processes read 1 only. That part of §7 is correct. But
its `reads.shape == (4, 4)` and duplicate-label demonstration depend
on the extended sheet, and exercise 4 needs six additional FASTQs.
Supplied stats files alone do not supply those FASTQs.

Recommend keeping the first required table exploration on the baseline
`read_counts.tsv` and supplying a clearly named four-run metadata fixture
for the duplicate-label lesson. Alternatively, explicitly make Chapter
10's **local data setup**, rather than a cluster account, a prerequisite.
If exercise 2 checks path existence for all four runs, it must use the
matching setup. Make the four-run script adaptation optional unless its
downloads and checksum/protection steps are included here. The required
adaptation can simply switch from read 1 to read 2, already planned in §10.

Chapter 12 now exists. Remove “not yet planned” and reconcile its
promises: it proposes a gene-count matrix, a DESeq2-results table, and
additional sample metadata, while Chapter 13 currently uses read-file
statistics and FASTQ. Do **not** expand Chapter 13 to repeat all three
Chapter 12 datasets just to force symmetry. Keep shared values, import
habits, and one small missing-`padj` example; make the bioinformatics
applications complementary. Explicitly distinguish **reads per file**
from **gene counts per sample** wherever the generic name `counts`
could blur their meaning. No DESeq2 installation or analysis is needed.

### 6. Qualify numeric and missing-value rules

**Priority: medium. Locations:** outline excerpt; §4; §7;
`tbl-python-types`; `float-equals` and `nan-equals-nan`.

Keep the surprising examples, with these narrow corrections:

- “A missing value turns integers into floats” describes the demonstrated
  default NumPy-backed numeric column, not every pandas column.
  Briefly show `dtype={"count": "Int64"}` as the nullable-integer
  alternative; uppercase `Int64` retains missing values as `pd.NA`.
  Leave backend/type-policy depth to Chapter 14.
  [pandas nullable integers](https://pandas.pydata.org/docs/user_guide/integer_na.html).
- Whole-number counts are a property of values, distinct from storage
  dtype. `10.0` is still mathematically a whole number. Neither
  conversion with `int()` nor rounding is a general repair for missing
  values or genuinely fractional counts. Explain this beside the toy
  table, particularly for readers coming from Chapter 12.
- Python's scalar `int` has arbitrary precision subject to memory;
  pandas/NumPy `int64` does not. Keep that distinction next to the
  first `counts.dtypes` output rather than leaving an apparent
  contradiction for Chapter 36.
- `None` and `NaN` are values, not separate types in a type table:
  `None` has type `NoneType`; this NaN is a floating-point value.
  Use `x is None` for the settings sentinel and `.isna()` for table
  missingness. Recognize `<NA>` without teaching the entire dtype system.
- Replace “never `==` for decimals” with “use a justified tolerance when
  comparing computed floating-point results.” Exact count/ID comparisons
  remain useful. `math.isclose` has a zero absolute tolerance by default;
  NumPy's defaults differ and can be inappropriate for very small
  quantities such as p-values. Do not replace the intentional decision
  threshold `padj < 0.05` with an approximate comparison.
  [Python `isclose`](https://docs.python.org/3.12/library/math.html#math.isclose),
  [NumPy `isclose`](https://numpy.org/doc/stable/reference/generated/numpy.isclose.html).

The float probe `0.1 * 3 == 0.3` is indeed `False`; it need not remain
an open check. The revised misconception should concern **computed
results**, rather than suggesting that no floats can ever be equal.

### 7. Start with an iterator and state the supplied script's memory limit

**Priority: medium. Locations:** §8; script outline; §8 self-check.

The first Biopython example materializes every `SeqRecord` with
`list(SeqIO.parse(...))`, and the later lesson asks why readers should
avoid doing that. Teach the intended habit first: read one record with
`next(...)` inside the `with gzip.open(..., "rt")` block, inspect its
attributes, then reopen the file and loop through its records. Explain
that an iterator advances; obtaining the first record consumes it.
Do not use a lazy parser after its file handle has closed.

The supplied script still collects one summary row per read before
building a DataFrame. That uses much less memory than retaining every
`SeqRecord`, but it is **not constant-memory processing**. State that
the script is for this 50,000-read teaching subset. Make `MAX_READS`
actually work, show one bounded test, and report when only a prefix was
processed. Large-file chunked output or a streaming histogram belongs
in Chapter 35, not in an expanded beginner script.

Specify the few behaviors needed to make the outline reviewable:
create `OUTDIR`; preserve the full mate-specific stem by removing
`.fastq.gz`; close the figure after saving; handle an empty input with
a clear message; write TSV with `sep="\t", index=False`; and announce
success only after both intended outputs are saved. A `.tmp` rename
protects one output from partial replacement, but does not make the TSV
and PNG an atomic pair or prove an existing PNG came from this run.
Include a successful rerun and a failed rerun in author checks.

### 8. Name a genomic span correctly and simplify the annotation detour

**Priority: medium. Location:** §7's computed-column example.

`end - start + 1` on a GTF **transcript feature** measures its genomic
span, including any introns. It is not generally the spliced transcript
length. Call the column `genomic_span_bp`, or use read-length arithmetic
for the first computed column and move the span example to Chapter 17.
The inclusive `+ 1` itself is correct.
[Ensembl's GTF coordinate definition](https://www.ensembl.org/info/website/upload/gff.html).

Keep the feature-frequency comparison: all five counts reproduce locally
and sum to 600. Supply the nine column names in executable code rather
than `names=[...9 GTF columns]`. State explicitly that counting feature
rows is neither gene quantification nor a full GTF parser. Leave
attributes untouched. Compare the two feature/count tables by feature
name, with a defined sort order; `value_counts()` ordering and the
presence of a pandas index should not decide whether the answers agree.

### 9. Make the cluster example describe this interpreter and each library

**Priority: medium. Location:** §11; cluster self-check.

“Plain Python uses one core” is adequate only as a description of this
ordinary CPython 3.12 script's Python-level work. Phrase it that way;
native extensions can release the GIL, and other builds/versions need
not share the same behavior. One CPU is a sensible starting request for
this small script. A library import is not evidence that all operations
in that script are parallel.

Keep the thread-control example short but specific. Set
`POLARS_MAX_THREADS` in the job environment **before Python starts**.
For NumPy's numerical libraries, identify the actual BLAS backend;
`OMP_NUM_THREADS` alone is not a universal limit for every backend.
`OPENBLAS_NUM_THREADS` and `MKL_NUM_THREADS` are backend-specific
examples. The official
[Polars pool documentation](https://docs.pola.rs/api/python/stable/reference/api/polars.thread_pool_size.html)
and [NumPy configuration guide](https://numpy.org/doc/stable/reference/global_state.html)
support these distinctions.

The self-check should say the pool **may exceed the allocation**, then
ask which setting limits it. Do not require “96 threads” as an observed
answer: scheduler affinity, containers, and library versions affect what
is visible. Keep `os.cpu_count()` as visibility information, not the
allocation. Supply the complete project-directory/log-directory wrapper,
set `MPLBACKEND=Agg` for predictable batch plotting, and verify the TSV
as well as successful scheduler status. No new parallelism lesson is
needed here.

## Missing essentials worth adding

These additions support the actual supplied code and common table work;
they do not require new long sections.

### Reading a small amount of control flow

Add one short `if` example before the script, with `==` versus `=`,
`is None`, `in`, a colon, and four-space indentation. Tie it to a
documented setting or file check. Name `return` when annotating the one
supplied function. Readers need to recognize these constructs even
though writing reusable functions remains Chapter 34.

Explain that lists are not R vectors: `[10, 20] * 2` repeats a list.
Show `.append()` in the accumulating-summary example and note that it
changes the list in place. One tiny alias example (`other = runs`)
can explain why a second name is not an independent list; a full
copying lesson is unnecessary. State that ordinary slices exclude the
stop position. Chapter 12 does not make these Python rules safe to skip.

### Filtering realistic results, including missing values

Add one four-row `padj` toy table independent of Chapter 12's downloads:

```python
import pandas as pd

res = pd.DataFrame({"padj": [0.01, float("nan"), 0.20, 0.03]})
keep = res["padj"].notna() & (res["padj"] < 0.05)
res.loc[keep, ["padj"]]
```

Expected retained row labels: 0 and 3. Explain parentheses and the
column-wise operators `&`, `|`, and `~`; Python's scalar `and`/`or`
do not combine Series. With ordinary floating-point NaN, `< 0.05`
already gives `False` for the missing value. Pandas does **not** reproduce
R's all-`NA` output rows from the corresponding base-R subsetting
expression. Explicit `.notna()` makes the policy visible. Also make
clear that an unknown result has been excluded, not converted to zero.
[pandas boolean indexing](https://pandas.pydata.org/docs/user_guide/indexing.html#boolean-indexing).

Give `.iloc[0]` and `.loc[mask, columns]` one example each, stating
position versus label/condition. Avoid implying that pandas integer
labels always mean zero-based positions. For the computed-column
example, assign directly to the intended DataFrame with `.loc` or
`.assign`. The useful pandas 3 lesson is that chained assignment does
not update the original; removal of `SettingWithCopyWarning` is only
background. [pandas copy-on-write guide](https://pandas.pydata.org/docs/user_guide/copy_on_write.html).

### Saving and checking a small result

Have readers explicitly save their selected table with
`to_csv(..., sep="\t", index=False)` and inspect it with `head`.
Reading, checking, filtering, then writing is a complete small task;
otherwise the first table export is hidden inside supplied code.
The default pandas index column is worth teaching here, while general
table exchange stays in Chapter 14.

Add a short import-troubleshooting note: do not name practice files
`pandas.py`, `Bio.py`, or `statistics.py`, which can shadow the intended
module. Distinguish an unavailable package from one being loaded from
the wrong place; a supplied `print(pd.__file__)` diagnostic is enough.
[Python's module search path](https://docs.python.org/3.12/tutorial/modules.html#the-module-search-path).

## Suggested teaching sequence

Keep the existing progression, with two sittings and a smaller reference
burden. The useful changes are moving prerequisites ahead of their first
use, delaying the editor-mode tour, and finishing each sitting with a
visible result.

| Stage | Required activity | Treatment of current material |
|:------|:------------------|:------------------------------|
| A1. Run and identify Python | REPL, tiny script, `print`, executable path | §§1–2; one successful script before notebook setup |
| A2. Import and locate packages | Standard library versus installed package; book imports; install versus import | Minimum of §6 moved before first package use |
| A3. Read basic Python | Assignment, calls, types, strings, lists/dicts, loop, short `if` | §§3–5; retain Python-specific indexing even for R readers |
| A4. Inspect a familiar TSV | Shape, types, IDs, one filter, explicit export | Core of §7; end sitting A with a checked small result |
| B1. Read biological records | First record, iterator, per-read summary | §8; Biopython is the main parser, pysam recognition only |
| B2. Save one plot | One histogram using seaborn on matplotlib axes | §9; no need to teach the same histogram twice |
| B3. Run, adapt, diagnose | Complete supplied script, read-2 adaptation, full tracebacks, fresh process | §10; end sitting B with TSV, PNG, and a successful rerun |
| Extension | Cells/notebooks, GTF comparison, many-file concatenation, cluster wrapper | Keep GTF prominently available; mark state-dependent tasks and cluster work explicitly |

Keep the package sources and managers well covered, as Austin requested,
but make their compact comparison a reference beside the installation
lesson. It should not delay the first useful table for several screens.
Polars needs recognition and one example here; move the five-task
pandas/Polars syntax table to Chapter 18 or 35. Likewise, keep the
bio-package catalog short and avoid importing every named package.

Plotting belongs in the minimum route because the outcome promises a
PNG. The current route skips §9 and implies §5 can be skipped after R,
even though the supplied script uses Python collections and loops.
Label only genuine extensions as optional; account for every prerequisite
of the advertised chapter check.

The final check should verify more than file existence: successful fresh
script execution; TSV header and 50,000 data rows for the default input;
the printed summary with its defined metrics; a visibly correct PNG;
and the feature-count comparison if readers take that extension. Keep
the expected 35.21 and 40.25 values after their definitions are settled.

## Resolve the reference and production details

- **Package table:** add a “role” column. `venv` creates environments;
  `module load python` selects site software; neither is a package
  installer equivalent to pip or Pixi. Explain install once per
  environment versus import in each fresh process. Define distribution
  name versus import name rather than insisting that all modules are
  `.py` files or all packages are installed folders. PyPI distributions
  can include compiled extensions and command-line programs.
  [Python packaging terminology](https://packaging.python.org/en/latest/discussions/distribution-package-vs-import-package/).
- **Environment size:** keep dated/platform-specific measurements and
  compare the same package sets. `find .pixi -type f` is a regular-file
  count, not a site's definitive inode/quota measurement. The notebook
  dependency decision should follow the chosen teaching workflow;
  file count alone should not make required examples fail.
- **Figures:** retain the five proposed explainers. Use `ref` for the
  GTF/reference annotation, as the theme requires; it is currently
  grouped with blue input data. The “other interpreter” box may have
  its own packages, so label it as a different installation rather
  than a universally empty system Python. Put interpreter and kernel
  selection on the corresponding arrows. Keep quality conversion's
  mechanism for Chapter 15 and avoid implying a performance ranking
  from the single Biopython/pysam timing.
- **Downloads and paths:** Chapter 10 now embeds supplied scripts; its
  supposed unresolved `jobs-url` is stale. Prefer the same copy/save
  convention for this short script, and use a pinned book-data URL
  only for fixtures that need distribution. Show creation of required
  scratch/output directories. Use ordinary prompt-free Python blocks,
  plus one captured REPL session for recognizing `>>>`.
- **Author execution:** resolve the Python engine before promising
  executed chunks. The series proposes knitr plus reticulate; if
  adopted, select the book Python before initialization and include
  the required R-side package. A Jupyter engine instead needs an
  explicit kernel/environment setup. Neither is established by
  installing pandas alone. Keep author-render fixtures inside the repo
  with provenance/checksums, rather than reading the author's mutable
  home project or downloading during ordinary renders.
- **Publishing:** the current workflow installs Quarto only and says
  no chapter executes code yet. Test the agreed engine in a clean
  render and deliberately refresh frozen results after external data
  or script changes; `freeze: auto` does not track all such inputs.
  This is an author prerequisite, not another reader setup lesson.
  [Quarto execution and freeze](https://quarto.org/docs/projects/code-execution.html#freeze).
- **Further reading:** choose 3–6 annotated entries. Prioritize the
  official Python tutorial, packaging guide, pandas introduction,
  Biopython tutorial, and matplotlib gallery; add notebook guidance
  if that route stays prominent. Software papers can support citations
  without all becoming required further-reading entries. Keep the
  existing scite/DOI verification task for bibliography additions.

## Recommendations on the open questions

| Question | Recommendation |
|:---------|:---------------|
| Script number | Keep provisional `05_read_quality.py`, aligned with Chapter 12's `04`; explain it is another analysis script, not automatically a step in `run_all.sh`. |
| R/Python comparisons | Independent language chapters with a small task-equivalence table and margin notes. Match concepts; do not force identical domain exercises or missing-value behavior. |
| Adding packages | Required dependencies in the tagged locked environment; one isolated optional `pixi add` exercise. |
| seaborn / IPyKernel | Choose the conda package variant after verifying the actual plot works; retain IPyKernel whenever `# %%` Interactive Window work is required. |
| REPL prompts | One captured prompt-bearing transcript; prompt-free code everywhere readers copy and run. |
| Render data | Small pinned/checksummed repository fixtures with a regeneration script; no dependence on the author's home folder. |
| Polars | Recognition here; detailed syntax and performance later. |
| pandas 3 | Teach the tested version and useful `.loc` habits; keep migration history in a short aside. |

These are advisory choices, not changes to the book's decisions or source
plan. The main outline and misconception registry can be reconciled when
the plan is accepted, as the repository instructions prescribe.

## Verification and remaining limits

I read the existing local project files without changing them. The
metadata sheet is currently 4 × 4, the read-count table 2 × 8, and the
GTF has 600 feature rows with the five advertised counts. That mixed
state itself supports treating input state explicitly rather than
inferring it from chapter order.

I independently checked the FASTQ with a bounded standard-library pass
after verifying its four-line layout: 50,000 records, all 101 bases,
the advertised first read ID and first ten qualities, arithmetic mean
quality 35.212136…, and the two GC definitions above. This review-only
calculation verifies the fixture's numbers; it is not a recommendation
to teach a handwritten FASTQ parser. I compared SeqKit 2.14.0 output
and reproduced the out-of-workspace Pixi failure without installing
or updating an environment.

The available general-purpose Python has pandas 2.2.3, NumPy 2.2.5,
and Python 3.13.2. I used it for the default missing-count dtype,
leading-zero inference, four-row filter, keyword `round`, and float
probe checks. I verified pandas 3's string dtype, copy-on-write, and
nullable-integer behavior against official documentation; I did not
reproduce the plan's complete augmented pandas 3.1.1 environment.
Its recorded versions and timings remain the plan author's captures.

No cluster connections, Windows/WSL or VS Code interaction, package
installations, bibliography additions, or finished-script implementation
were performed. Retain those capture tasks, with particular attention
to kernel selection, a complete fresh-process script run, the chosen
engine's clean render, and identical metric definitions in comparisons.
