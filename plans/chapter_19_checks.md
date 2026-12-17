---
title: "Chapter 19: Checks on the clusters, WSL, and Apple silicon"
subtitle: "DuckDB and SQLite in SLURM jobs and on project storage (Nova, Ceres, Atlas), and the chapter on Ubuntu 26.04 (WSL) and Apple silicon"
date: 2026-12-17
---

Claude ran sections 1–6 on 2026-12-15 for `chapter_19.md`, *Checks to capture*
9, and parts of 10 and 12. Nothing in the reader-facing folders was
changed: everything ran in `…/<user>/bioinf-computing-checks/ch19` in
project storage, with the published Chapter 17–19 pair (the copy
installed for Chapter 18's checks, same `pixi.lock`). DuckDB 1.5.5,
sqlite 3.54.1. Each test is a real job: 2 CPUs, 4 GB. Section 7 (the
published chapter) followed on 2026-12-16 and 17.

## 1. What DuckDB sees in a job

**On Linux, DuckDB reads SLURM's variables**, so a job that asks for
CPUs and memory gets limits that fit, with nothing set. The same from
the command line, Python, and R.

| Situation | Threads | Memory limit |
|:--|:--|:--|
| Nova, `--cpus-per-task=2 --mem=4G` | 2 | 3.0 GiB |
| Ceres, the same | 2 | 3.0 GiB |
| Atlas, the same | 2 | 3.0 GiB |
| **No `--mem`** in the request | 2 | **the whole node's**: 301.2 (Nova), 603.6 (Ceres), 301.1 GiB (Atlas) |
| `--mem=4G`, `SLURM_MEM_PER_NODE` removed by hand | 2 | the whole node's, as above |
| `--mem=4G`, `SLURM_CPUS_ON_NODE` removed by hand | 72 / 96 / 48 | 3.0 GiB |
| Login node, no job | 64 / 32 / 64 | 150.4 / 301.5 / 300.8 GiB |

- The variables are `SLURM_CPUS_ON_NODE`, and `SLURM_MEM_PER_NODE` or
  `SLURM_MEM_PER_CPU` (the last tested by setting it by hand on the
  login nodes). `SLURM_CPUS_PER_TASK` alone changes nothing. The
  memory limit is 80% of the request. On the Mac the variables have
  no effect.
- It does **not** notice the job's real memory limit (the cgroup): take
  the variable away and it plans for the whole node.
- **Temporary files** go beside the data by default: `.tmp` in the
  current folder for a query without a database file,
  `ch19/yeast.duckdb.tmp` for one with. Both are project storage, so
  `temp_directory` is the setting a job still needs.
- A sort too large for 3 GB (150 million rows) finishes in a 4 GB job
  with `job_settings.sql` (63 / 62 / 54 s, Nova / Ceres / Atlas) and with the
  defaults (61 / 63 / 53 s, started in the job's temporary folder).
  No job was killed.

## 2. §9's job as a real job

The plan's script plus `#SBATCH` lines, submitted with `sbatch`: 620
rows, exit 0, its folder removed, on all three. `TMPDIR` in the job is
`/tmp` on Nova and Ceres and `/local/scratch/<user>/<jobid>` on Atlas.
On a login node it is not set (a plain `ssh` command).

`-init` prints a line first: `-- Loading resources from
ch19/job_settings.sql`.

## 3. Databases on project storage

**Both work, and both locks hold, even between two nodes.** Project and
home folders are NFS 4 on all three (4.1 or 4.2).

| File already open for | A second program opens it to | DuckDB | SQLite |
|:--|:--|:--|:--|
| reading | read | works | works |
| reading | write | lock error | `database is locked` |
| writing | read | lock error | works (sees the rows saved so far) |
| writing | write | lock error | `database is locked` |

- The same in project storage, home, the job's temporary folder, and
  `/90daydata` (Ceres, Atlas), and with the two programs on **two
  different nodes** (project and home).
- From another node DuckDB's message cannot name the program:
  `Conflicting lock is held in PID 0`. On the same node it gives the
  program's path and PID.
- SQLite with its default journal; write-ahead logging (WAL) was not
  tried. SQLite's documentation rules it out between machines.

**Speed**, in seconds:

| | Nova project | Nova `/tmp` | Ceres project | Ceres `/tmp` | Atlas project | Atlas local scratch |
|:--|--:|--:|--:|--:|--:|--:|
| DuckDB: write 20 million rows (302 MB) | 3.2 | 2.8 | 2.8 | 2.6 | 3.0 | 3.2 |
| SQLite: 200 rows, each saved on its own | 0.22 | 0.08 | 11.62 | 0.04 | 4.72 | 0.06 |

One large write costs the same anywhere. Many tiny ones do not: about
290 times slower on Ceres's project storage than on its local disk.

This was one short test. It shows that locks work and files are intact
(`PRAGMA integrity_check`: ok); it does not overrule both projects'
advice against writing to a database on network storage.

## 4. The chapter's values on Linux

Every box of the plan, taken from the file and run on a compute node:
the same output as on the Mac on all three, except:

- **Parquet sizes.** 1,207,325 and 1,014,627 bytes on Linux; 1,183,940
  and 990,537 on the Mac. Same DuckDB, same contents, same uncompressed
  sizes; the two builds compress slightly differently. The number of
  threads makes no difference.
- **`file` 5.39** gives a shorter line: `SQLite 3.x database, last
  written using SQLite version 3054001`. It calls the DuckDB file
  `data`, as on the Mac. The `od` lines are as in the plan.
- **R and Python** (§5): both scripts run; DuckDB for R, dbplyr, and
  txdbmaker load on linux-64.
- **§8's TxDb** first stopped with "there is no package called
  'GenomeInfoDbData'": this test environment had never had Chapter
  15's post-link step. After its two commands it gave 123 transcripts
  on all three (on the login nodes). When the step is missing, the next command,
  `sqlite3 ch19/yeast_txdb.sqlite`, creates an **empty** file and says
  `no such table: transcript`.

## 5. The chapter on WSL

Ubuntu 26.04.1, uutils coreutils 0.10.0, `file` 5.46, 16 threads, 7 GB
of memory. Every box, `explore.R`, and `explore.py` give the Mac's
output, §8 included. What differs:

- **Parquet sizes** as on the clusters: 1,207,325 and 1,014,627 bytes.
- **`file` 5.46 knows DuckDB:** `DuckDB database file, version 64`. Its
  SQLite line is the long one, as on the Mac. `od` (uutils) prints the
  same lines as GNU's.
- **DuckDB's defaults:** 16 threads and 5.7 GiB: WSL's own memory, not
  all of the laptop's.
- **R's start-up note** about extensions is the "temporary directory"
  one. A computer that already has `~/.duckdb` (the Mac here) prints
  a different one ("storing … under ~/.duckdb").
- **§9's job part, run by hand:** without `SLURM_CPUS_PER_TASK`, then
  without `TMPDIR`, it stops with its message and exit 1. With both
  set: 620 rows, exit 0.
- **Locks** (home folder, ext4): the same table as section 3.

## 6. The chapter on Apple silicon

GitHub Actions, `macos-latest` (Apple M1, virtual; Darwin arm64), run
[49668410472](https://github.com/austin-putz/book-bioinf-computing/actions/runs/49668410472),
5.5 minutes, pass. Started by hand; how to use it for other chapters is
in the book's `CLAUDE.md`.

- **Fresh start:** Chapter 1's Homebrew tools, then
  `bioinf-computing-setup.sh 19`: the Chapters 17–19 environment
  installs (3.0 GB), the post-link step included; the second run
  changes nothing.
- **Chapter 18's commands** (`tests/catchup/ch19.sh`) pass.
- **Chapter 19's commands**, `explore.R`, and `explore.py`: no
  differences from the Intel Mac. The Parquet sizes are the Intel
  Mac's too, so the larger ones are Linux's. DuckDB's defaults there:
  3 threads, 5.5 GiB.

## 7. The published chapter, and upgrading to its environment

Run 2026-12-16 and 17, after the Codex changes (`d57b449`), from a clone
of the book in a throwaway home. Sections 1–5 tested the draft's
commands; this is `tests/catchup/ch20.sh` (Chapter 19's smoke tests),
then `scripts/ch19_values.sh --here` compared with
`tests/apple-silicon/ch19/expected.txt` (from the Intel Mac).

**The upgrade (12).** The reader stopped at Chapter 17's start: that
day's script and environment (commit `646941c`, pair
`2026-12-10-ch16`). Then today's `bioinf-computing-setup.sh 20`
(commit `eed9982`, pair `2026-12-15-ch20`, which holds Chapter 19's
packages).

| Machine | Upgrade | Commands against the Intel Mac | `db_job.sbatch` |
|:--|:--|:--|:--|
| Ceres | pass, 75 s | no differences | 620 rows |
| Atlas | pass, 31 s | no differences | 620 rows |
| Nova | pass, 7 s | one character (below) | 620 rows |
| WSL | pass, 9 s | no differences | no SLURM |

- **Every upgrade:** `pixi.toml` and `pixi.lock` became the book's
  current pair, the old ones were saved as `.bak`, and a second run
  changed nothing.
- **"differs from the book's copy (kept yours)"** appears for about 14
  scripts this reader never edited. Their comments were revised after
  2026-12-10; the script never overwrites a reader's file.
- **Nova's one character:** R printed `# A tibble: 4 x 2`, not `4 × 2`,
  because the test's SSH command had no `LANG`. A login shell there
  sets `en_US.UTF-8`, and with it a small tibble printed `×`. The whole
  comparison was not repeated.
- **`db_job.sbatch`** was submitted as the chapter says: the account put
  in on Ceres and Atlas, its line deleted on Nova.
- **A fresh install on WSL** (2026-12-16, commit `9d052b9`,
  `tests/apple-silicon/run.sh 19`) passed too, no differences.
- **Apple silicon** passed again for `d57b449`, run
  [49695851655](https://github.com/austin-putz/book-bioinf-computing/actions/runs/49695851655).

## Still open

- Two nodes writing under load, and WAL mode: not tested, not taught.
