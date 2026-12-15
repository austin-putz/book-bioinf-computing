---
title: "Chapter 17: Checks on Linux"
subtitle: "Fresh installs and every captured value on Nova, Ceres, Ubuntu 26.04 (Docker), and WSL"
date: 2026-12-14
---

The Chapter 17 plan (`chapter_17.md`, *Checks to capture*) left two
items for Linux: **1**, a fresh install of the new environment on
linux-64 (size, time, the post-link warning), and **12**, the
chapter's values on a cluster. Claude ran both on 2026-12-14 (Austin:
ISU VPN up, Ceres signed in with Login.gov, Docker running, then the
Windows PC's WSL over SSH).

**Nothing in the reader-facing folders was changed.** On each cluster
everything ran in a new check folder in project storage,
`…/<user>/bioinf-computing-checks/ch17`, holding a copy of
`setup/pixi.toml` + `pixi.lock` (the committed-to-be pair, the same
on every machine), the two snapshot scripts (`08_align.sh`,
`09_check_annotation.sh`), and `scripts/ch17_values.{sh,R,py}`.

## 1. Fresh install, login node (*Checks to capture* 1)

`login.sh`: `pixi install --locked` into an empty `.pixi`, then the
post-link setting and `pixi reinstall bioconductor-genomeinfodbdata`
as Chapter 2 says, then versions and the R load time.

| | Nova (AlmaLinux 9.6) | Ceres (RHEL 9.8) | Docker (Ubuntu 26.04.1, cold cache) |
|:--|:--|:--|:--|
| `pixi install --locked` | 86 s | 178 s | inside `run.sh 18`: 94 s for the whole test |
| post-link warning | the same as Chapter 2 shows | the same | the same |
| reinstall of `genomeinfodbdata` | 13 s | 9 s | (in the test) |
| environment (`du -sh`) | 2.5 GB (apparent 3.4 GB) | 3.4 GB | 3.6 GB |
| files | 79,137 | 79,137 | 79,137 |
| `library(rtracklayer); library(VariantAnnotation)` | 10 s | 12 s | not timed |

Versions, the same everywhere (and on the Mac): bedtools 2.31.1,
bcftools 1.24, tabix (htslib) 1.24, pyranges1 1.5.1, pysam 0.24.1,
rtracklayer 1.66.0, VariantAnnotation 1.52.0, pixi 0.84.2.

- **Chapter 17 adds about 0.2 GB and 4,700 files** to the environment
  (Chapter 16's checks: 2.3 GB and 74,398 files on Nova).
- **The post-link warning is unchanged** (still only
  `genomeinfodbdata`), so Chapter 2's text needs no change.
- **Loading the two R packages takes 10–12 s on a login node**
  (about 7 s on the Mac). The chapter gives no time; a pause before
  the first output is normal.

## 2. Every value, in a job (*Checks to capture* 12)

`values.sbatch` (4 CPUs, 8 GB, 30 min) runs `scripts/ch17_values.sh`,
which builds the Chapter 16 state (STAR index, alignment) and checks
every number, status, and message the chapter shows. The downloads
were done on the login node first; the job then found them by MD5.

| | Nova (`nova22-46`) | Ceres (`ceres20-compute-56`) | Docker (Ubuntu 26.04) |
|:--|:--|:--|:--|
| checks passed (`ok` lines) | 93 of 93 | 93 of 93 | 93 of 93 |
| whole run | 72 s (`sacct` Elapsed) | 80 s | 132 s (2 threads) |
| peak memory (`MaxRSS`) | 1.1 GB | 1.1 GB | not measured |
| `TMPDIR` | `/tmp` | `/tmp` | — |

**Every value matches the Mac**, including the bedtools and bcftools
messages the chapter quotes. On Ubuntu 26.04 (uutils core tools for
`md5sum`, `sort`, `cut`, `wc`) nothing differed either: the chapter's
`LC_ALL=C sort -k1,1 -k2,2n` and the other text tools give the same
output.

## 3. The catch-up test on Ubuntu 26.04

`HOME` fresh, pixi not installed: `bash tests/catchup/run.sh 18` ran
the catch-up script (which installs pixi and the environment), then
`ch18.sh` (the script on the project, the small GTF, eight
breakages, Chapter 18's `file` line), then the second run: **PASS**.
The `file` line works with Ubuntu's `file` too (the test accepts both
"Blocked GNU Zip Format" and older "gzip compressed data" for the BAM).

## 4. WSL (Windows PC, Ubuntu 26.04.1)

The same steps as in Docker, over SSH, in a throwaway home
(`HOME=~/wsl17-check`, so pixi and its cache started empty and the
reader's own folders were not touched):

| Check | Result |
|:--|:--|
| `run.sh 18` (installs pixi and the environment, cold cache) | **PASS**, 66 s |
| environment | 3.6 GB, 79,137 files |
| post-link warning | the same as Chapter 2 shows |
| `ch17_values.sh` | 93 of 93 checks pass, 44 s |

One practical note for later SSH checks: with the ISU VPN on, SSH to
WSL over Tailscale stalled at the key exchange (the default
post-quantum `sntrup761x25519` packet is large and was dropped);
`-o KexAlgorithms=curve25519-sha256` worked, and so does disconnecting
the VPN (Cisco Secure Client).

## Left

- `~/wsl17-check` on WSL (the throwaway home, about 4 GB with its pixi
  cache) can be deleted when Austin says.
- The check folders stay until Austin says to delete them (paths in
  `_private/cluster-accounts.md`).
