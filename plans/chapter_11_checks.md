---
title: "Chapter 11: Hands-on checks for Austin"
subtitle: "What to run on WSL, Nova, the Mac, and (optional) Ceres and an Apple silicon Mac"
date: 2026-11-24
---

These are the checks Chapter 11 still needs from machines I can't
reach from here. They come from *Checks to capture* in
`chapter_11.md` (items 1–4); item 5 (what each tool is written in) is
mine and listed at the end.

**What is already done**, so you don't repeat it:

- **Intel Mac (osx-64, Xcode installed), 2026-11-24:** `file -L` on
  `seqkit`, `python3.12`, `Rscript`, `R`, `shellcheck`; `python` is a
  link to `python3.12`; the read count in AWK, R, Python, Perl, and C
  (50000 each, as `seqkit stats -T`); the `count_lines` build below
  (`x86_64-apple-darwin13.4.0-clang`, `Mach-O 64-bit executable
  x86_64`, 8,584 bytes, links only `/usr/lib/libSystem.B.dylib`, runs
  outside pixi, "up to date" on the second `make`, a five-line input
  stops with a warning and status 1).
- **The lockfile:** `make` 4.4.1 and a C compiler for all three
  platforms (GCC 16 on `linux-64`, clang 23 on both Macs), and
  `__glibc=2.28` for `linux-64`.

**How to work.**

- Each machine has its own part. Do them in any order and skip what
  you can't do yet.
- Everything runs in two throwaway folders, `~/bioinf-computing-checks`
  and `~/bioinf-computing-ch11` (the chapter's own scratch folder).
  Delete both at the end with `rm -r ~/bioinf-computing-checks
  ~/bioinf-computing-ch11`.
- Nothing here edits a startup file, installs anything, or changes the
  book environment. The build makes one small program in
  `~/bioinf-computing-ch11`.
- On a cluster, all of this is light enough for a login node: a
  17-line C program compiles in about a second. No jobs are needed.
- **Recording:** Block A writes its output to
  `~/bioinf-computing-checks/ch11-<machine>.txt`. Paste that file into
  the chat (or copy it to the laptop with `scp`, Chapter 9). For the
  few lines you type by hand, paste what the terminal shows. Replace
  your user name with `you` and group or project names with `<group>`
  if you prefer.

**Priority** if time is short:

1. WSL, Part 1 (Linux `file` wording and the Linux build).
2. Nova, Part 2.1 and 2.2 (cluster wording and the `Exec format error`).
3. Everything else.

---

## The shared block

### Block A: paste this; it saves everything to a file

One paste. **Edit the first line** to point at the book project on
that machine: `~/bioinf-computing` on WSL and the Mac; the cluster
project folder from Chapter 9 on a cluster
(`/work/<group>/<netid>/bioinf-computing` on Nova,
`/project/<project>/<user>/bioinf-computing` on Ceres). If the
project has no `data/raw/SRR6357070_1.fastq.gz`, the block downloads
the same file from the book's pinned commit (2.2 MB) into the checks
folder.

```bash
proj=~/bioinf-computing        # EDIT on a cluster: the project folder from Chapter 9
mkdir -p ~/bioinf-computing-checks ~/bioinf-computing-ch11 && {
h() { printf '\n=== %s\n' "$*"; }
h machine
hostname -s
grep PRETTY_NAME /etc/os-release 2>/dev/null || sw_vers
uname -sm

h "pixi and the project"
command -v pixi; pixi --version
cd "$proj" && pwd

h "ch11 check: file -L on four programs, then the script"
pixi run bash -c 'file -L "$(command -v seqkit)" "$(command -v python)" "$(command -v Rscript)" "$(command -v R)" "$(command -v shellcheck)"'
pixi run bash -c 'ls -l "$(command -v python)"; head -n 1 "$(command -v R)"'
file src/01_count_reads.sh
head -n 1 src/01_count_reads.sh

h "compiler and make inside the environment"
pixi run bash -c 'echo "CC=$CC"; command -v make cc gcc "$CC"; make --version | head -n 1; "$CC" --version | head -n 1'

h "test file"
fq="$proj/data/raw/SRR6357070_1.fastq.gz"
if [ ! -f "$fq" ]; then
  fq=~/bioinf-computing-checks/SRR6357070_1.fastq.gz
  [ -f "$fq" ] || curl -fsSL -o "$fq" \
    https://raw.githubusercontent.com/nf-core/test-datasets/9dd6d014f560e182047992834a8d267214fbccd1/testdata/GSE110004/SRR6357070_1.fastq.gz
fi
echo "$fq"

h "build count_lines with the environment's make and compiler"
cd ~/bioinf-computing-ch11
cat > count_lines.c <<'EOF'
/* count_lines.c: count the reads in uncompressed FASTQ on standard input.
   Assumes exactly 4 lines per read; stops with a warning otherwise. */
#include <stdio.h>

int main(void) {
    unsigned long long lines = 0;
    int c;
    while ((c = getchar()) != EOF)
        if (c == '\n')
            lines++;
    if (lines % 4 != 0) {
        fprintf(stderr, "count_lines: %llu lines is not a multiple of 4\n", lines);
        return 1;
    }
    printf("%llu\n", lines / 4);
    return 0;
}
EOF
printf 'count_lines: count_lines.c\n\t$(CC) -O2 -o count_lines count_lines.c\n' > Makefile
rm -f count_lines
pixi run --manifest-path "$proj/pixi.toml" make; echo "make status $?"
file count_lines
wc -c < count_lines

h "which libraries it needs (Linux: ldd; Mac: otool)"
ldd ./count_lines 2>/dev/null || otool -L count_lines
command -v objdump >/dev/null &&
  objdump -T count_lines 2>/dev/null | grep -o 'GLIBC_[0-9.]*' | sort -Vu | tail -n 1
ldd --version 2>/dev/null | head -n 1

h "run it outside pixi"
gzip -dc "$fq" | ./count_lines; echo "status $?"
printf 'a\nb\nc\nd\ne\n' | ./count_lines; echo "status $?"

h "make again, then after touch"
pixi run --manifest-path "$proj/pixi.toml" make
touch count_lines.c
pixi run --manifest-path "$proj/pixi.toml" make

h "seqkit for comparison"
pixi run --manifest-path "$proj/pixi.toml" seqkit stats -T "$fq"

h "java and perl on this machine (recognition only)"
if command -v java >/dev/null; then command -v java; java -version 2>&1 | head -n 1; else echo "no java on PATH"; fi
if command -v perl >/dev/null; then command -v perl; perl -e 'print "perl $^V\n"'; else echo "no perl"; fi
} 2>&1 | tee ~/bioinf-computing-checks/ch11-$(hostname -s).txt
```

**Record:** the file `ch11-<machine>.txt`.

What each section checks:

| Section | What it settles | Plan item |
|:--|:--|:--|
| machine, `uname -sm` | `tbl-platform-names` (`Linux x86_64` → `linux-64`) | check 1 |
| `file -L` on the programs | exact Linux wording for the chapter's check and `tbl-file-output` (expected something like `ELF 64-bit LSB pie executable, x86-64, … dynamically linked …`); whether `seqkit` shows as statically linked | check 1 |
| `python` link, `R`'s first line | that the check's `python` and `R` behave as on the Mac (a link; a `#!/bin/sh` launcher) | check 1 |
| compiler and make | what `$CC` is on `linux-64` (expected `x86_64-conda-linux-gnu-cc`) and whether plain `cc`/`gcc` exist in the environment | check 2 |
| build, `file`, size | the Linux build line and `file` output for §7 | check 2 |
| `ldd`, `objdump`, `ldd --version` | that `./count_lines` needs only the system C library, so it runs outside pixi; the newest glibc version it needs vs the machine's own glibc (supports "one Linux build runs on many clusters") | check 2 |
| run outside pixi | 50000, status 0; the five-line warning, status 1 | check 2 |
| make again | `make: 'count_lines' is up to date.`, then a rebuild after `touch` | §7 |
| seqkit | the same 50000 | §5 |
| java, perl | recognition only: is either on a plain login node? (Not needed for the chapter; one line each.) | §6, §8 |

---

## Part 1: WSL (Windows PC, Ubuntu 26.04)

Needs: Ubuntu under WSL with Chapter 2's setup done, so
`~/bioinf-computing` and its `pixi.toml` exist. About 5 minutes.

### 1.1 Block A

Open an Ubuntu window and paste **Block A** with the first line as
written (`proj=~/bioinf-computing`).

**Record:** `ch11-<machine>.txt`.

Notes for reading it:

- WSL runs uutils for some core tools (Chapter 7 §9), but `file`,
  `ldd`, and `make` are not part of that, so their wording should match
  other Linux systems.
- If `pixi run` says it cannot find a `pixi.toml`, Chapter 2's setup is
  missing on WSL. Record that and skip to Part 2; Nova gives the same
  Linux answers.

### 1.2 Optional: does the WSL-built program run on Nova?

Only if WSL can reach Nova (an `ssh nova` alias or the full host
name). This tests the plan's claim that conda-forge's compiler targets
an older system, so a program built on Ubuntu 26.04 still runs on
Nova's AlmaLinux 9.

From WSL:

```bash
scp ~/bioinf-computing-ch11/count_lines nova:bioinf-computing-checks/count_lines_wsl
```

Then on Nova:

```bash
cd ~/bioinf-computing-checks
file count_lines_wsl
gzip -dc SRR6357070_1.fastq.gz | ./count_lines_wsl; echo "status $?"
```

(If `SRR6357070_1.fastq.gz` is not in that folder yet, run Block A on
Nova first; it downloads it there when the project has none, or use
the project's `data/raw/` copy.)

**Record:** both outputs. Either result is useful: it runs (expected,
because of the glibc baseline), or it fails with a `GLIBC_… not found`
message that `tbl-platform-errors` can quote from a real capture.

---

::: {.callout-note}
## WSL result (2026-12-01): 1.1 and 1.2 done, by Claude over SSH

Ubuntu 26.04.1 (WSL2, x86_64), pixi 0.84.2, `file` 5.46. Austin's
`~/bioinf-computing` there predates ShellCheck and has no `src/`, so
Block A ran on a fresh copy of the current `setup/pixi.toml` and
`pixi.lock` with Chapter 8's `src/01_count_reads.sh`, in
`~/bioinf-computing-checks/ch11/` (build folder `ch11/build`, not
`~/bioinf-computing-ch11`). Values in the results table's WSL column.

- Every `file` line has the same wording as Nova's older `file` 5.39.
- **Ubuntu has no system compiler or `make`** (`command -v cc gcc`
  prints nothing; no `build-essential`). The environment's `make` and
  `$CC` are the only ones, so the build works without `sudo apt
  install`.
- glibc 2.43 here against 2.34 on Nova; `count_lines` needs only
  `GLIBC_2.2.5` either way.
- **1.2:** the WSL-built `count_lines` (copied to Nova through the Mac,
  as WSL has no Nova login) runs there: `50000`, status 0. So there is
  no real `GLIBC_… not found` capture for `tbl-platform-errors`.
- The `uutils` core tools did not change any line here.
:::

## Part 2: Nova login node

Needs: a Nova login (ISU VPN off campus). About 10 minutes.

### 2.1 Block A

Log in as usual. Paste **Block A** with the first line changed to
your Nova project folder:

```bash
proj=/work/<group>/<netid>/bioinf-computing
```

**Record:** `ch11-<machine>.txt`.

What Nova adds beyond WSL: the wording on the cluster most readers
use, its older `file` (5.39) and glibc, and whether `java` or `perl`
is on a plain login node without `module load`.

### 2.2 A Mac program on Nova: `Exec format error`

**On the Mac first**, run **Block A** there with
`proj=~/bioinf-computing` (it gives a clean Mac capture of the same
sections, and leaves the Mac-built program in
`~/bioinf-computing-ch11`). Then copy that program to Nova:

```bash
scp ~/bioinf-computing-ch11/count_lines nova:bioinf-computing-checks/count_lines_mac
```

**Then on Nova:**

```bash
cd ~/bioinf-computing-checks
file count_lines_mac
./count_lines_mac; echo "status $?"
```

**Record:** both outputs. Expected: `file` reports a `Mach-O 64-bit
x86_64 executable`, and running it prints `-bash: ./count_lines_mac:
cannot execute binary file: Exec format error` with status **126**.
This is the main-path example in §3 and the answer to the
`binary-runs-anywhere` probe.

### 2.3 Optional: Java on Nova

Only if Block A showed `no java on PATH`. Recognition only, for the
sentence in §5 about `java -version`:

```bash
module spider openjdk 2>&1 | head -n 20
```

**Record:** the first lines (the versions offered). Do not load
anything; nothing in the chapter runs Java.

---

::: {.callout-note}
## Nova result (2026-11-30): 2.1–2.3 done, by Claude over SSH

Login node, `proj=/work/<group>/<netid>/bioinf-computing`. Values in
the results table's Nova column.

- **2.2:** `count_lines` built on the Intel Mac
  (`x86_64-apple-darwin13.4.0-clang`, 8,584 B), copied to Nova:
  `file` → `Mach-O 64-bit x86_64 executable,
  flags:<NOUNDEFS|DYLDLINK|TWOLEVEL|PIE>`; running it →
  `cannot execute binary file: Exec format error`, status **126**, as
  the plan says. (Run non-interactively, bash prefixed `bash: line
  81:`; an interactive login shows `-bash:`.)
- **2.3:** no Java on `PATH`. `module spider openjdk` lists 11.0.17,
  11.0.20.1, 11.0.23, 11.0.31, 17.0.5, 17.0.11 (two builds), 21.0.3,
  each with a hash suffix; `module spider java` finds nothing.
- The environment's `cc`/`gcc` are **not** in `.pixi` on Linux (both
  `/usr/bin`); only `$CC` (`x86_64-conda-linux-gnu-cc`, gcc 16.2.0) is
  the environment's. On the Macs `cc` is the environment's.
:::

## Part 3: Ceres (optional)

Nova is enough for the chapter. Ceres only adds a second cluster's
wording, which the chapter does not need (both run the same RHEL 9
versions of the tools, Chapters 5–7 checks).

Paste **Block A** with:

```bash
proj=/project/<project>/<user>/bioinf-computing
```

**Record:** `ch11-<machine>.txt`. Ignore the SCINet banner if it
appears on `scp`; it is harmless (Chapter 9).

---

::: {.callout-note}
## Ceres result (2026-11-30): done by Claude over SSH
Login node, project `/project/<project>/<user>/bioinf-computing`. Ceres
is now **RHEL 9.8** (9.6 in the Chapter 5–7 checks). Same as Nova in
every row. `file -L shellcheck` failed (`cannot open ''`): Austin's
Ceres project environment dates from 2026-11-22, before ShellCheck was
added, so it needs a `pixi install` from the current lock. No
`src/01_count_reads.sh` in that project.
:::

## Part 4: Apple silicon Mac or a Mac without Xcode (optional)

Only if one is available. Two separate questions:

1. **Apple silicon wording.** Paste **Block A** with
   `proj=~/bioinf-computing` (Chapter 2's setup done). Expected:
   `uname -sm` → `Darwin arm64`; `file` → `Mach-O 64-bit executable
   arm64`; `CC` an `arm64-apple-darwin…-clang`. This fills the
   `osx-arm64` row of `tbl-platform-names`.
2. **A Mac without Apple's developer tools.** First:

   ```bash
   xcode-select -p; echo "status $?"
   ```

   If that prints an error (no Command Line Tools and no Xcode), run
   Block A and record what `make` prints at the build step. **Do not
   install anything** for this check; if macOS offers to install the
   Command Line Tools, record the message and choose Cancel. This
   decides the wording of §7's "why optional".

**Record:** the outputs, labelled by machine.

::: {.callout-note}
## Apple silicon result (2026-11-30): done, over SSH

Borrowed M1 Mac (8 GB, macOS 27.2.1), book environment installed from
the commit's `setup/pixi.lock` (pixi 0.85.0, 8 s, 1.1 GB); Block A run
with `proj=~/bioinf-computing`. Values in the results table. All as
expected for `tbl-platform-names`' `osx-arm64` row: `uname -sm` →
`Darwin arm64`; `file` → `Mach-O 64-bit executable arm64`; `CC=arm64-apple-darwin20.0.0-clang`.

Two things to note in §7: the same `count_lines` is **33,576 bytes** on
arm64 against 8,584 on Intel (arm64 Mach-O files are padded to 16 KB
pages, so tiny programs are bigger; no book claim depends on the size,
but don't quote one size for "a Mac"). And `$CC` names
`darwin20.0.0` on arm64 against `darwin13.4.0` on Intel (the oldest
macOS each build targets).

Question 2 (a Mac without developer tools) could not be tested:
`xcode-select -p` → `/Library/Developer/CommandLineTools`. The Mac has
an old system Java (`/usr/bin/java` → OpenJDK 11.0.9.1, AdoptOpenJDK),
so Java was on `PATH` here before any environment.

`src/01_count_reads.sh` was not there (only the environment was set
up), so its two lines failed; that row is unaffected by the chip.
:::

---

## Part 5: mine, no action needed (checks 5 and the links)

From official pages, before drafting:

- What each tool in `tbl-tool-languages` is written in, from its
  documentation and build files: seqkit, ShellCheck, samtools,
  minimap2, STAR, Salmon, GATK, FastQC, Nextflow, MultiQC, sourmash.
- Nextflow's supported Java versions; GATK's `--java-options` syntax
  article; the Java launcher page for `-Xmx`.
- pixi's platforms page (Rosetta); the CMake command-line manual;
  samtools' install page (`--prefix` on `configure`).
- A citable source for the `GLIBC_… not found` wording, unless Part
  1.2 produces a real one.
- The `file(1)` project's official home.

---

## Results table

Fill in, or paste outputs into the chat and I'll fill it in.

| Check | WSL | Nova | Mac (Intel) | Ceres | Apple silicon (M1, 2026-11-30) | Chapter 11 place |
|:------|:---:|:----:|:-----------:|:-----:|:-------------:|:-----------------|
| `uname -sm` | `Linux x86_64` | `Linux x86_64` | `Darwin x86_64` | `Linux x86_64` | `Darwin arm64` | §3, `tbl-platform-names` |
| `file -L seqkit` | as Nova (`ELF 64-bit LSB pie executable, x86-64`, Go; `file` says dynamically linked) | `ELF 64-bit LSB pie executable, x86-64` (Go, static) | `Mach-O 64-bit executable x86_64` | ELF 64-bit LSB pie, x86-64 | `Mach-O 64-bit executable arm64` | check, `tbl-file-output` |
| `file -L python` (link to `python3.12`) | ELF 64-bit LSB pie, x86-64, for GNU/Linux 2.6.32 | ELF 64-bit LSB pie, x86-64, for GNU/Linux 2.6.32 | `Mach-O 64-bit executable x86_64` | ELF 64-bit LSB pie, x86-64 | `Mach-O 64-bit executable arm64` | check |
| `file -L R` | `POSIX shell script, ASCII text executable` | `POSIX shell script, ASCII text executable` | `POSIX shell script text executable` | `POSIX shell script, ASCII text executable` | `POSIX shell script text executable, ASCII text` | check |
| `file src/01_count_reads.sh` | `Bourne-Again shell script, ASCII text executable` | `Bourne-Again shell script` | `Bourne-Again shell script text executable` | not there | not run (no Chapter 8 script there) | check |
| `$CC` in the environment | `x86_64-conda-linux-gnu-cc` (gcc 16.2.0) | `x86_64-conda-linux-gnu-cc` (gcc 16.2.0) | `x86_64-apple-darwin13.4.0-clang` | `x86_64-conda-linux-gnu-cc` (gcc 16.2.0) | `arm64-apple-darwin20.0.0-clang` (clang 23.1.4) | §7 |
| plain `cc` / `gcc` in the environment? | **neither exists** (no system compiler, no `/usr/bin/make`) | no: both `/usr/bin` | `cc` yes, `gcc` no | no: both `/usr/bin` | `cc` yes, `gcc` no (`/usr/bin/gcc`) | §7 |
| `file count_lines`, size | ELF pie, GNU/Linux 3.2.0, 22,640 B | ELF pie, GNU/Linux 3.2.0, 22,640 B | Mach-O x86_64, 8,584 B | ELF pie, GNU/Linux 3.2.0, 22,640 B | Mach-O arm64, **33,576 B** | §7 |
| libraries (`ldd` / `otool -L`) | libc only (`/usr/lib/x86_64-linux-gnu/libc.so.6`) | libc only | `libSystem.B.dylib` only | libc only | `libSystem.B.dylib` only | §7 |
| newest glibc needed / system glibc | `GLIBC_2.2.5` / **2.43** | `GLIBC_2.2.5` / 2.34 | — | `GLIBC_2.2.5` / 2.34 | — | §3 |
| count outside pixi; five-line input | 50000; warning, status 1 | 50000; warning, status 1 | 50000; warning, status 1 | 50000; warning, status 1 | 50000; warning, status 1 | §7 |
| second `make` | up to date; rebuilds after `touch` | up to date; rebuilds after `touch` | up to date | up to date; rebuilds after `touch` | up to date; rebuilds after `touch` | §7, Ch 25 preview |
| `java` on PATH? | no | no (`module spider openjdk`: 11, 17, 21) | | no | `/usr/bin/java` → system OpenJDK 11.0.9.1 | §5 |
| `perl` on PATH? | `/usr/bin/perl` 5.40.1 | `/usr/bin/perl` 5.32.1 | `/usr/bin/perl` 5.34.1 | `/usr/bin/perl` 5.32.1 | `/usr/bin/perl` 5.34.1 | §8 |
| Mac program run on Nova | — | `cannot execute binary file: Exec format error`, 126 | — | — | — | §3 main example |
| WSL program run on Nova (optional) | — | runs: 50000, status 0 (`file`: ELF pie, GNU/Linux 3.2.0) | — | — | — | §3, `tbl-platform-errors` |
| Mac without developer tools: `make` error | — | — | — | — | not testable (Command Line Tools installed) | §7 "why optional" |
