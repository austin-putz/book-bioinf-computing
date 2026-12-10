---
title: "Chapter 15: Checks on the clusters"
subtitle: "What was run on Nova and Ceres for the Chapter 15 plan, and what is left"
date: 2026-12-10
---

The Chapter 15 plan (`chapter_15.md`, *Checks to capture*) needed two
things from the clusters: whether §3's install of `genome.fa` and its
`.fai` into the read-only shared reference works in group project
storage (item 2), and whether the seqkit behaviors the chapter relies on
are the same in the Linux build. Claude ran both over SSH on
2026-12-10 (Austin: ISU VPN up, Ceres signed in with Login.gov). Paths
below use placeholders (`<group>`, `<project>`, `<user>`), as for every
tracked file.

**Nothing in the real shared folders was changed.** The install was run
on a copy (`cp -a`, which keeps modes and group) in a `mktemp -d` folder
beside the shared folder, in the same project storage, and the copy was
deleted afterwards (`scratch removed` on both). The seqkit checks used a
`mktemp -d` folder in project storage on Nova, also deleted.

## 1. The shared folders as they are (read-only listing)

| | Nova | Ceres |
|:--|:--|:--|
| Shared reference folder | `/work/<group>/<user>/bioinf-computing-shared/references/yeast_R64-1-1_test` | `/project/<project>/<user>/bioinf-computing-shared/references/yeast_R64-1-1_test` |
| File system | NFS v4 (`/work/<group>`) | NFS v4 (VAST, `/project`) |
| Folder mode | `dr-xr-sr-x` (2555): read-only, **setgid** | `dr-xr-s---` (2550): read-only, **setgid**, nothing for others |
| Parent folder | 2755 | 2750 |
| Files | `-r--r--r--` (444), the group's Unix group | `-r--r-----` (440), the project group |
| `umask` | `0022` | `0027` |

Two differences from the laptop, neither a problem: the folders are
**setgid** (new files take the project's group, so lab members can read
them), and Ceres's `umask 0027` leaves "others" out entirely.

## 2. §3's install block in a copy (*Checks to capture* 2)

The block as printed in the plan, with `SHARED` pointing at the copy,
run from `~/bioinf-computing` (pixi 0.84.2, seqkit v2.14.0, both
clusters):

| Result | Nova | Ceres |
|:--|:--|:--|
| Staged MD5s | `e050100d0a9a7d06a8accf8424ad0d98 genome.fa`, `2cd76d936cbfa386b14154506c2041b2 genome.fa.fai` | same |
| `md5sum -c checksums.md5` | four `OK`, status 0 | four `OK`, status 0 |
| Folder after `chmod a-w` | `dr-xr-sr-x`: setgid kept | `dr-xr-s---`: setgid kept |
| New files | `-r--r--r--`, group inherited from the folder | `-r--r-----`, group inherited |
| `genome.fa` / `.fai` / `checksums.md5` sizes | 234,058 / 17 / 186 bytes | same |
| `seqkit faidx … I:121-130` on the installed file | `ACCCTCCATT` | `ACCCTCCATT` |

So `chmod u+w` and `chmod a-w` behave as on the laptop in group project
storage: GNU `chmod` with a symbolic mode leaves the setgid bit alone,
and `cp` into a setgid folder gives the new files the folder's group. No
cluster-specific line is needed in §3.

**Found: the guard does not guard.** The block's first line, `[[ -e
"$SHARED/genome.fa" ]] && echo "already installed: skip this block"`,
only prints a message; the lines after it still run. Pasted a second
time, the block would append the two checksum lines again (six `OK`
lines instead of four). The plan's §3 block is changed to an `if … else
… fi`, so a second run does nothing but print the message.

## 3. seqkit's behaviors on Linux (Nova, linux-64)

Every result matches the Mac (osx-64) captures in the plan:

| Check | Nova result |
|:--|:--|
| `seqkit stats -T` on a truncated gzip | status **0** |
| `seqkit seq -n -i` on the same file | 3,315 IDs, then status 255 |
| `seqkit seq -n -i` on an empty gzip, a gzipped FASTA, a dangling header, a mismatched `+` caption | status 0 for all four |
| `seqkit stats` columns on those (format, `num_seqs`, `min_len`) | dangling `FASTQ 2 0`; FASTA `FASTA 1 4`; empty: blank format, `0 0` |
| Stale `.fai` after a header change | `ed he` (wrong bytes); `faidx -U` gives `TTTT` |
| Uneven middle line | refused; an empty (0-byte) `.fai` left behind |
| Mate-ID MD5, `SRR6357070_1` and `_2` | both `57c7e17ed7c4148593c781c37188cf1d` |
| `seqkit stats -a`, R1 | `AvgQual` 26.89, `GC(%)` 40.25 |
| `seqkit convert -d`, R1 | `quality encoding not consistent` |

The chapter's captured output can be the Mac's; the text does not need
a Linux variant for these.

## 4. Still to run on a cluster (at drafting)

- **Biostrings tabsets on linux-64** (*Checks to capture* 7): needs the
  tagged environment with Biostrings and the post-link setting; on Nova
  (no `-A` needed), with `R_LIBS_USER=NULL` as the environment sets.
  Includes whether `pixi install --locked` prints the post-link warning
  there.
- **The written check script** (*Checks to capture* 12) once it exists:
  a run on a cluster is not required (laptop and CI cover it), but its
  runtime on the four-run state is worth one line for the cluster note
  in §9.
