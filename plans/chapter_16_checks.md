---
title: "Chapter 16: Checks on the clusters"
subtitle: "What was run on Nova and Ceres for the Chapter 16 plan, and what is left"
date: 2026-12-10
---

The Chapter 16 plan (`chapter_16.md`, *Checks to capture*) needed three
things from the clusters:

- **Item 6:** a captured run of §11's job, `jobs/08_align.sbatch` with 4
  CPUs. That means peak memory from `sacct`, and proof that `samtools
  sort -T "$TMPDIR/…"` writes to node-local space.
- **Item 9:** whether the Bioconductor packages' post-link script runs
  on a cluster login node. This now matters to Chapter 15 too.
- **Item 2:** the environment's size, file count, and install time in
  project storage.

Claude ran all three over SSH on 2026-12-10 (Austin: ISU VPN up, Ceres
signed in with Login.gov). Paths below use placeholders (`<group>`,
`<project>`, `<user>`), as in every tracked file.

**Nothing in the reader-facing folders was changed.** Everything ran in
a check folder in project storage on each cluster,
`…/<user>/bioinf-computing-checks/ch16`. The inputs were copied from the
book folder and the shared reference: the two `SRR6357070` FASTQs, and
`genome.fa` and `genes.gtf` decompressed from the shared `.gz` files.
All four MD5s match `data/README.md` and Chapter 15's
`e050100d0a9a7d06a8accf8424ad0d98` for `genome.fa`.

## 1. The draft environment

Chapter 15's and Chapter 16's planned additions were made to a copy of
`setup/pixi.toml`:

- `bioconductor-biostrings` and `bioconductor-rsamtools` in the `r`
  feature;
- a `formats` feature with `star = "2.7.11b.*"` and `samtools =
  "1.24.*"`, added to the default environment.

It was locked on the Mac (`pixi lock`, all three platforms, 2 s). The
same `pixi.toml` + `pixi.lock` pair was copied to both clusters, so both
installed the same builds:

| Package | Version |
|:--|:--|
| STAR | 2.7.11b |
| samtools / HTSlib | 1.24 / 1.24 |
| Rsamtools | 2.22.0 |
| Biostrings | 2.74.0 |
| GenomeInfoDbData | 1.2.13 |
| R | 4.4.3 |
| pysam | 0.24.1 |

## 2. Install and the post-link setting, login node (*Checks to capture* 9)

`login.sh` (in the check folder) ran these steps in order, from an
empty `.pixi`:

| Step | Nova (AlmaLinux 9.6) | Ceres (RHEL 9.8) |
|:--|:--|:--|
| `pixi install --locked`, no setting | the warning below; 57 s | the same warning; 342 s |
| `library(Rsamtools)` | `Error: package 'GenomeInfoDb' could not be loaded` | the same (curly quotes) |
| `pixi config set --local run-post-link-scripts insecure` | writes `.pixi/config.toml`: `run-post-link-scripts = "insecure"` | the same |
| `pixi install --locked` again | `library(Rsamtools)` still fails | still fails |
| `pixi reinstall bioconductor-genomeinfodbdata` | 6 s; Rsamtools 2.22.0 and Biostrings 2.74.0 load | 23 s; both load |

The warning, the same on both (and on the Mac):

```
 WARN Skipped running the post-link scripts because `run-post-link-scripts` = `false`
	- bin/.bioconductor-genomeinfodbdata-post-link.sh
	pixi config set --local run-post-link-scripts insecure
	https://pixi.sh/latest/reference/pixi_configuration/#run-post-link-scripts
```

**Findings:**

- **The post-link download works from a login node.** Neither cluster
  had `~/.conda/pkgs/bioc_data_cache` before this run (a cold start).
  The script downloaded `GenomeInfoDbData` from Bioconductor.
- **The download lands in the home folder:**
  `~/.conda/pkgs/bioc_data_cache/genomeinfodbdata-1.2.13`, 13 MB on each
  cluster. It doesn't go in project storage or `PIXI_CACHE_DIR`. 13 MB
  is harmless even under Nova's 10 GB home limit, but Chapter 15's
  callout could name the folder in one clause, since Chapter 7 teaches
  readers to watch their home quota.
- **The repair works the same on clusters as on the Mac.** `pixi install
  --locked` after the setting does not fix the environment; reinstalling
  the one package does. Chapter 15's §2 wording holds on Linux.
- **Chapter 2's warning (Chapter 15's *Decisions* 10) appears on
  linux-64,** with the text above. Chapter 2's sentence can quote its
  first line.

## 3. Environment size and install time (*Checks to capture* 2)

| | Nova | Ceres |
|:--|:--|:--|
| Draft environment (`du -sh .pixi/envs/default`) | 2.3 GB | 3.3 GB |
| Files in it | 74,398 | 74,398 |
| Current book environment (`setup/` lock, for comparison) | 2.1 GB, 60,213 files | (not installed) |
| `pixi install --locked`, draft | 57 s | 342 s |
| pixi cache afterwards | 4.0 GB | 5.2 GB |

- **The Chapter 15–16 additions add about 0.2 GB and 14,000 files**
  (Nova: 2.1 → 2.3 GB, 60,213 → 74,398 files).
- **Ceres's 3.3 GB is the same files.** The file count is identical;
  `du` counts space differently on Ceres's VAST storage. Nova's
  apparent size (`du --apparent-size`) is also 3.3 GB.
- **Install time depends mostly on the cache.** Nova's cache already
  held most packages from earlier installs; Ceres downloaded more. A
  reader's first install in Chapter 2 is the slow one.
- The installs were on login nodes, as Chapter 2 says.

## 4. The alignment job (*Checks to capture* 6)

A draft of `jobs/08_align.sbatch` (in the check folder): `--cpus-per-task=4`,
`--mem=8G`, `--time=00:30:00`. It does what the plan's `src/08_align.sh`
does, with threads from `$SLURM_CPUS_PER_TASK`:

- builds the STAR index (`--genomeSAindexNbases 7`);
- aligns with STAR (`--runRNGseed 777`, `--outSAMunmapped Within`, read
  group `ID:SRR6357070 SM:WT_REP1`);
- sorts with `samtools sort -@ 4 -T "$TMPDIR/sort_$SLURM_JOB_ID"`, then
  indexes;
- prints the plan's counts, and the same counts from Rsamtools and pysam.

On Ceres the job was submitted with `sbatch -A <project>`; Nova needs
no account.

| | Nova (job on a `biocrunch` node) | Ceres (job on a `compute` node) |
|:--|:--|:--|
| `TMPDIR` in the job | `/tmp` | `/tmp` |
| What `/tmp` is | local NVMe (1.8 TB), a private per-job mount (`findmnt`: `/dev/nvme0n1p1[/<jobid>/.<jobid>/_tmp]`), empty at start | local NVMe (1.5 TB), the same per-job mount, empty at start |
| STAR index | 0.6 s | 2.0 s |
| STAR alignment | 50 s | 42 s |
| Whole job (`sacct` Elapsed) | 1 min 0 s | 58 s |
| Peak memory (`sacct` MaxRSS, `.batch`) | 581,348 KB (about 0.6 GB) | 581,956 KB (about 0.6 GB) |
| Total CPU time | 60 s | 47 s |

**Every count matches the Mac** (STAR 2.7.11b, samtools 1.24 on all
three machines):

| Value | Mac, Nova, and Ceres |
|:--|:--|
| STAR uniquely mapped | 40,895 (81.79 %) |
| STAR multi-mapped / too many loci | 964 / 5 |
| `flagstat` total / primary / secondary | 103,232 / 100,000 / 3,232 |
| `flagstat` mapped / primary mapped | 86,950 (84.23 %) / 83,718 (83.72 %) |
| `quickcheck` | `header and EOF check passed` |
| `view -c … I:164000-165000` | 13,267 |
| `view -c -F 0x904` | 83,718 |
| `SRR6357070.25017281` in `I:164478-164567` | `99 164478 101M` and `147 164566 101M` |
| FLAG table | 99/147 × 32,910; 83/163 × 8,949; 77/141 × 8,141; 355/403 × 1,522; 339/419 × 94 |
| MAPQ table | 0 × 16,410; 1 × 3,500; 3 × 1,532; 255 × 81,790 |
| Balanced splice read `SRR6357070.42692509` | `83 142204 50M366N51M` (mate `163 142176 78M366N23M`) |
| Rsamtools region / primary mapped | 13,267 / 83,718 |
| pysam region / primary mapped | 13,267 / 83,718 |
| `.bai` size | 1,936 bytes |

**The sorted BAM's size differs by a few bytes:**

| | Mac | Nova | Ceres |
|:--|--:|--:|--:|
| Sorted BAM, bytes | 3,767,614 | 3,767,693 | 3,767,708 |

The records are the same. The header's `@PG` lines hold each command
line as typed, and this job's `sort` line has a longer `-T` path with
the job number. The chapter should give sizes rounded (3.8 MB), as the
plan's `tbl-alignment-sizes` does, never exact bytes.

## 5. Where `samtools sort` writes temporary files (*Checks to capture* 6)

The first job's watcher for temporary files failed: under `pipefail`,
an empty `ls` ended it. A second short job (`sorttmp.sbatch`, 4 CPUs,
4 GB) re-sorted STAR's unsorted BAM with `-m 1M`, so the data could not
fit in memory, and counted files as they appeared:

| | Nova | Ceres |
|:--|:--|:--|
| With `-T "$TMPDIR/sort_$SLURM_JOB_ID"` | `merging from 7 files`; 7 temporary files seen in `$TMPDIR`, **0** beside the output; none left after | the same |
| Without `-T` | 7 temporary files seen **beside the output** (`s2.bam.tmp.*`) | the same |
| Sorted records | 103,232 | 103,232 |

So the plan's §11 point (2) holds on both clusters. Without `-T`,
`samtools sort` writes temporary files beside its output (here, project
storage); with `-T "$TMPDIR/…"` it writes them to the node's local disk.

**New for §11:** on both clusters, `$TMPDIR` in a job is `/tmp`, and
`/tmp` is already **private to the job**. SLURM mounts a per-job folder
on the local NVMe there, empty at the start, so other jobs on the node
can't see it. Two things follow:

- **The per-job prefix (`sort_$SLURM_JOB_ID`) isn't needed on Nova or
  Ceres.** It is harmless, and it protects readers on clusters where
  `/tmp` is shared. The plan keeps it, with one sentence saying why.
- **Files in it are gone when the job ends** (it is per-job space). That
  suits temporary files and is wrong for outputs. Chapter 10's fourth
  tier says this already; §11 can point back.

## 6. What is left (not cluster work)

From *Checks to capture* in `chapter_16.md`:

| Item | What | Where |
|:--|:--|:--|
| 1 | The same counts on WSL, in CI, and on an Apple silicon Mac | laptop / CI |
| 2 | Environment size on the Mac and WSL with the tagged lock | laptop |
| 3 | `file`'s output for SAM, BAM, CRAM; sizes on Linux | WSL |
| 4 | Quote HTSlib's NEWS entry for the 1.22 change | browser |
| 5 | IGV-Web: read its docs on local files, offline use, *EFB1* screenshot | browser |
| 7 | The `fig-cigar` toy SAM parses | laptop |
| 9 | Rsamtools on WSL, CI, Apple silicon; `ch17.sh` in CI | laptop / CI |
| Exercise 3 | a `bgzip`-compressed sorted SAM can be indexed | laptop |

Atlas was not run (optional; nothing in the plan depends on it).

## Cleanup

The check folders on Nova and Ceres hold the two environments, the
inputs, the BAMs, and the job outputs. They were kept so the runs can
be repeated; delete them when the results here are no longer needed:

- Nova: `/work/<group>/<user>/bioinf-computing-checks/ch16` (draft
  environment, plus `base/` with the current book environment)
- Ceres: `/project/<project>/<user>/bioinf-computing-checks/ch16`
- Both: `~/.conda/pkgs/bioc_data_cache` (13 MB). Keep it if the book
  environment on that cluster will get Biostrings or Rsamtools; it is
  the post-link script's download cache.
