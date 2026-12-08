---
title: "One book folder, catch-up script, and Before-you-start callouts"
subtitle: "Book-wide plan · agreed 2026-11-27, open questions settled 2026-12-07 · all steps done; final review 2026-12-08"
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
| Ch 6 | Bonus: pixi finds `pixi.toml` in parent folders, so `pixi run` works from inside `ch06/` (verified 2026-11-27, Order of work step 1); the "stay in the project folder" workaround goes. |
| Ch 7, 8 | Read `practice/share/`, no longer another chapter's scratch folder. |
| Ch 8 | `git init` on the project: `.gitignore` gets `/ch[0-9][0-9]/` and `/practice/` (anchored, as in Ch 9's rsync; decided 2026-12-07). |
| Ch 9 | rsync to the cluster also leaves out `/ch[0-9][0-9]/` and `/practice/` (anchored at the project root with a leading `/`, so only the top-level folders match), beside the existing `.pixi`, `results`, `logs`. Keep the teaching example for a **fresh** destination; add a short path for **updating an existing cluster copy** (e.g. one the script made): dry run first, and leave the cluster's `.git/` alone (`--exclude /.git/`) so two repositories never mix; leave out `data/ref` when the cluster already has its own valid link. Cluster side becomes `~/bioinf-computing` via the link; the `/work/<group>/<netid>/…` paths shrink to the one place the link is made. Shared references → `bioinf-computing-shared`. |
| Ch 10 | `../bioinf-computing-ch10` → `ch10/` inside the book folder (same storage, so the reason it sat beside the project goes away). Paths become `~/bioinf-computing`. New pitfall callout: the link points at work storage. Staging job reads `results/read_counts.tsv`: in the *Have* list, and the script makes it. "More data for the array" downloads three runs on the **laptop** and rsyncs them: label it a two-machine step and add a cluster-only route (the same `curl` loop run in the cluster project) for readers who work only there. Ch 10 also revises `src/01_count_reads.sh`, `reads.tsv`, `samples.tsv`, `checksums.md5`: a `ch10/` snapshot. |
| App B | Written after this plan (2026-12-06), already in the new layout: practice files in `practice/appB/`, tools from the optional `tools` environment. Its setup step 2 tells readers to add `practice/` to `.gitignore` and `--exclude /practice/` to rsync themselves; once Ch 8 and 9 carry those lines, shrink step 2 to one sentence pointing at them. No Before-you-start callout (an optional appendix; its setup block is self-contained). Convention for any later appendix: `practice/appX/`. |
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
  the book's version beside it (e.g. `src/01_count_reads.sh.book`). A file
  identical to an **older book version** of the same file (e.g. Chapter
  3's `src/01_count_reads.sh`, untouched, when catching up to Chapter
  9) is not the reader's: it is brought up to date (`+ … (updated to the
  book's Chapter 8 version)`). Only a file that matches no book version
  is "yours" (decided while building, 2026-12-07). `README.md`,
  `NOTEBOOK.md`, and `data/README.md` are the reader's once they exist.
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
  script says "can take several minutes" first), and the script works
  there (round 2, 2026-12-07). The book still tells readers to run it
  in a compute session, like every other install (Chapter 2, revised in
  the final review), with `srun` as the SLURM example (Appendix A,
  `@sec-cluster-sites-interactive`).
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
├── manifest.tsv                       every downloaded file: path, URL, MD5, chapter it first appears in
├── practice/share.sh                  Ch 5's block that makes practice/share/ and practice/where.sh (run by the script)
└── snapshots/
    ├── index.tsv  every snapshot and practice file, its target, how it is checked
    ├── ch03/  src/01_count_reads.sh, data/raw/checksums.md5, data/meta/{reads,samples}.tsv, data/README.md, README.md, NOTEBOOK.md, _shared/{checksums.md5,README.md}
    ├── ch07/  ch07/bin/count_lines.sh (Ch 8's fallback block for Ch 7's exercise 1)
    ├── ch08/  src/01_count_reads.sh (revised), src/02_gtf_summary.sh, src/run_all.sh, .gitignore
    └── ch10/  src/01_count_reads.sh (row check from the file list), data/meta/{reads,samples}.tsv with four runs, data/raw/checksums.md5 with eight lines, jobs/{01_count_reads,ch10_staging,02_stats_array}.sbatch
```

Store a file only at the chapter where it is added or changed (the
`ch10/` set is for catch-up to Chapter 11 on). Big data is never
stored: downloaded from `testdata-url` and checked against
`setup/manifest.tsv`, a file the script can read (`data/README.md` is
for people). A test checks that every MD5 in the manifest matches the
one in `data/README.md`, so the two cannot drift.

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

A workflow job, matrix N = 3 … 11:

1. Fresh Ubuntu container: run `bioinf-computing-setup.sh N`; expect
   no `✗` (advisories `○` for SSH and the like are fine).
2. Run the commands that **use** each prerequisite (one script per
   chapter, `tests/catchup/chNN.sh`), even when they sit deep in the chapter (e.g.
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
- Job scripts with the `--account` line deleted (Nova) or filled in
  (SCINet): `✓ … (yours: only the --account line differs)` (added
  2026-12-07, `account-line`).
- A repository the script made before git had a name and email: a later
  run makes the first commit, of the book's files only (added
  2026-12-08, `git-identity-later`).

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
| 6 | project as of Ch 3, incl. `samplesheet_upstream.csv`, `genome.fa.gz` (3); `practice/share/` (5) |
| 7 | `practice/share/` (5), project and pixi (2–3) |
| 8 | `practice/share/` (5), `ch07/bin/count_lines.sh` (7, exercise 1), project as of Ch 3 (3) |
| 9 | **on the laptop:** project as of Ch 8: `src/` scripts, `run_all.sh`, git repo (8); SSH alias and cluster account (2, advisory). Current `rsync` and `tmux` are installed in the chapter itself ("Two laptop tools"), so the callout leaves them out |
| 10 | **on the cluster:** book folder (linked) with project as of Ch 9, pixi environment, and `results/read_counts.tsv` (made by running `src/run_all.sh`, as Ch 9 does) (2, 8, 9); SSH key and config (9, advisory, laptop) |

From Chapter 4 on, "FASTQs" means in `data/raw/` (already moved out of
`ch01/`).

## Chapter 2: new section "Skipping ahead" {#sec-book-setup-skipping}

Placed at the end of the chapter, before the Summary (decided
2026-12-07). Contents:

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

   Checked on the Mac 2026-12-07 (rsync 3.5.0, git): the **anchored**
   patterns `/ch[0-9][0-9]/` and `/practice/` leave out only the
   top-level folders, in rsync `--exclude` and in `.gitignore` alike;
   `data/ch02/` and `src/practice/` are still copied and tracked.
   (Step 1 above tested the unanchored form.)

2. **Theme: the Before-you-start callout** in `book-bioinf-theme`
   (CSS, STYLE-GUIDE §3 row, `example/callouts.qmd` demo), copied into
   the book. **Done 2026-12-07**: `.callout.before-start`, a neutral
   gray edge and header (`$bioinf-muted`), checked light and dark.
3. **`setup/` contents**: `manifest.tsv` (with its test against
   `data/README.md`), the snapshots `ch03/`, `ch08/`, `ch10/` taken
   from the chapters' current code blocks, Chapter 5's practice block,
   and the snapshot-vs-chapter diff test. **Done 2026-12-07**: `setup/manifest.tsv`
   (13 downloads), `setup/snapshots/` (22 files, `index.tsv`),
   `setup/practice/share.sh`, `setup/README.md`, and
   `tests/check-setup.R` (`make check-setup`). Built from an inventory
   of Chapters 1–10 (every file, its versions, who reads it later). The
   three versions of `src/01_count_reads.sh` match the MD5s the
   chapters print (`76fa8eb6…`, `f2857591…`, `8398b37e…`). The check
   fails on 7 files until step 5, all for the new layout: the Ch 3
   `data/README.md` and `NOTEBOOK.md` (old paths in their text), the
   two shared-folder files and Ch 8's `count_lines.sh` fallback (old
   `filename=`), Ch 8's `.gitignore` (the two anchored lines), and Ch
   5's practice block. Add `check-setup` to `make check` once it
   passes.

   **Snapshot rules** (decided while building): the state after each
   chapter's main text, plus an exercise only when later main text
   needs it (Ch 1 ex. 1: read 2; Ch 7 ex. 1: `count_lines.sh`).
   Optional exercises stay out, so Ch 8 ex. 4's
   `03_transcript_biotypes.sh` is not in `ch08/` (this matches Ch 9's
   `md5sum results/*.tsv`, which lists two files). `practice/share/` is
   the block's output, before Ch 5 ex. 3 removes `ref` and the `.tmp`
   (Ch 8 reads both). Files are stored as rendered: shortcodes
   replaced, `# <n>` markers removed. Job scripts keep the book's
   `--account=<project>` line; the script reports it as an advisory.

   **Found while building, to fix in step 5:**
   - Ch 5's block writes `../where.sh`: in the new layout
     `practice/where.sh`; Ch 8 (L152–157) must use that path.
   - Ch 5 ex. 3 deletes `share/ref` and `run2/*.tmp`, which Ch 8 (L62–66,
     outputs at 483, 504, 2559) expects. Make the exercise work on a
     copy, or have Ch 8 say how to restore them (rerun the block).
   - Ch 4 shows a failed log (`…_jlSC.log`, L587) that no step makes,
     yet Ch 5 (L485, ex. 4) lists it on the reader's disk and says Ch 4
     "made a run fail on purpose". Ch 5 L1373–1398 also uses the book's
     log name literally; readers' names differ.
   - Ch 2 only says `export PIXI_CACHE_DIR=…` before installing; it never
     makes it permanent, so a later `pixi install` in a new shell uses
     the home cache. Add the `~/.bashrc` line in Ch 2 (then the script's
     marked block matches "only the lines Chapter 2 adds").
   - Ch 10's re-sync (L130–131, L1949) reuses Ch 9's rsync, which sends
     `.git/` and overwrites the cluster's `data/ref` with the laptop's
     link. Use the update path from the Ch 9 row (exclude `/.git/`,
     `/data/ref`).
   - Ch 9 L1447–1450 runs `pixi install` on the login node, against Ch 2
     (L404–408) and Ch 10 (L746).
   - Ch 10 adds three runs but never updates the project's
     `data/README.md`; "Commit the change" (L1945) has no command, and
     `jobs/` is never committed.
   - Ch 3 L978 says the run stopped when an input was corrupted on
     purpose; Ch 3 never does that (ex. 2 only runs `md5sum -c` on a
     truncated copy).
4. **The script and its tests**: `setup/bioinf-computing-setup.sh`,
   `tests/catchup/chNN.sh`, the CI workflow (Ubuntu matrix N = 3 … 10,
   the state tests, the macOS bash 3.2 runner). **Done 2026-12-07**; CI
   runs on every push and has passed since `9fe4c56`:
   - `setup/bioinf-computing-setup.sh` (bash 3.2, shellcheck-clean):
     book folder in every starting state, cluster detection and
     `--dir`, pixi (pinned, installer telemetry off), the marked
     `~/.bashrc` block with the early-`return` warning, the environment,
     verified downloads, snapshots, `practice/share/`, `data/ref`,
     read-only `data/raw` and shared folder, results by running the
     book's scripts, git init and the first commit, check-and-point
     advisories. Chapters past 11 get Chapter 11's state, with a note.
   - On a cluster the shared reference goes **beside the book folder**,
     `<dir>/bioinf-computing-shared/references/…` (home is small);
     `~/bioinf-computing-shared/…` on a laptop. Ch 9's rsync of the
     shared folder (step 5) must use the same place.
   - `tests/catchup/`: `chNN.sh` for N = 3 … 11, `run.sh N` (setup,
     chapter commands, setup again with no change), `states.sh` (moved
     reads, an edited script, an older book version, a corrupt file and a
     leftover `.part`, an old `.gitignore`, a cluster link, the early
     `return`, a clone and a dangling link as the book folder).
   - `.github/workflows/catchup.yml`: shellcheck; Ubuntu, one job per
     chapter 3 … 11; the state tests; macOS `/bin/bash` 3.2 for chapters
     3 and 10; a `web` job (by hand) that runs the script as readers
     download it.
   - `tests/check-setup.R` also checks that the script's `SETUP_URL`,
     `TESTDATA_URL`, and `PIXI_VERSION` match `_variables.yml`.
   - Checked on the Mac (fake homes, warm pixi cache): all nine chapters
     pass `run.sh` with Homebrew bash, chapter 10 with `/bin/bash` 3.2;
     `states.sh` passes (36 checks). The results the script builds have
     the MD5s Chapter 9 prints (`3b9c2b4c…`, `e1d81de7…`), and the
     first commit holds the same 8 files as Chapter 8's.
5. **Chapters 1–10 in the new layout, in order**: paths, captured
   outputs (re-captured where the shape changes), Ch 8's `.gitignore`
   and Ch 9's rsync lines, Ch 10's pitfall and cluster-only route.
   Then shrink Appendix B's setup step 2. **Done 2026-12-07**:
   - Paths: `~/bioinf-computing-chNN` → `~/bioinf-computing/chNN`
     (same length, so most captured outputs only change in the path);
     `share/` → `practice/share/`, `where.sh` → `practice/where.sh`,
     Ch 5's `tidy/` beside it in `practice/`; `bioinf-shared` →
     `bioinf-computing-shared` (link size 53 → 63). Ch 3's and Ch 5's
     inner `practice/` subfolders dropped (`ch03/locked`, `ch05/findtest`)
     so the name means one thing.
   - Ch 1: book folder made in step 1, with a tip (before it) on keeping
     it elsewhere through a link. Ch 2: `{#sec-book-setup-cluster}` with
     the cluster link, `PIXI_CACHE_DIR` made permanent in `~/.bashrc`,
     `pwd`/`pwd -P` and `pixi run` real-path sentences, the telemetry
     line as an install command. Ch 3: `tree -I 'ch[0-9][0-9]|practice'`
     and one sentence that practice folders are a book convenience.
     Ch 7: `du --exclude` for the same. Re-captured listings (`ls`, `ls
     -a`, `ls -F`, home folder) from a mock of the state, GNU ls 9.11.
   - Findings fixed: Ch 5 ex. 3 works on a copy in `ch05/` (so
     `practice/share` keeps `ref` and the `.tmp` for Ch 8); the `jlSC`
     log is described as made in a copy (Ch 4) and dropped from Ch 5's
     listing and ex. 4; Ch 3 L978 reworded; Ch 9 and 10 install and run
     in a compute session; Ch 9 has *Updating the cluster copy later*
     (`--exclude /.git/ --exclude /data/ref`), used by Ch 10's re-sync;
     Ch 10 records the new runs in `data/README.md`, commits with a
     command (script, `jobs/`, notebook), and has the two-machine label
     and cluster-only route; Ch 9's cluster paths go through the link
     (`nova-dtn:bioinf-computing/`), the shared reference beside the
     book folder, as the script puts it.
   - Figures redrawn: `cd-steps`, `filesystem-tree` (home holds the book
     folder and `bioinf-computing-shared`), `link-targets`,
     `shell-steps`, `word-splitting`, `symlink`, `ls-long`.
   - Appendix A's storage note and Appendix B's step 2 (one sentence).
     `make check` now runs `check-setup` (passes); the book renders
     without warnings.
6. **Chapter 2's "Skipping ahead" section** (with its layout figure and
   the misconception), then the Before-you-start callouts in Ch 3–10,
   and their script lines checked against `tests/catchup/`. **Done
   2026-12-07**: `{#sec-book-setup-skipping}` before Chapter 2's Summary
   (book folder, `figures/book-folder.svg`, the callout explained, get /
   read / run the script, a report excerpt from a real run, the marks
   table, what it never does, what it adds per starting chapter, the
   cluster `--dir` run and the own-cluster checklist, the misconception
   `skip-copy-commands-later`); a line in Chapter 2's intro list and
   Summary. Callouts in Ch 2 (Know and Have, no script line) and Ch 3–10;
   Ch 10's names the cluster and `--dir`. `check-setup.R` checks that
   Ch 3–10 each have one callout whose script line names their own
   number, link `@sec-book-setup-skipping`, and have
   `tests/catchup/chNN.sh`. Appendix A's own-cluster checklist already
   exists (`@sec-cluster-sites-other`), so it was not added again.
7. **Plans for Chapters 11–13**: old paths updated before drafting.
   **Done 2026-12-07**: `~/bioinf-computing-chNN` → `~/bioinf-computing/chNN`
   in `chapter_11`–`13.md` (22 lines; Ch 13's `Path.home()` line split
   into `"bioinf-computing" / "ch13"`), "scratch folder" → "practice
   folder", and a **Before you start** paragraph in each naming its
   script line and what drafting adds to the script (`LAST_KNOWN`,
   snapshot, `tests/catchup/`). Ch 11's `make` no longer needs
   `--manifest-path` (pixi finds the book's `pixi.toml` from `ch11/`;
   checked). Their `_checks` files are left as records of what was
   run, like the plans for Chapters 1–10.
8. **Hand checks**: one real cluster run of the script (transfer and
   job paths, `book_folder_setup_checks.md` round 2); WSL if wanted.
   From step 5, check on a cluster: rsync to `nova-dtn:bioinf-computing/`
   (a relative remote path through the link) and `ssh nova 'mkdir -p
   ~/bioinf-computing/…'`; which path Ch 10's staging job prints through
   the link (L526 shows the old `/work/…` capture; `project=$PWD` may
   now give `/home/<netid>/bioinf-computing`); the `typo` job's message
   with `project=~/bioinf-computing`.
   **Done 2026-12-07** on Nova and Ceres (results in
   `book_folder_setup_checks.md`, *Round 2*): the published script,
   `--dir`, Ch 10's catch-up test, a clean second run, real jobs, and
   Ch 9's first and later rsync through a link. One fix: Ch 10's
   staging-job capture now shows `/home/<netid>/bioinf-computing/…`.
   Atlas ran the published script in step 9 (Ready; clean second
   run). WSL not rerun.
9. **Austin's own machines and cluster accounts** move to the new
   layout (notes in `_private/`, not here). **Done 2026-12-07** for the
   Mac, Nova, Ceres, and Atlas: old practice
   folder moved into the book folder, the real `data/ref` folder's
   `genes.gtf.gz` moved to the shared folder, stale copies of the
   book's files saved in a practice folder and replaced, then the
   published script run to Chapter 11 (Ready; a second run adds
   nothing). Found and fixed: job scripts with the `--account` line
   deleted (Nova) or filled in (SCINet), as Chapter 10 asks, drew
   "differs" warnings on every run; the script now ignores that line
   (`6bd23c8`, state test `account-line`).
10. **Book `CLAUDE.md`**: drop "chapters 1–10 not yet updated".
    **Done 2026-12-07** (`8bf9a0e`), with an *Adding a chapter*
    checklist in `setup/README.md`.
    Tagging a release and pointing `setup-url` at it waits until the
    book is announced (see *Files in `setup/`*).

## Decided after the review (Austin, 2026-12-07)

The former open questions, each settled on its lean:

1. **Marked block at the end of `~/.bashrc`** (where pixi's installer
   and Chapter 2 put lines). Non-interactive shells miss it on Ubuntu
   or after an early `return` (checked 2026-11-27), so the script and
   book commands call pixi by full path or from an interactive shell,
   and the script warns when it finds an early `return` above the
   block.
2. **Telemetry off in the script's pixi install.** Checked 2026-12-07
   (pixi 0.84.2 binary; pixi.prefix.dev/latest/reference/telemetry/):
   pixi's only telemetry is one ping after `install.sh` and after
   `pixi self-update` (event, pixi version, OS, CPU architecture; the
   server sees the IP), sent to `installation-ping.prefix.dev`;
   normal use sends nothing. `PIXI_NO_TELEMETRY=1` (or `DO_NOT_TRACK=1`)
   stops it. The script sets it when it runs the installer; Chapter 2
   says so in one sentence and shows where to put it in the install
   command for readers who want the same.
3. **On a cluster without `--dir`: stop with `✗`**, explain what
   storage to look for, and print the command with `--dir`. Never
   prompt (scripts that prompt break in jobs).
4. **"Skipping ahead" goes at the end of Chapter 2, before the
   Summary**, so the setup flow is not interrupted; Before-you-start
   callouts link to it.
5. **`practice/` stores the Chapter 5 block, not the files**: the
   script runs the block, so the text and the script cannot differ
   (the snapshot-vs-chapter diff test covers the block).
6. **Git in the script for N ≥ 9**: if the project is not a repo,
   `git init` and one commit of the named snapshot files (never
   `git add -A`), message "Catch-up to Chapter N". If
   `user.name`/`user.email` are unset: `○` advisory pointing to
   Chapter 8 (the chapter can start; the commit-hash step waits). A
   later run that finds the repository still without a commit, and git
   now with a name and email, makes that first commit then (added
   2026-12-08, `17dabe3`; found on Austin's clusters).
   Chapter 10 needs the commit hash and Chapter 9 copies `.git/`, which
   is why the commit is not left to the reader.
7. **Per-chapter test lists: `tests/catchup/chNN.sh`**, one bash
   script per chapter that runs the commands using the prerequisites
   and fails on the first error (shellcheck-clean).

8. **`.gitignore` lines anchored**, `/ch[0-9][0-9]/` and `/practice/`,
   the same patterns as Chapter 9's rsync, so readers see one pattern
   twice (git would otherwise match at any depth). Appendix B's step 2
   says `/practice/` too.

## Final review (2026-12-08)

All ten steps checked against the book: four reviewers read Chapters
1–10 and Appendices A and B against this plan and the script, and
`make check`, the snapshot tests, and a full render pass. No old-layout
paths remain (the one `../where.sh` is correct: Chapter 5's block runs
inside `practice/share/`). Every chapter from 3 to 10 has one
Before-you-start callout with its own number.

Fixed in the review:

- Ch 1: `ch01` is kept until Chapter 3 moves its reads; the example
  folders read `ch01`, `ch03`, ….
- Ch 2 (*Skipping ahead*): the cluster run goes in a compute session,
  like every other install, with both sites' `--dir` paths; the report
  excerpt marks the lines it leaves out; "what it never does" names the
  pixi install and the `✓ … (yours)` files; `practice/share/` in full.
- Ch 3: `tree` count re-captured (`8 directories, 14 files`, tree 2.3.2,
  which counts the `data/ref` link); `README.md` and `notes.txt` are
  absent for readers who skipped Chapter 2's editor practice.
- Ch 5: exercise 3 lists reads in `share`; exercise 4 uses `head -n 5`,
  which reaches the `seqkit:` line.
- Ch 7: the `du` output lists `notes.txt`, as Chapter 5's listings do.
- Ch 8: the commit shows `9411 insertions(+)` (today's `pixi.lock`,
  9,263 lines) and says the number varies; `ch08/` is "this chapter's
  folder", so "the practice folder" means `practice/share/` only;
  `peek.sh` reads the reads by full path (it runs from `ch08/`); the
  `--manifest-path` note gives the real reason (`proj-copy/` gets its
  own `pixi.toml`); `shellcheck` from `ch08/` runs without the flag;
  the Have list drops the `ref` link Chapter 8 never uses.
- Ch 9: one sentence gives the SCINet form of the shared-reference
  commands (absolute paths, so not through the link); SCINet paths use
  `<user>`, as Chapter 10 and Appendix A do.
- Ch 10: Chapter 9's test run is described as an interactive session;
  the `ch10/` scripts are made on the cluster (the update sync leaves
  practice folders out); exercise 5 says which folder each script is
  submitted from.

## Open questions

None. The plan is complete; later chapters follow `setup/README.md`
(*Adding a chapter*).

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
