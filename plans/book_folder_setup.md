---
title: "One book folder, catch-up script, and Before-you-start callouts"
subtitle: "Book-wide plan · agreed in discussion 2026-11-27 · not started"
date: 2026-11-27
---

## Why

Readers skip around. A reader with Linux experience may skip most of
Part II and land in Chapter 10, which needs work from Chapters 1, 2, 3,
8, and 9 to already exist on disk. That reader hits `No such file` at
step one. The book handles this here and there now (Chapter 3's
"Missing a file?" tip, Chapter 8's "paste the setup block from Chapter
5"), but not as a system.

Two kinds of prerequisite:

- **Know**: concepts (`cd`, `$PATH`, `set -euo pipefail`). Links back
  are enough.
- **Have**: files, the environment, aliases on disk. Links do not help;
  readers need something to run. This is the main problem.

We cannot know what a reader has run, so every chapter from 3 on gets a
way to catch up in one command.

## Decisions (agreed 2026-11-27)

Recorded in `CLAUDE.md` (book) and `../CLAUDE.md` (series naming rule).

1. **One book folder**, `~/bioinf-computing/`, replaces the separate
   `~/bioinf-computing-chNN` scratch folders:

   ```
   ~/bioinf-computing/            book folder = pixi workspace = project
   ├── pixi.toml  pixi.lock  .pixi/
   ├── data/ src/ results/ logs/ jobs/ …   the project (Ch 3, 8, 10)
   ├── ch01/ ch03/ … ch10/        practice, one per chapter (two digits)
   └── practice/                  practice files several chapters reuse
                                  (Chapter 5's share/ moves here)
   ```

2. **Shared references stay outside**, renamed
   `~/bioinf-computing-shared/` (was `~/bioinf-shared/`). Outside on
   purpose: Chapter 3 teaches that references live outside any one
   project. `data/ref` links to it, as now.
3. **Every reader-facing name carries `-computing-`**: other books use
   `bioinf-<topic>-…` on the same machine.
4. **Catch-up script `bioinf-computing-setup.sh N`**: one script, the
   chapter number as argument; builds everything Chapter N needs.
5. **"Before you start" callout** at the top of every chapter from 3 on,
   with *Know* and *Have* lists and the script line. A new callout type
   in the theme.
6. **Chapter 2 explains it all** in one section; later callouts link
   there. No separate appendix.
7. **Location by link, not by variable.** The book always writes
   `~/bioinf-computing`. A reader who wants the folder elsewhere makes
   it there and links `~/bioinf-computing` to it. No `$VAR` in book
   code.
8. **On clusters, always the link**: the real folder in `/work/…` or
   `/project/…`, with `~/bioinf-computing` linking to it, so laptop
   and cluster commands read the same. A pitfall callout in Chapter 10
   reminds readers the files live on work/project storage (quota,
   purge rules), not in home.
9. **No companion repo.** Snapshot files live in this repo under
   `setup/`, served from the same place as `pixi.toml`.
10. **Assume some readers clone the book repo** (contributors, Austin on
    other machines). The clone is `book-bioinf-computing/`, a different
    name from the reader's `~/bioinf-computing/`, so both can sit in
    `~`. The script must work from a clone too (see below).

## The layout change

### Effects on the book

| Where | Change |
|---|---|
| Ch 1 | Makes `~/bioinf-computing/ch01/` (was `~/bioinf-computing-ch01`). This is the first time the book folder appears, so the "want it somewhere else? make it there and link it" tip goes here (short), with the full story in Ch 2. |
| Ch 2 | `mkdir -p ~/bioinf-computing` already exists from Ch 1; pixi files go into it. New section "Skipping ahead" (below). Cluster install uses the link. |
| Ch 3 | `tree` output now shows `ch01/ … practice/`. Add one sentence: chapter folders are a book convenience; a real project has none. Moving the FASTQs becomes `mv ch01/*.fastq.gz data/raw/`. `bioinf-shared` → `bioinf-computing-shared`. |
| Ch 5 | `share/` becomes `~/bioinf-computing/practice/share/`. Home listing (`bioinf-computing bioinf-computing-ch01 …`) becomes a listing of the book folder. |
| Ch 6 | Bonus: pixi finds `pixi.toml` in parent folders, so `pixi run` works from inside `ch06/`; the "stay in the project folder" workaround may go (verify first). |
| Ch 7, 8 | Read `practice/share/`, no longer another chapter's scratch folder. |
| Ch 8 | `git init` on the project: `.gitignore` gets `ch[0-9][0-9]/` and `practice/`. |
| Ch 9 | rsync to the cluster also leaves out `/ch[0-9][0-9]/` and `/practice/` (anchored at the project root with a leading `/`, so only the top-level folders match), beside the existing `.pixi`, `results`, `logs`. Keep the teaching example for a **fresh** destination; add a short path for **updating an existing cluster copy** (e.g. one the script made): dry run first, and leave the cluster's `.git/` alone (`--exclude /.git/`) so two repositories never mix; leave out `data/ref` when the cluster already has its own valid link. Cluster side becomes `~/bioinf-computing` via the link; the `/work/<group>/<netid>/…` paths shrink to the one place the link is made. Shared references → `bioinf-computing-shared`. |
| Ch 10 | `../bioinf-computing-ch10` → `ch10/` inside the book folder (same storage, so the reason it sat beside the project goes away). Paths become `~/bioinf-computing`. New pitfall callout: the link points at work storage. Staging job reads `results/read_counts.tsv`: in the *Have* list, and the script makes it. "More data for the array" downloads three runs on the **laptop** and rsyncs them: label it a two-machine step and add a cluster-only route (the same `curl` loop run in the cluster project) for readers who work only there. Ch 10 also revises `src/01_count_reads.sh`, `reads.tsv`, `samples.tsv`, `checksums.md5`: a `ch10/` snapshot. |
| All | Path text in captured outputs (`/home/you/bioinf-computing-ch04/…` → `/home/you/bioinf-computing/ch04/…`): mechanical. `ls`, `tree`, `du` outputs whose shape changes: re-capture. |

Old-path counts (2026-11-27, `bioinf-computing-chNN`, `bioinf-shared`,
cluster project paths): Ch 1: 6, Ch 2: 9, Ch 3: 27, Ch 4: 17, Ch 5: 62,
Ch 6: 107, Ch 7: 30, Ch 8: 75, Ch 9: 26, Ch 10: 22; plus `share/` in
Ch 5–9 (74 lines). Plans `chapter_01`–`chapter_13` and their checks
also use the old paths; update the agreed plans for 11–13 before
drafting those chapters.

### The link

For a reader who has **no** `~/bioinf-computing` yet (the choice is
made in Chapter 1, before the folder exists):

```bash
mkdir -p ~/Documents/bioinf-computing
ln -s ~/Documents/bioinf-computing ~/bioinf-computing
```

`ln -s TARGET EXISTING_FOLDER` makes the link **inside** the folder
(`~/bioinf-computing/bioinf-computing`), so this only works when
`~/bioinf-computing` does not exist (Codex review, reproduced). The
script handles every starting state; the book shows the commands for
the first only:

| `~/bioinf-computing` is… | Script does |
|---|---|
| absent | makes `<dir>/bioinf-computing` (or `~/bioinf-computing` without `--dir`), links if `--dir` given |
| a real folder, no `--dir` | uses it |
| a real folder, `--dir` given | `✗`: will not move your files; prints the deliberate move (`mv`, then `ln -s`) |
| a link to a valid folder | uses it; `--dir` not needed on later runs (if given and different: `✗`) |
| a dangling link | `✗`: shows where it points and how to fix or remove it |
| a book clone (contains `_quarto.yml`), through a link or not | `✗`: refuses |

- `--dir` is the **existing parent**; the script prints the full path
  it will use (`/work/<group>/<netid>/bioinf-computing`) before
  writing anything, and checks the resolved target, not the link.
- Recommend home. Warn against synced folders: macOS iCloud "Desktop &
  Documents", OneDrive, Dropbox (they try to sync `.pixi/`, thousands of
  files, and the FASTQs), and WSL's `/mnt/c/…` (very slow).
- Through the link, `pwd` prints `/home/you/bioinf-computing` (bash
  keeps the link path), `pwd -P` the real place: one sentence, linking
  to Chapter 7's links section.
- Inside `pixi run`, `pwd` prints the **real** path, not the link
  (checked on the Mac, the three clusters, and Ubuntu 26.04,
  2026-11-27): captured outputs from `pixi run` will show the real
  location; say so once.
- Pitfall: `rm -r ~/bioinf-computing/` (trailing slash) follows the
  link (checked 2026-11-27). On macOS (GNU and BSD `rm`) it deleted the
  **whole real folder** and left a dangling link; on Linux (Nova,
  Ceres, Atlas, Ubuntu 26.04) it deleted the folder's **contents** and
  failed with `Not a directory`, and `rm -rf` did the same silently.
  `rm ~/bioinf-computing` (no slash) removes only the link. The book
  demonstrates this on a throwaway link, never the real one.

## The catch-up script

### Getting and running it

```bash
curl -fL -o ~/bioinf-computing-setup.sh {{</* var setup-url */>}}/bioinf-computing-setup.sh
less ~/bioinf-computing-setup.sh          # read before you run
bash ~/bioinf-computing-setup.sh 10       # everything Chapter 10 needs
bash ~/bioinf-computing-setup.sh 10 --dir /work/<group>/<netid>   # first run elsewhere: makes the link
```

- Never `curl | bash`: the book teaches reading a script before running
  it.
- Always the full path `~/bioinf-computing-setup.sh`, so the line works
  from any folder. From a clone: `bash setup/bioinf-computing-setup.sh N`
  (shown separately, in `setup/README.md`).
- Downloading again **replaces** an older copy on purpose: the script
  must match the book version the reader is on. (Codex suggested a
  "safe path" for an existing file; not adopted, see the review notes.)
- Every callout names the machine: "on the laptop" or "on the cluster".

### Behaviour

- **A target state per chapter, not a replay.** `N` means "the state
  at the start of Chapter N": for each path, its **latest** version from
  chapters before N and its final location. The script works out that
  list first, then writes. So a clean catch-up to Chapter 9 installs
  Chapter 8's `src/01_count_reads.sh` directly (never Chapter 3's then
  "keeps" it), and the FASTQs go straight to `data/raw/`; from Chapter
  4 on, files already moved out of `ch01/` count as present (no second
  download into `ch01/`).
- **Check first, act only if missing.** Create, download, or install
  only what is not there. Safe to run again (idempotent).
- **Never overwrite the reader's files.** A file that exists but differs
  from the book's copy is kept, with a warning and the command to fetch
  the book's version beside it (e.g. `src/01_count_reads.sh.book`).
- **Blockers vs advisories.** A difference the chapter can live with
  (an edited script) is `!`. One it cannot (bad checksum, broken
  `data/ref` link, `pixi.toml` and `pixi.lock` that do not match, a
  missing file the chapter reads) is `✗`: files left as they are, the
  chapter marked blocked, a recovery command printed. Things needed
  only later in the chapter or only on another machine are advisories
  (`○`), so readers can tell whether they can start.
- **Downloads are verified before they land.** Download to
  `name.part`, check the checksum, then rename; an interrupted run
  leaves nothing half-written and can simply be rerun.
- **`.gitignore`:** if one exists, add nothing; report the missing
  rules and print the lines to add.
- **Report** at the end, one line per item:

  ```
  ✓ ~/bioinf-computing exists
  + downloaded pixi.toml, pixi.lock
  + pixi install --locked (2 min)
  ✓ data/raw/SRR6357070_1.fastq.gz  checksum OK
  ! src/01_count_reads.sh differs from the book's copy (kept yours)
  ○ ssh alias 'nova' not found  → needed in §10.4; Chapter 2, "Just enough SSH"
  ✗ data/raw/checksums.md5: SRR6357070_2 FAILED  → blocked; rerun after: rm data/raw/SRR6357070_2.fastq.gz
  ```

  `✓` already there, `+` done now, `!` kept yours, `○` advisory,
  `✗` blocked. Last line: "Ready for Chapter N" or "Blocked: fix the
  ✗ lines". Exit status non-zero only if any `✗`.

- **Three kinds of step:**

| Kind | Examples | Script |
|---|---|---|
| Fix | pixi itself (pinned to `pixi-version`, official installer as in Ch 2), book folder and link, `ch`/`practice/` folders, pixi environment, test data (with checksums), project files, `data/ref` link and `~/bioinf-computing-shared`, `.gitignore` (only if absent), `git init` and one commit of named files (only if not already a repo; see open questions), generated results a chapter reads (e.g. `results/read_counts.tsv` for Ch 10, by running the book's own `src/run_all.sh`), `PIXI_CACHE_DIR` on clusters | creates, downloads, installs |
| Check and point | bash ≥ 4 and GNU tools on a Mac, `~/.ssh/config` aliases, keys, VS Code, git name/email, an active conda/module environment that could shadow the book's tools (Ch 7) | checks; if missing prints the section to read |
| Know | concepts | nothing (callout's job) |

  **Startup files.** The script may add lines to `~/.bashrc` only the
  ones Chapter 2 adds (pixi's `PATH` line, via pixi's own installer;
  `PIXI_CACHE_DIR` on a cluster), each inside a marked block
  (`# >>> bioinf-computing >>>` … `# <<< bioinf-computing <<<`), only if
  absent, reported as `+`, so readers can see and remove them. It never
  touches SSH config or keys, Homebrew, or accounts.

### On a cluster (any cluster, not only the book's three)

Most readers' universities run their own cluster, so the script cannot
know site paths. It detects, it does not assume:

- **Is this a cluster?** A scheduler command on `PATH` (`sbatch`, also
  `qsub`/`bsub` for PBS/LSF sites, reported but not taught), or
  `--cluster` given. `$SLURM_JOB_ID` set means inside a job. On a
  cluster the script skips laptop-only checks (SSH aliases, keys, VS
  Code, laptop `rsync`/`tmux`).
- **Where does the book folder go?** On a cluster the first run needs
  `--dir <storage>`: home is small and the cache would fill it (Ch 2's
  pitfall). Without `--dir`, the script stops with a `✗` explaining
  what to look for in the site's docs: the large, backed-up-or-not,
  **not purged** project or work storage (often `/work`, `/project`,
  `/projects`, `/storage`, `/nfs/…`), never `/scratch` or `$TMPDIR`.
  The book's sites get their exact paths in Appendix A
  (`@sec-cluster-sites`).
- **Sanity checks on `--dir`:** exists and is writable; warns if the
  path contains `scratch` or `tmp` (purge), or if it is inside home;
  shows free space (`df -h`) and the quota command when one is known
  (`quota`, `lfs quota`, site tools), otherwise says "check your
  site's quota command".
- **Then:** makes the real folder in `--dir`, links
  `~/bioinf-computing` to it, sets `PIXI_CACHE_DIR=<dir>/pixi-cache`
  (marked block in `~/.bashrc`) before installing pixi, and installs.
- **Login node vs job.** `pixi install` is usually fine on a login node
  (10–54 s on the book's sites; 4.5 min on Ceres on 2026-11-27, so the
  script says "can take several minutes" first). If the site forbids
  it or it is slow, the message says to rerun the script inside the
  site's interactive session (Appendix A,
  `@sec-cluster-sites-interactive`), with `srun` as the SLURM example
  (Ch 10 already has a job for this).
- **Laptop with a cluster-style home** (no scheduler, small home): no
  special case; `--dir` is optional there.

Chapter 2's "Skipping ahead" section and Appendix A gain a short
"Your own cluster" checklist: find the storage, the quota command, the
interactive-session line, the site's rules on login nodes.

- **Runs on laptop and cluster.** On a cluster, `bioinf-computing-setup.sh 10`
  builds the project there directly, so a reader who skips Chapter 9's
  rsync still has it.
- **Runs on macOS's built-in bash 3.2** (a reader who skipped Chapter 1
  has no Homebrew bash): no associative arrays, no `mapfile`, no `${x,,}`.
  Uses only `curl`, `md5sum`/`md5` fallback, `tar`, `git`.
- **Detects the old layout** (`~/bioinf-computing-ch*`, `~/bioinf-shared`)
  and prints how to move it; moves nothing itself.
- **Prints its version** (the book release/commit it belongs to), so a
  mismatch with the book is visible.
- **Works from a clone.** Run as `bash setup/bioinf-computing-setup.sh N`
  inside `book-bioinf-computing/`, it uses the clone's `setup/` files
  instead of downloading. It refuses to use a folder containing
  `_quarto.yml` as the book folder, so a clone never becomes the
  reader's working folder by mistake.

### Files in `setup/`

```
setup/
├── pixi.toml  pixi.lock               (exist)
├── bioinf-computing-setup.sh
├── README.md                          what is here, how to test
├── practice/                          Ch 5's share/ contents (or the block that makes them)
└── snapshots/
    ├── ch03/  src/01_count_reads.sh, data/meta/…, data/raw/checksums.md5, README.md
    ├── ch08/  src/01_count_reads.sh (revised), 02_gtf_summary.sh, 03_transcript_biotypes.sh, run_all.sh, .gitignore, …
    └── ch10/  src/01_count_reads.sh (row check from the file list), reads.tsv/samples.tsv with four runs, checksums.md5 with eight lines, jobs/*.sbatch
```

Store a file only at the chapter where it is added or changed (the
`ch10/` set is for catch-up to Chapter 11 on). Big data is never
stored: downloaded from `testdata-url` and checked against the
checksums in `data/README.md`.

- **One source of truth per file.** Each snapshot file is the canonical
  copy; the chapter's code block with the same `filename=` is checked
  against it mechanically (a test extracts blocks by `filename=` and
  diffs them). Same for Chapter 5's practice block and
  `setup/practice/`. A fresh script run alone cannot catch a chapter
  block drifting from its snapshot.
- **One setup revision per book build.** `setup-url` points at `main`
  now; tag a release before the book is announced, and point
  `setup-url` at that tag, so script, snapshots, manifest, and
  `pixi.lock` all come from one fixed revision that matches the text.
- **From a clone**, the script finds its inputs by its own location
  (`$(dirname "$0")`), not the current folder, so
  `bash ~/src/book-bioinf-computing/setup/bioinf-computing-setup.sh 4`
  works from anywhere.

### Testing (CI)

A workflow job, matrix N = 3 … 10:

1. Fresh Ubuntu container: run `bioinf-computing-setup.sh N`; expect
   no `✗` (advisories `○` for SSH and the like are fine).
2. Run the commands that **use** each prerequisite (a short list per
   chapter in `tests/`), even when they sit deep in the chapter (e.g.
   Ch 10's staging job reads `results/read_counts.tsv`); expect
   success.
3. Run the script a second time: no change to the project or startup
   files; only `✓` plus the same advisories.

Separate state tests (preservation, not just clean installs):

- Chapter 3 → 4: FASTQs already moved from `ch01/` to `data/raw/`.
- Chapter 8 → 9 with an edited `src/01_count_reads.sh`: kept, `!`.
- An interrupted download (`.part` left) and a corrupt file: rerun
  recovers / `✗` with the recovery command, nothing overwritten.
- An existing `.gitignore` missing the `ch??/` rule: lines printed.
- An already-linked cluster-style folder and a `~/.bashrc` with an
  early `return`.

Plus one macOS runner with `/bin/bash` (3.2) for N = 3 and 10, the
snapshot-vs-chapter diff test, and one real cluster check by hand for
the transfer and job paths (`book_folder_setup_checks.md`, round 2).

## The "Before you start" callout

New theme callout (change in `book-bioinf-theme`, then copy into this
book; STYLE-GUIDE §3 gets a row; `example/callouts.qmd` gets a demo):

```markdown
::: {.callout-note .before-start icon=false}
## Before you start
**Know:** paths and `cd` (@sec-shell-basics-paths) · `set -euo pipefail`
(@sec-shell-scripts-strict) · SSH aliases (@sec-book-setup-ssh)

**Have:** the book folder with pixi; the project with its data and
`src/` scripts as of Chapter 9; a cluster account.

Skipped ahead? On the cluster: `bash ~/bioinf-computing-setup.sh 10`
(@sec-book-setup-skipping).
:::
```

- Right after Learning goals. Counts toward the ~3 callouts per screen,
  so the opening screen has two callouts by design.
- *Know*: 2–5 links to sections, not chapters.
- *Have*: plain words; the script knows the exact files.
- Chapter 1: none. Chapter 2: *Know* and *Have* (terminal and bash from
  Ch 1, `ch01/` FASTQ), no script line: Chapter 2 is the setup, and
  `bioinf-computing-setup.sh 3` is how a reader skips it.

### First draft of each chapter's Have list

| Ch | Have (from) |
|---|---|
| 2 | terminal with current bash (1), `ch01/SRR6357070_1.fastq.gz` (1) |
| 3 | book folder with pixi environment (2), both FASTQs in `ch01/` (1) |
| 4 | project: `data/raw/` FASTQs + `checksums.md5`, `data/meta/`, `src/01_count_reads.sh` (3) |
| 5 | project as of Ch 3, incl. `data/ref/genes.gtf.gz`, `data/meta/samples.tsv` (3) |
| 6 | project as of Ch 3, incl. `samplesheet_upstream.csv`, `genome.fa.gz` (3) |
| 7 | `practice/share/` (5), project and pixi (2–3) |
| 8 | `practice/share/` (5), project as of Ch 3 (3) |
| 9 | **on the laptop:** project as of Ch 8: `src/` scripts, `run_all.sh`, git repo (8); current `rsync` and `tmux` (9's own setup, advisory); SSH alias and cluster account (2, advisory) |
| 10 | **on the cluster:** book folder (linked) with project as of Ch 9, pixi environment, and `results/read_counts.tsv` (made by running `src/run_all.sh`, as Ch 9 does) (2, 8, 9); SSH key and config (9, advisory, laptop) |

From Chapter 4 on, "FASTQs" means in `data/raw/` (already moved out of
`ch01/`).

## Chapter 2: new section "Skipping ahead" {#sec-book-setup-skipping}

Placed after the pixi install (it needs `~/bioinf-computing`), or at the
end before the Summary; decide when drafting. Contents:

1. The book folder layout (figure: small SVG tree, project vs chapter
   folders vs `practice/`, `bioinf-computing-shared` outside).
2. Putting it somewhere else with a link; the synced-folder warning; on
   clusters always a link (forward to Ch 9, 10).
3. The Before-you-start callout: what *Know* and *Have* mean.
4. The script: get it, read it, run it with a chapter number; how to
   read the report (`✓ + ! ○ ✗`, "Ready" vs "Blocked"); the one
   marked `~/.bashrc` block it may add (pixi `PATH`, `PIXI_CACHE_DIR`)
   and how to remove it; what it never touches (SSH config and keys,
   Homebrew, accounts, your edited files).
5. Table: steps by chapter (from the script's step list).
6. Misconception for `misconceptions.yml`: "If I skip a chapter, I can
   just copy its commands later" → reality: later chapters need files
   earlier ones made; run the script.

## Order of work

1. **Verify assumptions.**

   Checked on the Mac 2026-11-27 (macOS 15.7, pixi 0.84.2, book
   `pixi.toml`/`pixi.lock`, in a temporary folder):

   - ✓ `pixi install --locked` through a link: works (4.6 s, cache warm).
   - ✓ `pixi run seqkit` from `ch06/` and `practice/share/` finds the
     parent `pixi.toml` and the book's seqkit.
   - ✓ rsync into a linked folder (`dest/` and `dest`) writes into the
     real folder and keeps the link; `--exclude='ch[0-9][0-9]/'
     --exclude='practice/'` leaves those out.
   - ✓ pixi installer: `PIXI_VERSION` pins the version,
     `PIXI_NO_PATH_UPDATE` stops its `~/.bashrc` edit (so the script
     writes its own marked block).
   - ✓ Stock macOS has `/bin/bash` 3.2.57, `md5sum`, `shasum`, `curl`,
     `tar` (bsdtar). `/usr/bin/git` is Apple's stub: without the Xcode
     Command Line Tools, running it opens an install dialog, so the
     script must test for git carefully (e.g. `xcode-select -p`) before
     calling it.

   Checked on Nova, Ceres, and Atlas 2026-11-27 (details and the WSL
   walkthrough in `book_folder_setup_checks.md`):

   - ✓ pixi through a link from home to `/work` / `/project`, login
     node and compute node; rsync through each transfer node into the
     link; `sbatch` on `PATH` on login and in jobs.
   - Linux `rm -r link/` deletes the real folder's contents (error,
     status 1); `rm -rf link/` silently. Pitfall applies everywhere.
   - Atlas (Austin's `~/.bashrc`) and Ubuntu's default `~/.bashrc`
     return early for non-interactive shells, so lines appended after
     that are not seen by scripts or `ssh host cmd`. The script calls
     pixi by full path and must place or check its marked block
     accordingly.
   - Ceres `pixi install` took 4.5 min on the login node (warm cache).

   Also checked in Docker, Ubuntu 26.04 (uutils), 2026-11-27: pinned
   installer, link, subfolder, `md5sum -c`, `rm` on a link, and the
   default `~/.bashrc` early return (details in the checks file). WSL
   Part 1 is a recommended confirmation on a real machine, not
   blocking.

Austin's own machines and cluster accounts have the old layout; migrate
them after step 1 (notes in `_private/`, not here).

## Open questions

- Where the marked block goes. Appended at the end of `~/.bashrc`
  (as pixi's installer and Chapter 2 do), non-interactive shells never
  see it on Ubuntu or with an early `return` (checked 2026-11-27). Top
  of `~/.bashrc` fixes that but edits more of the reader's file.
  Lean: end of file, the script and book commands call pixi by full
  path or from an interactive shell, and the script warns when it
  finds an early return above the block.
- pixi installer telemetry: set `PIXI_NO_TELEMETRY=1` in the script
  (lean: yes, say so in Chapter 2).
- On a cluster without `--dir`: stop with `✗` (current plan) or ask
  interactively when run in a terminal? (Lean: stop; scripts that
  prompt break in jobs.)
- "Skipping ahead" section placement in Chapter 2.
- `practice/` contents: store files, or store the Ch 5 block that makes
  them? (Lean: the block, so the text and the script cannot differ.)
- Git in the script for N ≥ 9. Codex suggests keeping the first commit
  a reader command unless a later chapter needs history. One does:
  Chapter 10 asks readers to note "the script's git commit" in
  `NOTEBOOK.md`, and Chapter 9 copies `.git/` to the cluster. So lean:
  if the project is not a repo, `git init` and one commit of named
  files (the snapshot list, never `git add -A`), message "Catch-up to
  Chapter N". If `user.name`/`user.email` are unset: `○` advisory
  pointing to Chapter 8 (the chapter can start; the commit-hash step
  waits).
- Name of the per-chapter test list in `tests/`.

## Review notes

Codex review, 2026-11-27 (`book_folder_setup_codex_review.md`).
Claims checked against Chapters 9 and 10 before adopting.

- **Adopted:** Chapter 10's `results/read_counts.tsv` prerequisite and
  the two-machine "More data" step (layout table, Have list, Fix row);
  target state per chapter instead of replaying steps; blockers vs
  advisories (`○`), verified-then-renamed downloads, `.gitignore`
  lines printed; every starting state of `~/bioinf-computing` for the
  link, `--dir` as parent, link reused; Chapter 9 update path for an
  existing cluster copy (leave its `.git/` and `data/ref`), anchored
  excludes; `~/`-path script lines, machine named in each callout,
  laptop checks skipped on a cluster, site interactive-session wording;
  `ch10/` snapshot; snapshot-vs-chapter diff test; preservation tests;
  Chapter 2's "never touches startup files" contradiction fixed; `pwd`
  wording; Linux `rm` result folded in; WSL status made consistent.
- **Not adopted:** a "safe path" when `~/bioinf-computing-setup.sh`
  already exists. Downloading again should replace it, so the reader
  always runs the version matching the book.
- **Adopted with a change:** the first git commit stays in the script
  (not a reader command), because Chapter 10 needs a commit hash; it
  stages named files only and is advisory if git has no identity.
