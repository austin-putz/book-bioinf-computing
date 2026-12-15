---
title: "Chapter 18: Checks on Linux and the Mac"
subtitle: "HDF5 file locking, and the chapter's Linux values, on Nova, Ceres, Atlas, and Ubuntu 26.04 (WSL)"
date: 2026-12-14
---

Claude ran these on 2026-12-14 for `chapter_18.md`, *Checks to capture*
1, 2, 3, 8, 14, and part of 13. Nothing in the reader-facing folders was
changed: everything ran in `…/<user>/bioinf-computing-checks/ch18` in
project storage (on WSL, in the home folder), with a copy of the combined Chapter 17–19 pair
(`env-versions.tsv` row `2026-12-14-ch17-19`).

## 1. Fresh install, login node

`pixi install --locked` into an empty `.pixi`, pixi 0.84.2, with the
package cache left by earlier chapters.

| | Nova | Ceres | Atlas | WSL |
|:--|--:|--:|--:|--:|
| Time | 26 s | 240 s | 81 s | 11 s |
| Size (`du -sh`) | 2.7 GB | 3.9 GB | 3.9 GB | 4.1 GB |

All four succeed, with the post-link warning Chapter 2 describes.

## 2. HDF5 file locking (*Checks to capture* 8)

**No lock problem anywhere.** §7's commands work in every folder
tested with nothing set. In each folder: `make_h5ad.py`, `h5ls -r`,
rhdf5's `h5read()` and `h5testFileLocking()`, a direct `flock()` call,
and `make_h5ad.py` again over the existing file.

| Cluster | Login node | Compute node (job) |
|:--------|:-----------|:-------------------|
| Nova | project (NFS 4), home (NFS 4), `/tmp`: all work | the same three: all work |
| Ceres | project (NFS 4), home (NFS 4), `/tmp`: all work | the same three and `/90daydata` (NFS 4): all work |
| Atlas | project (NFS 4), home (NFS 4), `/tmp`: all work | project, home, the job's local scratch, and `/90daydata` (NFS 4): all work |
| WSL | home (ext4), `/tmp`: both work | — |

**When the lock does stop you**, the same on every file system,
local disks included: another program has the file open.

| The file is already open for | A second program opens it to | Result |
|:--|:--|:--|
| reading | read | works |
| reading | write | `BlockingIOError: … unable to lock file, errno = 11, … 'Resource temporarily unavailable'` |
| writing | read | the same error; `h5ls` says only `unable to open file` |
| writing | read, with `HDF5_USE_FILE_LOCKING=FALSE` | opens (and may read a half-written file) |

That is locking doing its job; the fix is to close the file in the
other program, not to switch locking off.

Not tested: one node holding the file while another opens it; Lustre
or other file systems (none of the three uses one for these folders).

Versions: Python and `h5ls` use HDF5 2.2.0; rhdf5 carries its own
HDF5, 1.10.7.

## 3. Linux values (*Checks to capture* 1–3), Nova and WSL

§3–§7's files built from the pinned FASTQs on Nova's login node and on
WSL (Ubuntu 26.04.1, uutils coreutils 0.10.0).

- `read_stats.tsv`: 100,001 lines, 4,876,261 bytes, MD5
  `1e032539741a28ae8315f14aca7694e6`, as on the Mac. 87 missing `gc`;
  the per-mate check is 32.05 / 3049 and 31.94 / 4252.
- Every `od` and `wc` box prints exactly as in the plan, with GNU and
  with uutils.
- The pre-flight lines (14) succeed on WSL: Python's prints nothing,
  R's prints arrow's "Attaching package" note.

**What `file` says:**

| File | 5.39 (Nova) | 5.46 (Ubuntu 26.04) |
|:--|:--|:--|
| FASTQ, text, `.bai`, `.rds` | as the plan shows | the same |
| BAM | `Blocked GNU Zip Format (BGZF; gzip compatible), block length 492` | `gzip compressed data, extra field, original size modulo 2^32 0` |
| `.pkl` | `XENIX 8086 relocatable or 80286 small model` | `XENIX 8086 relocatable or i286 small model` |
| Parquet | `Apache Parquet` | the same |
| `.h5ad` | `Hierarchical Data Format (version 5) data` | the same |
| Feather | `data` | the same |

So §1 gained one line, `gzip -dc … | head -c 4 | od -c`, which prints
`B A M 001` (*checked* on WSL).

**Sizes.** All the same as on the Mac except the gzipped table: 888,092
bytes with GNU gzip (1.12 and 1.14), 888,567 with Apple's.

The first run on Nova gave a slightly larger `.rds` (811,603) and R
Parquet file (1,202,713). Cause: that SSH session had no UTF-8 locale,
and R records the session's text encoding in the file. Setting
`LC_ALL=C` on WSL gives the same two sizes; with UTF-8 they are 811,589
and 1,202,691, as on the Mac.

## 4. Chapters 13–16 with pyarrow installed (*Checks to capture* 16), Mac

Run 2026-12-14 on osx-64: the same scripts (`ch13_values.py`,
`ch14_values.py` with its R part, `ch15_values.sh`, `ch16_values.sh`) in
two copies of the book, one with the `2026-12-10-ch16` pair (no pyarrow),
one with the combined pair. Both pairs installed fresh with
`pixi install --locked`; the combined one took 56 s and 2.9 GB. No
existing package changed version; 135 were added.

- All eight runs exit 0. Every value, message, and table is the same,
  and `quality-hist.png` is identical byte for byte.
- What differs changes on every run anyway: dates, run times, the
  order of a progress line, and the temporary folder names in the BAM
  header (so the BAM, CRAM, and `.sam.gz` sizes move by 1–2 bytes).
- `import pandas` takes about 3 s with pyarrow, 1.5 s without.
- `ch15_archives.sh` was not run: it builds its own environment.

## Still open

- osx-arm64 install, and the upgrade from the last
  published pair (13).
