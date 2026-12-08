---
title: "Book folder and catch-up script: hands-on checks"
subtitle: "Steps 1 and 8 of book_folder_setup.md · round 1 (assumptions) and round 2 (the script on Nova and Ceres)"
date: 2026-11-27
---

These checks test the assumptions in `book_folder_setup.md` (one book
folder, the link to put it elsewhere, the catch-up script) before any
chapter changes. They come in two rounds:

- **Round 1 (now): assumptions.** Does pixi work through a link and from
  subfolders, does rsync follow the link, what does `rm` do to a link,
  can the scheduler be detected. Mostly done by Claude over SSH.
- **Round 2 (later): the script itself.** Once
  `bioinf-computing-setup.sh` exists, run it on every system. That
  walkthrough is added here when the script is written.

**Priority** if time is short: Docker (Ubuntu 26.04) already covered
the Linux-side checks, so WSL Part 1 is now a short confirmation on a
real machine: it adds the full Ubuntu install's `~/.bashrc` and tools
(is `rsync` there?), a real terminal, and the `/mnt/c` timing.
Recommended, not blocking. Everything else is optional.

---

## Done by Claude, 2026-11-27 (no action needed)

All tests used throwaway names (`bc-linktest`, `bc-rmlink`), never
`~/bioinf-computing`, and were deleted afterwards. Jobs were 1 CPU,
1 GB, 5 minutes.

### Mac (Intel, macOS 15.7, pixi 0.84.2)

| Check | Result |
|:--|:--|
| `pixi install --locked` through a link | ✓ 4.6 s (warm cache) |
| `pixi run seqkit` from `ch06/`, `practice/share/` | ✓ finds the parent `pixi.toml` |
| `pwd` inside `pixi run` | prints the **real** path, not the link |
| rsync into a linked folder, with and without trailing `/` | ✓ writes into the real folder, link kept; `--exclude='ch[0-9][0-9]/' --exclude='practice/'` works |
| `rm -r link/` (GNU and Apple `rm`) | **deletes the whole real folder**, leaves a dangling link |
| pixi installer options | `PIXI_VERSION` pins, `PIXI_NO_PATH_UPDATE` stops the `~/.bashrc` edit |
| stock tools | `/bin/bash` 3.2.57, `md5sum`, `shasum`, `curl`, `tar` (bsdtar); `/usr/bin/git` is Apple's stub (opens an install dialog without Command Line Tools) |

### Nova, Ceres, Atlas

Real folder in work/project storage, `~/bc-linktest` linking to it,
files pushed from the Mac through the transfer node.

| Check | Nova | Ceres | Atlas |
|:--|:--|:--|:--|
| OS, `rm` | AlmaLinux 9.6, GNU 8.32 | RHEL **9.8**, GNU 8.32 | Rocky 9.6, GNU 8.32 |
| rsync via transfer node into the link | ✓ `nova-dtn` (home mounted) | ✓ `ceres-dtn` | ✓ `atlas-dtn` (first try dropped the connection; retry fine) |
| `--exclude` for `ch??/`, `practice/` | ✓ | ✓ | ✓ |
| `pixi install --locked` through link, login node | ✓ 13 s | ✓ but **4 min 35 s** (warm cache; was 54 s on 2026-11-22) | ✓ |
| `pixi run` from `ch06/` | ✓ | ✓ | ✓ |
| `pwd` / inside `pixi run` | `/home/…/bc-linktest/ch06` / real `/work/…` path | same pattern | same pattern |
| compute node: `cd ~/bc-linktest/ch06 && pixi run seqkit version` | ✓ `nova18-70` | ✓ `ceres20-compute-5` | ✓ `atlas-0002` |
| `sbatch` on `PATH` | login and job: `/usr/bin/sbatch` | same | login and job: `/opt/slurm/bin/sbatch` |
| `SLURM_JOB_ID` | empty on login, set in job | same | same |
| `rm -r link/` | `cannot remove '…/': Not a directory`, status 1, **contents deleted**, empty real folder and link left | same | same |
| `rm -rf link/` | status 0, **contents deleted silently** | same | same |

**Findings that change the plan:**

1. **`rm` on a link with a trailing slash loses data everywhere.** On
   macOS the whole real folder goes; on Linux its contents go (with an
   error from `-r`, silently with `-rf`). Chapter 2's pitfall: delete
   the link with `rm ~/bioinf-computing` (no slash), never `rm -r`.
2. **Remote commands and scripts may not see pixi.** On Atlas,
   Austin's `~/.bashrc` returns early for non-interactive shells
   (`if [ -z "$PS1" ]; then return; fi`, line 34) and the pixi lines
   come after it, so `ssh atlas 'pixi …'` says `command not found`.
   Ubuntu's default `~/.bashrc` has the same early return (`case $- in
   *i*) ;; *) return;; esac`). So: the script calls `~/.pixi/bin/pixi`
   by full path and never relies on `~/.bashrc`; its marked block goes
   where non-interactive shells read it, or the script warns when the
   block sits after an early return. Jobs are fine: `sbatch` and `srun`
   copy the login shell's environment.
3. **Without `PIXI_CACHE_DIR` in the job's environment** (tested with
   `bash --norc`), pixi on Atlas warned that the home cache is on a
   network filesystem and moved it to node-local scratch for that run.
   Harmless, but it confirms `PIXI_CACHE_DIR` belongs in the block that
   every shell reads.
4. **`pixi install` on a login node can be slow** (Ceres 4.5 min
   today). Keep the script's "rerun inside `srun`" advice, and print
   a "this can take several minutes on a cluster" line before
   installing.
5. Ceres is now RHEL 9.8 (was 9.6 in the Chapter 5–7 checks).

### Docker, Ubuntu 26.04 (uutils core tools)

`ubuntu:26.04` image (Ubuntu 26.04.1 LTS, bash 5.3.9), a normal user
made with `useradd -m` so `~/.bashrc` is Ubuntu's default. (The pull
hung with the ISU VPN on; fine with it off.)

| Check | Result |
|:--|:--|
| core tools | uutils 0.10.0 for `ls`, `md5sum`, `readlink`, `ln`; **GNU 9.7** for `rm`, `cp` |
| pixi installer, `PIXI_VERSION=v0.84.2 PIXI_NO_PATH_UPDATE=1` | ✓ pixi 0.84.2, `~/.bashrc` untouched |
| installer telemetry | prints "Sending an anonymous installation ping to prefix.dev … Set `PIXI_NO_TELEMETRY=1`" |
| default `~/.bashrc` | `*) return;;` at line 8 (early return for non-interactive shells) |
| marked block appended at the end of `~/.bashrc` | `bash -c 'command -v pixi'` → not found; `bash -ic` → found. **Confirms finding 2** |
| `pixi install --locked` through link (cold cache) | ✓ 13 s |
| `pixi run` from `ch06/` | ✓; `pwd` link path outside, real path inside |
| `md5sum -c` (uutils) | ✓ GNU format, `a.txt: OK` |
| `rm -r link/` (GNU 9.7) | `Not a directory`, status 1, contents deleted (as the clusters) |
| `rm -rf link/` | status 0, contents deleted |
| `rsync` | **not installed** in the minimal image (check WSL) |
| `sbatch` | absent, as expected |

Two more findings:

6. **Telemetry.** pixi's installer sends an anonymous install ping
   unless `PIXI_NO_TELEMETRY=1` (or `DO_NOT_TRACK=1`) is set. Decide
   whether the script sets it (lean: yes, and say so in Chapter 2).
7. **rsync may be missing** on a fresh Ubuntu/WSL. It is not in the
   book's `pixi.toml`; Chapter 9 already has readers install a current
   `rsync` and `tmux` on the laptop. Add both to the script's
   check-and-point list for N ≥ 10.

---

## Part 1: WSL (Windows PC, Ubuntu 26.04) — required

Needs: the Windows PC with Ubuntu under WSL and pixi installed (Chapter
2). About 15 minutes. Everything happens in throwaway folders,
`~/bc-real` and the link `~/bc-linktest`, deleted at the end. Nothing
edits a startup file.

**Recording:** each block writes its output to a file in your home,
`~/bc-checks-wsl.txt`. Paste that file into the chat at the end (or
copy it to the Mac).

### 1.1 Tools and startup files

Paste in one go:

```bash
{
h() { printf '\n=== %s\n' "$*"; }
h machine
grep PRETTY_NAME /etc/os-release; echo "bash $BASH_VERSION"
for t in ls rm md5sum readlink ln; do $t --version 2>&1 | head -n 1; done
h tools
command -v curl git tar pixi; pixi --version
h "early return in ~/.bashrc (line numbers)"
grep -n 'return' ~/.bashrc | head -n 5
grep -n 'pixi\|PIXI' ~/.bashrc
h "does a non-interactive shell see pixi?"
bash -c 'command -v pixi || echo "pixi not found (non-interactive)"'
} 2>&1 | tee ~/bc-checks-wsl.txt
```

**Record:** the file. The last section tells us whether WSL's
`~/.bashrc` hides pixi from scripts (finding 2 above).

### 1.2 pixi through a link, from a subfolder

Uses the book's `pixi.toml` and `pixi.lock` from your existing
`~/bioinf-computing` (Chapter 2). If you don't have it, replace the
two `cp` lines with the `curl` lines from Chapter 2.

```bash
{
h() { printf '\n=== %s\n' "$*"; }
mkdir -p ~/bc-real && ln -sfn ~/bc-real ~/bc-linktest
cp ~/bioinf-computing/pixi.toml ~/bioinf-computing/pixi.lock ~/bc-linktest/
h "pixi install through the link"
cd ~/bc-linktest && time pixi install --locked
h "pixi run from a subfolder"
mkdir -p ~/bc-linktest/ch06 && cd ~/bc-linktest/ch06
pwd
pixi run bash -c 'pwd; which seqkit; seqkit version'
} 2>&1 | tee -a ~/bc-checks-wsl.txt
```

**Record:** appended to the same file. Expect `✔ The default
environment has been installed.`, then `/home/<you>/bc-linktest/ch06`,
then the real path `/home/<you>/bc-real/ch06` inside `pixi run`.

### 1.3 `md5sum -c` and `rm` on a link (uutils)

```bash
{
h() { printf '\n=== %s\n' "$*"; }
cd ~/bc-linktest
h "md5sum -c"
echo hello > a.txt && md5sum a.txt > sums.md5 && cat sums.md5 && md5sum -c sums.md5
h "rm -r on a link with a trailing slash"
mkdir -p ~/bc-rmtest && touch ~/bc-rmtest/f && ln -sfn ~/bc-rmtest ~/bc-rmlink
rm -r ~/bc-rmlink/; echo "status $?"
ls -ld ~/bc-rmlink; ls -la ~/bc-rmtest
command rm -f ~/bc-rmlink; command rm -rf ~/bc-rmtest
} 2>&1 | tee -a ~/bc-checks-wsl.txt
```

**Record:** appended. Linux clusters said `Not a directory`, status 1,
and the file `f` was gone.

### 1.4 Optional: a slow Windows folder

Only if you want to see why the book warns against `/mnt/c`. Replace
`<WindowsUser>`:

```bash
mkdir -p /mnt/c/Users/<WindowsUser>/bc-slow && cd /mnt/c/Users/<WindowsUser>/bc-slow
cp ~/bioinf-computing/pixi.toml ~/bioinf-computing/pixi.lock .
time pixi install --locked 2>&1 | tail -n 1 | tee -a ~/bc-checks-wsl.txt
cd ~ && command rm -rf /mnt/c/Users/<WindowsUser>/bc-slow
```

**Record:** the `real` time, beside 1.2's.

### 1.5 Clean up

```bash
cd ~ && command rm -f ~/bc-linktest && command rm -rf ~/bc-real
ls -ld ~/bc-* 2>&1
```

Only `~/bc-checks-wsl.txt` should be left. Paste it into the chat.

::: {.callout-note}
## WSL result, 2026-12-01: 1.1–1.4 done (by Claude, over SSH)

Ubuntu 26.04.1 LTS under WSL2, bash 5.3.9, pixi 0.84.2 (installed in
Chapter 2). Project files from commit 2530369, not from the reader's
`~/bioinf-computing`, which was left alone. All test folders sat
inside `~/bioinf-computing-checks/bc/` (`bc-real`, link
`bc-linktest`, `bc-rmtest`, link `bc-rmlink`), output in
`bc-checks-wsl.txt` there. Another check run (Chapters 11–13) was
using the machine at the same time.

- **1.1 core tools:** uutils **0.8.0** for `ls`, `md5sum`, `readlink`,
  `ln` (Docker's image had 0.10.0); GNU 9.7 for `rm`, `cp`, as in
  Docker. `curl`, `git`, `tar`, `rsync` all in `/usr/bin`.
- **rsync is there by default:** 3.4.1 (protocol 32), installed with
  the WSL image itself (in the image's first `apt-get` line, not
  marked manual), with `tmux` and GNU `time`. So the gap is the
  minimal Docker image, not WSL.
- **Non-interactive shell does not see pixi:** `~/.bashrc` has the
  default early return at line 8 and the installer's `PATH` line at
  line 119. `bash -c 'command -v pixi'` → not found; `bash -ic` →
  `~/.pixi/bin/pixi`. Plain `ssh <machine> 'pixi …'` also fails.
  **Confirms finding 2** on a real machine.
- **1.2:** `pixi install --locked` through the link → `✔ The default
  environment has been installed.` (0.6 s, packages cached). From
  `bc-linktest/ch06`: shell `pwd` is the link path; inside `pixi run`
  the **real path** `…/bc-real/ch06`; seqkit from `bc-real/.pixi`,
  v2.14.0.
- **1.3:** `md5sum -c` (uutils) → `a.txt: OK`, GNU format. `rm -r
  bc-rmlink/` (GNU 9.7) → `Not a directory`, status 1, **contents
  deleted**, link and empty real folder left. `rm -rf bc-rmlink/` →
  status 0, contents deleted. Same as the clusters and Docker.
- **1.4 `/mnt/c`:** the same install in a folder under
  `/mnt/c/Users/<WindowsUser>/` took **49 s** (vs 0.6 s in the Linux
  home, same warm cache; pixi cannot hard-link across the two file
  systems, so it copies 1.3 GB). `pixi run seqkit version` there:
  0.5 s. Folder deleted afterwards.
- **Installer:** run with a throwaway `HOME` and `PIXI_HOME` (so the
  real install and `~/.bashrc` were not touched),
  `PIXI_VERSION=v0.84.2 PIXI_NO_PATH_UPDATE=1 PIXI_NO_TELEMETRY=1`:
  pixi 0.84.2 installed, "No path update because PIXI_NO_PATH_UPDATE
  is set", the copied default `.bashrc` and `.profile` unchanged
  (same md5), and **no telemetry message** (Docker printed one without
  `PIXI_NO_TELEMETRY`). The real `~/.bashrc` also unchanged.

Not cleaned up (Austin decides): `~/bioinf-computing-checks/bc/`
(about 380 MB, mostly `bc-real/.pixi` and the test pixi).
:::

---

## Part 2: Apple silicon Mac (optional, only if you have one)

Nothing in round 1 depends on the chip; skip unless convenient. If you
do: Part 1.2 and 1.3 work unchanged in a Mac terminal (bash, after
Chapter 1's setup), writing to `~/bc-checks-mac-arm.txt` instead.

::: {.callout-note}
## Result, 2026-11-30: 1.2 and 1.3 done (borrowed M1, over SSH)

macOS 27.2.1, stock tools (no Homebrew, so not Chapter 1's GNU
setup), pixi 0.85.0, project files from commit b95c0da.

- **1.2:** `pixi install --locked` through `~/bc-linktest` → `✔ The
  default environment has been installed.` (1.0 s, packages already
  cached). From `~/bc-linktest/ch06`: shell `pwd`
  `/Users/<you>/bc-linktest/ch06`; inside `pixi run` the **real path**
  `/Users/<you>/bc-real/ch06`; seqkit from `bc-real/.pixi`, v2.14.0.
  Same as every other machine.
- **1.3:** `md5sum` exists on stock macOS (`/sbin/md5sum`); `md5sum -c`
  → `a.txt: OK`. `rm -r ~/bc-rmlink/` → **status 0, the whole target
  folder gone** and the link left dangling, as on the Intel Mac (BSD
  `rm`); Linux removes only the contents and fails with `Not a
  directory`.
:::

---

## Results table

| Check | Mac (Intel) | Mac (M1) | Nova | Ceres | Atlas | WSL | Docker 26.04 |
|:--|:--:|:--:|:--:|:--:|:--:|:--:|:--:|
| pixi install through link | ✓ | ✓ | ✓ | ✓ (slow) | ✓ | ✓ | ✓ |
| pixi run from subfolder | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `pwd` inside pixi run = real path | yes | yes | yes | yes | yes | yes | yes |
| rsync into link (transfer node) | ✓ (local) | — | ✓ | ✓ | ✓ | — | — |
| compute node through link | — | — | ✓ | ✓ | ✓ | — | — |
| `sbatch` detectable | — | — | ✓ | ✓ | ✓ | — | — |
| `rm -r link/` | whole folder gone | whole folder gone | contents gone | contents gone | contents gone | contents gone | contents gone |
| non-interactive shell sees pixi | — | — | yes | yes | **no** (early return) | **no** (default `~/.bashrc`) | **no** (default `~/.bashrc`) |
| `md5sum -c` | GNU (book outputs) | ✓ `/sbin/md5sum` | ✓ (Ch 9) | GNU 8.32, not run | GNU 8.32, not run | ✓ uutils 0.8.0 | ✓ uutils |
| pixi installer pinned, no `~/.bashrc` edit | — | — | — | — | — | ✓ (throwaway `HOME`) | ✓ |
| `rsync` installed by default | Apple's old one | `openrsync` (protocol 29, "2.6.9 compatible") | yes | yes | yes | yes, 3.4.1 (in the WSL image) | no (minimal image) |

---

## Round 2 result, 2026-12-07: the script on Nova and Ceres (by Claude, over SSH)

Each cluster got a throwaway area in project storage (`<storage>/bfs-round2/`)
with a fake `home/` and `storage/`, so Austin's own folders were not
touched. The script was the published one, fetched with `curl` from
`setup-url` (GitHub `main`), as a reader would. pixi 0.84.2,
`PIXI_CACHE_DIR` already set (warm cache). Atlas not run (not asked
for this time).

| Check | Nova | Ceres |
|:--|:--|:--|
| first run without `--dir` | ✗ "on a cluster the first run needs --dir", exit 1 | (same script; not repeated) |
| `setup.sh 10 --dir <storage>` | Ready, 40 s | Ready, 77 s |
| `~/bioinf-computing` | link to `<storage>/bioinf-computing` | same |
| `bioinf-computing-shared` | beside the book folder | same |
| `tests/catchup/ch10.sh` | pass | pass |
| second run | no `+` lines (only ○ git identity) | same |
| staging job (`project=$PWD`), submitted from `~/bioinf-computing` | `done: 3 lines in <home>/bioinf-computing/results/sorted_counts.tsv` | same |
| job's `$PWD` / `pwd -P` | link path / `/work/…` path | (same staging output) |
| `ok` job | COMPLETED, prints `ok` | same |
| `typo` job | FAILED 127:0, `bash: <home>/bioinf-computing/src/01_count_raeds.sh: No such file or directory` | same |

Chapter 9 from the Mac, with a test link in Nova's real home
(`~/bfs-round2-bioinf` → `<storage>/bfs-round2/rsync-target/bioinf-computing`)
standing in for `~/bioinf-computing`:

- **First copy** (Ch 9's command, remote path `nova-dtn:bfs-round2-bioinf/`,
  relative to home): files landed in `/work`, the link stayed a link,
  `md5sum -c` OK; `.pixi`, `results`, `logs`, `ch01/`, `ch03/`, `ch05/`,
  `ch11/`, `ch13/`, and `practice/` stayed behind; `data/ref` arrived as
  the laptop's link (dangling), as Ch 9 says.
- **Update** (Ch 9's later command, adds `--exclude /.git/ --exclude /data/ref`),
  after relinking `data/ref` on the cluster: the cluster's `data/ref` was
  kept, a changed `NOTEBOOK.md` came across.

**Changed in the book:** Chapter 10's staging-job capture (was the old
`/work/<group>/<netid>/…` output of 2026-11-23) is now the 2026-12-07
Nova capture, `done: 3 lines in /home/<netid>/bioinf-computing/…`, with
a sentence on why the path starts with `/home`. The `typo` output
already matched.
