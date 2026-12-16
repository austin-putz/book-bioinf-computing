# setup/

Files readers download, and the inputs of the catch-up script
`bioinf-computing-setup.sh` (plan: `plans/book_folder_setup.md`).

| Path | What |
|:-----|:-----|
| `pixi.toml`, `pixi.lock` | the book environment (Chapter 2) |
| `env-versions.tsv` | the MD5s of every `pixi.toml` + `pixi.lock` pair the book has published; the last row is the current pair. A reader's pair that matches an older row (both files) is replaced, with `.bak` copies |
| `bioinf-computing-setup.sh` | the catch-up script: `bash ~/bioinf-computing-setup.sh N` builds what chapter N needs (from a clone: `bash setup/bioinf-computing-setup.sh N`, which uses these files instead of downloading them) |
| `manifest.tsv` | every file the script downloads: where it lands, its URL, its MD5, and the first chapter that needs it there |
| `snapshots/chNN/` | the files a chapter writes or changes, as they are at the end of chapter NN; in place from the start of the next chapter. Paths are relative to `~/bioinf-computing`; `_shared/` is `~/bioinf-computing-shared/references/yeast_R64-1-1_test/`, `_ensembl116/` the `yeast_R64-1-1_ensembl116/` beside it (Chapter 20) |
| `snapshots/index.tsv` | every snapshot and practice file, its target, and how it is checked against the chapter that writes it |
| `practice/share.sh` | Chapter 5's block that makes `~/bioinf-computing/practice/share/` (and `practice/where.sh`); the script runs it |

What goes in a snapshot: the state after a chapter's main text, plus an
exercise only when later main text needs it (Chapter 1, exercise 1:
read 2; Chapter 7, exercise 1: `ch07/bin/count_lines.sh`, from Chapter
8's fallback block). Files are stored as the book renders them (no
`{{< var >}}` shortcodes, no `# <n>` annotation markers).

Checks, from the book folder:

    make check-setup                    # Rscript tests/check-setup.R
    HOME=$(mktemp -d) bash tests/catchup/run.sh 9   # one chapter, in a throwaway home
    bash tests/catchup/states.sh        # readers' existing states

`run.sh N` runs the script, then `tests/catchup/chNN.sh` (chapter N's
commands that use what the script built), then the script again, which
must change nothing. CI (`.github/workflows/catchup.yml`) runs every
chapter on Ubuntu, the state tests, and chapters 3 and 10 with macOS's
`/bin/bash` 3.2. The script's `SETUP_URL`, `TESTDATA_URL`, `ENSEMBL_URL`, and
`PIXI_VERSION` must match `_variables.yml` (`make check-setup` checks).

Each snapshot must equal the chapter's code block with the same
`filename=`, or (for files the chapters change only in part) match the
MD5 the chapter prints, or what its `printf` lines write. Every MD5 in
`manifest.tsv` must match `data/README.md`. Edit a chapter block and
its snapshot together.

## Adding a chapter

When chapter N is drafted (the script knows up to `LAST_KNOWN` = N):

1. Give chapter N its Before-you-start callout, ending "Skipped ahead?
   On the laptop: `bash ~/bioinf-computing-setup.sh N`
   (@sec-book-setup-skipping)".
2. Put the files chapter N writes or changes in `snapshots/chNN/` (and
   rows in `snapshots/index.tsv`); add any new downloads to
   `manifest.tsv` (and `data/README.md`). A chapter that adds nothing
   needs no snapshot.
3. Raise `LAST_KNOWN` to N+1. Snapshots and manifest rows are picked
   up by number; add a `[ "$STATE" -ge N+1 ]` step only for what a copy
   cannot do (a new folder, making one read-only, running a script).
4. Add `tests/catchup/chNN+1.sh`: commands from chapter N+1 that use
   what the script built. Add it to CI's chapter list in
   `.github/workflows/catchup.yml`.
5. If the chapter changes `pixi.toml` or `pixi.lock` (new packages),
   add a row for the new pair at the end of `env-versions.tsv`
   (`make check-setup` fails otherwise).
6. `make check-setup`, then `HOME=$(mktemp -d) bash tests/catchup/run.sh N+1`.

`tests/check-setup.R` fails when a chapter below `LAST_KNOWN` has no
callout or no `tests/catchup/` file.

Code: MIT (`LICENSE-CODE`).
