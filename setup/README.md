# setup/

Files readers download, and the inputs of the catch-up script
`bioinf-computing-setup.sh` (plan: `plans/book_folder_setup.md`).

| Path | What |
|:-----|:-----|
| `pixi.toml`, `pixi.lock` | the book environment (Chapter 2) |
| `manifest.tsv` | every file the script downloads: where it lands, its URL, its MD5, and the first chapter that needs it there |
| `snapshots/chNN/` | the files a chapter writes or changes, as they are at the end of chapter NN; in place from the start of the next chapter. Paths are relative to `~/bioinf-computing`; `_shared/` is `~/bioinf-computing-shared/references/yeast_R64-1-1_test/` |
| `snapshots/index.tsv` | every snapshot and practice file, its target, and how it is checked against the chapter that writes it |
| `practice/share.sh` | Chapter 5's block that makes `~/bioinf-computing/practice/share/` (and `practice/where.sh`); the script runs it |

What goes in a snapshot: the state after a chapter's main text, plus an
exercise only when later main text needs it (Chapter 1, exercise 1:
read 2; Chapter 7, exercise 1: `ch07/bin/count_lines.sh`, from Chapter
8's fallback block). Files are stored as the book renders them (no
`{{< var >}}` shortcodes, no `# <n>` annotation markers).

Checks, from the book folder:

    make check-setup        # Rscript tests/check-setup.R

Each snapshot must equal the chapter's code block with the same
`filename=`, or (for files the chapters change only in part) match the
MD5 the chapter prints, or what its `printf` lines write. Every MD5 in
`manifest.tsv` must match `data/README.md`. Edit a chapter block and
its snapshot together.

Code: MIT (`LICENSE-CODE`).
