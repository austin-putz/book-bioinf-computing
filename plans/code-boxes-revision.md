---
title: "Code boxes: revising the written chapters"
subtitle: "Temporary guide, one chapter at a time. Delete it when every row of the status table is committed."
date: 2026-12-12
---

## Why this exists

On 2026-12-11 and 2026-12-12 Austin and Claude changed how code is
shown in the series. Three new subsections of
`../book-bioinf-theme/STYLE-GUIDE.md` §6 hold the rules:

1. **Commands and their output**: a reader must always see which
   command printed which output (split boxes or transcript boxes).
2. **Comments in code**: a short comment above a command says what it
   and its flags do, written for a new student who has forgotten the
   earlier chapters. No code annotations.
3. **Where functions come from**: R comments name the package the
   first time; `library()` shown; `::` only for clashes and one-off
   calls; Python keeps the module in front of the function.

New chapters follow the STYLE-GUIDE directly. Chapters written before
then (1–16, Appendices A and B) need their code boxes revised once.
**Chapter 15 is done and is the worked example:** every rule below is
shown with a before and an after from it. Read the three STYLE-GUIDE
subsections first; this guide does not repeat them, it shows how to
apply them.

## Prompt to start a session

> Revise Chapter N's code boxes following
> `plans/code-boxes-revision.md`. Draft the changes, render the
> chapter, check it in the browser, run `make check`, and stop for my
> review before committing.

One chapter per session. Austin reviews each chapter before it is
committed.

## Steps for one chapter

1. **Read** the three STYLE-GUIDE subsections and this guide's
   examples. Read the chapter's code boxes *with the text around
   them*: a comment must not repeat the sentence right above the box.
2. **Output layout.** For every box with several commands followed by
   one `.console` box, decide (examples A, B):
   - only the last command prints, or none: leave it as it is;
   - several commands print and belong together: a transcript;
   - the text belongs between them, or one output is long (over ~15
     lines): split into one command box and one output box each.
3. **Comments** (example C): add them where a new student needs them.
   When in doubt, comment.
4. **Annotations** (example D): every `# <1>` and its numbered list
   becomes comments. What does not fit in a short comment moves into
   the text after the box. Fix any text that refers to annotation
   numbers.
5. **Packages** (examples E, F): name the package in the R comment
   the first time; show `library()` in the first R box of a section or
   tab a reader could run alone; remove `::` except for clashes and
   one-off calls; check the Python imports.
6. **Script files** (example G): the reader's scripts (`src/…`) get
   the same comments. If the script has a catch-up snapshot
   (`setup/snapshots/index.tsv`, type `block`), copy the chapter's
   block into the snapshot.
   **Exception: a script whose MD5 is printed or checked elsewhere**
   (an `md5` row in `index.tsv`, a checksum in shown output or in
   `tests/catchup/`) stays exactly as it is, comments included:
   adding a line changes its checksum in every chapter that shows it.
   Example: `src/01_count_reads.sh` in Chapter 3 (MD5 `76fa8eb6…`,
   shown in Chapters 3, 4, 5 and 8). Its line-by-line explanation
   lives in the chapter that teaches it (Chapter 8).
7. **Check:**
   - `quarto render chapters/NN-slug.qmd`;
   - in the browser: every transcript has the right number of commands
     and output boxes, no command is recolored by an output line, no
     comment wraps (tab boxes are narrower: ~62 characters);
   - `make check` passes;
   - for each changed script, the code is identical once comments are
     removed (see example G).
8. **Stop for Austin's review.** After approval, commit the chapter
   (and any snapshot) as one commit, and update the status table.

### Guardrails

- **Change code boxes only**, plus the text beside them that referred
  to annotation numbers or now repeats a comment word for word.
- **Never invent or edit output.** A combined `.console` box is split
  by matching each line to the command that printed it. If that is not
  certain (two commands print similar lines), re-run the commands to
  capture the real output, or ask Austin.
- **Scripts change only in comments.** No refactoring "while here".
- Prompts appear only in transcript boxes; plain boxes keep no `$`.
- Cluster names, accounts, and folders stay placeholders
  (`<project>`, `<user>`), as everywhere in tracked files.

## Examples from Chapter 15 (before and after)

### A. Several commands that print: a transcript

Before: three commands, two of them print, and all their output is in
one box below. A beginner cannot tell that `3838` came from `wc`.

````markdown
```{.bash filename="Terminal (laptop)"}
gzip -dc data/ref/genome.fa.gz > ch15/genome.fa
head -n 2 ch15/genome.fa
wc -l < ch15/genome.fa
```

```{.console}
>I
CCACACCACACCCACACACCCACACACCACACCACACACCACACCACACCCACACACACA
3838
```
````

After: one transcript box, each command followed by its own output,
with comments. Copy all copies the commands and comments, without
prompts or output.

````markdown
```{.bash .transcript filename="Terminal (laptop)"}
$ # -d: decompress; -c: to the screen, which > sends into a file
$ gzip -dc data/ref/genome.fa.gz > ch15/genome.fa
$ head -n 2 ch15/genome.fa
>I
CCACACCACACCCACACACCCACACACCACACCACACACCACACCACACCCACACACACA
$ # -l: count lines; < feeds the file in, so no file name is printed
$ wc -l < ch15/genome.fa
3838
```
````

`head` has no comment: readers have used it since Chapter 1, and the
text says what the two lines are. A command broken over two lines continues
with `> ` (R: `+ `). In R the transcript prompt is `> `, and its
title says where the lines are run:
`filename="R console (laptop): ch15/explore.R"`.

### B. Left as it is: only the last command prints

````markdown
```{.bash filename="Terminal (laptop)"}
mkdir -p ch15
# printf writes the text, each \n starting a new line; > saves it
printf '>s1 some description\nACGTNNacgt\nAC\n>s2\nGG\n' > ch15/toy.fa
cat ch15/toy.fa
```
````

One output, so nothing is ambiguous: the box stays plain, with its
`.console` box below. It still gets comments. (Chapter 15 had no box
that needed splitting; split when the text has something to say
between commands, such as a question to predict the next output.)

### C. Comments: flags, syntax, and long lines

Before: correct, but a reader must already know `-n -i`, `&&`, `-cv`,
`$` in a pattern, and `<( )`.

````markdown
```{.bash filename="Terminal (laptop)"}
printf '@read7/1\nACGT\n+\nIIII\n@read8/1\nACGT\n+\nIIII\n' > ch15/slash_1.fastq
printf '@read7/2\nTTTT\n+\nIIII\n@read8/2\nTTTT\n+\nIIII\n' > ch15/slash_2.fastq
pixi run seqkit seq -n -i ch15/slash_1.fastq > ch15/slash_1.ids &&
  pixi run seqkit seq -n -i ch15/slash_2.fastq > ch15/slash_2.ids && echo "both read"
grep -cv '/1$' ch15/slash_1.ids
grep -cv '/2$' ch15/slash_2.ids
cmp <(sed 's#/1$##' ch15/slash_1.ids) <(sed 's#/2$##' ch15/slash_2.ids) && echo "same IDs"
```

```{.console}
both read
0
0
same IDs
```
````

After:

````markdown
```{.bash .transcript filename="Terminal (laptop)"}
$ # Two toy files: reads 7 and 8, IDs ending in /1 and in /2
$ printf '@read7/1\nACGT\n+\nIIII\n@read8/1\nACGT\n+\nIIII\n' > ch15/slash_1.fastq
$ printf '@read7/2\nTTTT\n+\nIIII\n@read8/2\nTTTT\n+\nIIII\n' > ch15/slash_2.fastq
$ # -n -i: IDs only. && runs the next step only if this one worked
$ pixi run seqkit seq -n -i ch15/slash_1.fastq > ch15/slash_1.ids &&
>   pixi run seqkit seq -n -i ch15/slash_2.fastq > ch15/slash_2.ids && echo "both read"
both read
$ # -c: count lines; -v: that do NOT match; $: the end of the line
$ grep -cv '/1$' ch15/slash_1.ids
0
$ grep -cv '/2$' ch15/slash_2.ids
0
$ # Cut off /1 and /2 (sed), then compare the lists (cmp);
$ # <( ) hands a command's output to cmp as if it were a file
$ cmp <(sed 's#/1$##' ch15/slash_1.ids) <(sed 's#/2$##' ch15/slash_2.ids) && echo "same IDs"
same IDs
```
````

Things to copy from it:

- One comment covers a group (the two `printf` lines).
- The second `grep` has no comment: the one above covers it.
- Comments say what a command does, not what to notice in the output;
  that stays in the text after the box.
- In a transcript a comment is a prompt line holding only a comment
  (`$ # …`, R `> # …`). The theme shows it without a prompt or copy
  button.

### D. Annotations become comments

Before: numbered markers, and a list below the box. The reader looks
back and forth to match them.

````markdown
```{.bash filename="Terminal (laptop, writes the shared reference)"}
if (cd "$SHARED" && grep -q '  genome\.fa\.fai$' checksums.md5 &&
    md5sum -c --quiet checksums.md5 > /dev/null 2>&1); then          # <1>
  echo "already installed and checked: nothing to do"
else
  chmod u+w "$SHARED" "$SHARED/checksums.md5"                       # <2>
  cp -f ch15/stage/genome.fa ch15/stage/genome.fa.fai "$SHARED"/     # <3>
  grep -v -E '  genome\.fa(\.fai)?$' "$SHARED/checksums.md5" > ch15/stage/old.md5
  cat ch15/stage/old.md5 ch15/stage/new.md5 > "$SHARED/checksums.md5"  # <4>
  chmod a-w "$SHARED" "$SHARED"/*                                    # <5>
fi
(cd "$SHARED" && md5sum -c checksums.md5)                            # <6>
```

1. Installed means all of it: `checksums.md5` lists the index, and
   every file it lists passes. Then pasting the block again does
   nothing. A `genome.fa` alone, from an install cut short, or a stale
   `.fai`, does not count, and the rest of the block runs.
2. Writable for a moment: the folder, so files can be added, and
   `checksums.md5`, so it can be rewritten.
3. Both checked files, replacing any copy already there (`-f`: a
   read-only file in a writable folder is removed and copied again).
4. The old list without any `genome.fa` or `genome.fa.fai` line, then
   the two new lines: the list never holds an entry twice.
5. Read-only again, folder and files. Pasted at the prompt, this line
   runs even if a line above failed.
6. Every file in the folder against its checksum.
````

After: each note is a comment above its line; the parts too long for
a comment (items 1 and 5) are one short paragraph after the box.

````markdown
```{.bash filename="Terminal (laptop, writes the shared reference)"}
# Installed already? Only if the list names the index and every file
# it lists passes (--quiet, > /dev/null 2>&1: print nothing)
if (cd "$SHARED" && grep -q '  genome\.fa\.fai$' checksums.md5 &&
    md5sum -c --quiet checksums.md5 > /dev/null 2>&1); then
  echo "already installed and checked: nothing to do"
else
  # Writable for a moment: the folder, and the checksum list
  chmod u+w "$SHARED" "$SHARED/checksums.md5"
  # Copy both files in; -f replaces a read-only copy already there
  cp -f ch15/stage/genome.fa ch15/stage/genome.fa.fai "$SHARED"/
  # The old list without its genome.fa lines (-v: lines NOT matching),
  # then the two new lines: no file is ever listed twice
  grep -v -E '  genome\.fa(\.fai)?$' "$SHARED/checksums.md5" > ch15/stage/old.md5
  cat ch15/stage/old.md5 ch15/stage/new.md5 > "$SHARED/checksums.md5"
  # Read-only again, folder and files (a-w: no one may write)
  chmod a-w "$SHARED" "$SHARED"/*
fi
# Check every file in the folder against its checksum
(cd "$SHARED" && md5sum -c checksums.md5)
```

Installed means all of it: a `genome.fa` alone, from an install cut
short, or a stale `.fai`, does not count, and the rest of the block
runs. If both files are installed and pass, pasting the block again
does nothing. Pasted at the prompt, the last `chmod` runs even if a
line above failed.
````

Comments indent with the code they explain. A command broken with `\`
gets its comments above the whole command: bash allows no comment
between the broken lines.

### E. R: name the package, show `library()`

Before: `library()` is there, but nothing says that `distinct()` and
`anti_join()` come from dplyr and `read_tsv()` from readr.

````markdown
```{.r filename="ch15/explore.R"}
library(readr)
library(dplyr)
gtf_names <- read_tsv("data/ref/genes.gtf.gz", comment = "#", col_names = FALSE,
                      show_col_types = FALSE) |>
  distinct(name = X1)
fai_names <- read_tsv("data/ref/genome.fa.fai", col_names = FALSE,
                      show_col_types = FALSE) |>
  distinct(name = X1)
anti_join(gtf_names, fai_names, by = "name")
```
````

After: each function's package the first time it appears; the second
`read_tsv()` and `distinct()` need no label.

````markdown
```{.r filename="ch15/explore.R"}
library(readr)
library(dplyr)
# read_tsv() (readr): read the GTF; # lines skipped. No header,
# so the columns are X1, X2, ...; |> passes the table on
gtf_names <- read_tsv("data/ref/genes.gtf.gz", comment = "#", col_names = FALSE,
                      show_col_types = FALSE) |>
  # distinct() (dplyr): each name in X1 once, as column "name"
  distinct(name = X1)
# The genome's names, from its index
fai_names <- read_tsv("data/ref/genome.fa.fai", col_names = FALSE,
                      show_col_types = FALSE) |>
  distinct(name = X1)
# anti_join() (dplyr): GTF names with no match in the genome
anti_join(gtf_names, fai_names, by = "name")
```
````

This box is inside an R/Python tabset, so its comments stay under ~62
characters.

### F. R: `library()` in a section's first box

Before: the first R box of §5 used Biostrings without loading it (it
was loaded in §2), and its output was in one box below.

````markdown
```{.r filename="ch15/explore.R"}
at <- readQualityScaledDNAStringSet("ch15/at_quality.fastq")
length(at)
width(at)
multi <- try(readQualityScaledDNAStringSet("ch15/multi.fastq"))
```

```{.console}
[1] 2
[1] 4 4
Error in .Call2("read_fastq_files", filexp_list, nrec, skip, seek.first.rec,  : 
  reading FASTQ file ch15/multi.fastq: "+" expected at beginning of line 3
```
````

After: a reader who starts at §5 can run it as it stands. Bioconductor
packages print a page of messages, so `library()` goes inside
`suppressPackageStartupMessages()`; it prints nothing, so the outputs
are unchanged.

````markdown
```{.r .transcript filename="R console (laptop): ch15/explore.R"}
> suppressPackageStartupMessages(library(Biostrings))
> # readQualityScaledDNAStringSet() (Biostrings): read a FASTQ
> at <- readQualityScaledDNAStringSet("ch15/at_quality.fastq")
> length(at)
[1] 2
> width(at)
[1] 4 4
> # try(): show the error, but go on with the rest of the file
> multi <- try(readQualityScaledDNAStringSet("ch15/multi.fastq"))
Error in .Call2("read_fastq_files", filexp_list, nrec, skip, seek.first.rec,  : 
  reading FASTQ file ch15/multi.fastq: "+" expected at beginning of line 3
```
````

`length()` and `try()` are base R: no package label. `width()` was
labeled "(Biostrings)" in §2, close enough not to repeat. A box that
only continues an earlier one, such as §3's
`subseq(genome[["I"]], …)` (it uses the `genome` read in §2), needs
no `library()`; the text says where `genome` came from.

**`::` in other chapters.** Chapter 16 writes `pkg::fun()` about 30
times. Keep `::` only for a name two loaded packages share
(`dplyr::select()` and `AnnotationDbi::select()`, with a comment
saying why) or a single call to a package the chapter does not load
(`knitr::kable()`); otherwise load the package and label the function
in a comment.

**Python** already follows the rule in Chapter 15:
`from Bio import SeqIO` then `SeqIO.parse()`, `import pandas as pd`
then `pd.read_csv()`. A box that adds to a script already started
imports only what is new (`import math`).

### G. Script files: annotations become comments; code untouched

Before, in `src/07_check_fastq.sh` (twelve markers, and a list of
twelve notes after the script):

````markdown
      stats=$(seqkit stats -T "$fq" | awk -F'\t' 'NR == 2 { print $2 ":" $4 ":" $6 }')  # <6>
````

with note 6 below the script: "`seqkit stats` exits 0 even on broken
files, so the script reads its columns instead: format `FASTQ`, more
than 0 reads, no read with 0 bases."

After: the note is a comment above the line, and the list is gone.

````markdown
      # stats exits 0 even on broken files, so read its columns instead:
      # format, number of reads, shortest read, as FASTQ:reads:shortest
      stats=$(seqkit stats -T "$fq" | awk -F'\t' 'NR == 2 { print $2 ":" $4 ":" $6 }')
````

The script also got comments for syntax a reader may have forgotten:
`set -euo pipefail`, `trap … EXIT`, `${1:-default}`, `<<<`,
`${#failed[@]}`, `{ … } 2>&1 | tee`. Then:

1. Copy the chapter's block into its snapshot
   (`setup/snapshots/ch15/src/07_check_fastq.sh`); `make check`
   fails until they match.
2. Prove only comments changed: strip comment lines and old `# <n>`
   markers from the committed and the new script, and diff them. For
   Chapter 15 the diff was empty.

## Status

| Chapter | Annotations | Notes | Status |
|---|---|---|---|
| 1 Orientation | 2 | | **committed** |
| 2 Book setup | 0 | | **committed** |
| 3 Organizing projects | 12 | snapshots | **committed** |
| 4 Getting help | 0 | | **committed** |
| 5 Shell basics | 5 | snapshots | **committed** |
| 6 Text tools | 0 | 68 boxes | **committed** |
| 7 Linux system | 17 | | **committed** |
| 8 Shell scripts | 31 | 88 boxes; scripts with snapshots | **committed** |
| 9 Working remotely | 0 | 73 boxes; no snapshots | **committed** |
| 10 HPC and SLURM | 19 | job scripts with snapshots | **committed** |
| 11 Language landscape | 10 | Makefile explained in text, not comments (keeps `Makefile:2` and the figure true) | **committed** |
| 12 R essentials | 18 | `::` lesson kept; script settings comments moved above their lines (they wrapped) | **committed** |
| 13 Python essentials | 10 | traceback line numbers re-captured (`scripts/ch13_values.py`) and figure updated; script-file boxes keep one output box | **committed** |
| 14 Tabular data | 34 | R boxes as transcripts, Python file boxes keep one output box; library() calls wrapped in suppressPackageStartupMessages(); script header comments rewrapped | **committed** |
| 15 FASTA and FASTQ | 0 | the worked example; audit 2026-12-13: script comments rewrapped, run output re-captured (its printed script MD5 was stale) | **committed** |
| 16 SAM, BAM, CRAM | 0 | 10 transcripts; only 4 `pkg::fun()` (GRanges, IRanges: now plain, Rsamtools loads them); §9(f) split (only the conversion's output is shown); run_all.sh given Chapter 8's comments; script header comments rewrapped; snapshots and ch16_values.R/.py synced | **committed** |
| Appendix A Cluster sites | 1 | the one box (code-server extensions to project storage): annotation became comments; the Nova path note moved into the text after the box, "no VS Code session running" into the sentence before it | **committed** |
| Appendix B Software | 0 | about 24 boxes, comments only; flag explanations moved from the text into comments; samtools text corrected (flagstat prints nothing, its counts go to a file); `scripts/appB_cards.sh` now runs flagstat on the minimap2 SAM, as the card shows (output re-checked, unchanged) | **committed** |

Annotation counts are the `# <n>` markers as of 2026-12-12.
"Snapshots": the chapter has rows in `setup/snapshots/index.tsv`;
a changed block must still match (`make check`).

## When every row is committed

Delete this file (and its `.html`), and remove its line from
`CLAUDE.md` (*Files in this folder*). The STYLE-GUIDE stays the rule
for every chapter written after this.
