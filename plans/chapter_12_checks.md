---
title: "Chapter 12: Hands-on checks for Austin"
subtitle: "What to run on the Mac, WSL, Nova, SCINet (Ceres, Atlas), and in VS Code"
date: 2026-11-24
---

These are the checks the Chapter 12 plan (`chapter_12.md`, *Checks to
capture*) needs from machines and programs I can't drive from here:
the book's R 4.4 environment with the new packages, VS Code's R
extension, the clusters, and Open OnDemand. Every R output in the plan
so far came from the Mac's own R 4.5.3, not the book environment.

**What is already done**, so you don't repeat it:

- **The new environment solves** (2026-11-24, here, no install): the
  current `setup/pixi.toml` plus `r-ggplot2`, `r-dplyr`, `r-readr`,
  `r-tibble`, `r-tidyr`, `r-rmarkdown`, `r-knitr`, `r-languageserver`,
  `r-httpgd`, `r-reprex`, `quarto` (Decision 1) locks for **linux-64,
  osx-64, and osx-arm64** with pixi 0.84.2: `r-base 4.4.3`, ggplot2
  4.0.4, dplyr 1.2.1, readr 2.2.0, languageserver 0.3.22, httpgd 2.1.4,
  reprex 2.1.1, quarto 1.11.9; 209 packages on linux-64. Not yet
  **installed** anywhere: that is Block A.
- **Base-R messages on R 4.5.3** (the plan's *checked (laptop R
  4.5.3)* items). Block B recaptures them on R 4.4.3; most should match.

- **The blocks themselves were dry-run** (2026-11-24, here) with the
  Mac's own R 4.5.3 and Quarto 1.9 in place of `pixi run`: Blocks B, C,
  and D run to the end without script errors (Block D's report
  rendered, embedded the PNG, followed the `min_count` change, and
  failed without `_quarto.yml`, as intended; `reprex` wrote
  `small_reprex.md` with no clipboard). Block A was not dry-run (it is
  the install). Your runs are about **R 4.4.3 inside pixi** and the
  machines, not about whether the scripts work.

**What I do from here, not you** (author-side, needs Rsubread and
DESeq2, which readers never install): regenerate `gene_counts.tsv` and
`deseq2_results.tsv` from the pinned commit, and capture the DESeq2
"not integers" error. Your checks use nf-core's small `countFile.tsv`
and toy tables instead, so nothing here waits on that.

**How to work.**

- Each machine has its own part. Do them in any order and skip what
  you can't do yet. Give me the results one part (or one block) at a
  time, as you said; I update the plan and this file after each.
- Everything runs in a throwaway folder, `ch12-checks`, which is its
  own small pixi workspace. **Your real `~/bioinf-computing` project is
  never changed**: its `pixi.toml` and `pixi.lock` are copied, not
  edited.
  - Laptop and WSL: `~/bioinf-computing-checks/ch12-checks`.
  - Clusters: in project storage, never home (Chapter 10):
    `/work/<group>/<netid>/bioinf-computing-checks/ch12-checks` on Nova,
    `/project/<project>/<user>/bioinf-computing-checks/ch12-checks` on
    Ceres and Atlas. On a cluster, Blocks A–D run **inside an
    interactive job** (the install is slow on a login node: 25–40
    minutes on Nova in November).
  - Delete it at the end with `rm -r <that folder>`.
- **Recording:** Blocks A–D write their output to files named
  `block<X>-<machine>.txt`. Paste those into the chat (or `scp` them
  back, Chapter 9). For the hand checks (VS Code, OnDemand), copy what
  you see, or take a screenshot. Replace user, group, and project names
  with `you`, `<group>`, `<project>` if you prefer.
- I'll give you ready-to-paste versions of the cluster commands with
  your real paths in the chat when you get to them; this file uses
  placeholders because it is committed.

**Priority** if time is short:

1. Mac Part 1.1–1.3 (Blocks A, B, C): the environment and every R
   output the chapter shows.
2. Mac Part 1.4 (Block D): the Quarto report route (Decision 4).
3. Mac Part 1.5: VS Code with the pixi R (the plan's biggest open
   question).
4. WSL Part 2 (Blocks A, B, D and the VS Code check).
5. Nova Part 3 (job, `detectCores()`, OnDemand).
6. Ceres/Atlas Part 4.

---

## The four shared blocks

Most parts run the same blocks. They are written out once here. Run
them in order: A makes the workspace the others use.

**First, once per terminal**, say where the check folder is (each
part below gives the line for its machine):

```bash
export CH12=~/bioinf-computing-checks/ch12-checks
```

Every block starts with `cd "$CH12"`, so it does not matter where your
shell is when you paste it, and the output files land next to the
folder, in `$CH12/..`.

### Block A: build the check environment and measure it

One paste. It copies your project's
environment files, adds the eleven packages, and records time, size,
file count, and where R finds each package.

```bash
mkdir -p "$CH12" && cd "$CH12" && {
h() { printf '\n=== %s\n' "$*"; }
h machine
hostname -s; uname -sm; grep PRETTY_NAME /etc/os-release 2>/dev/null || sw_vers 2>/dev/null
h pixi
pixi --version; echo "PIXI_CACHE_DIR=[$PIXI_CACHE_DIR]"
cp ~/bioinf-computing/pixi.toml ~/bioinf-computing/pixi.lock . 2>/dev/null ||
  echo "no ~/bioinf-computing here: copy pixi.toml and pixi.lock from the project by hand"
h "size before (the book environment as it is)"
time pixi install --locked 2>&1 | tail -n 2
du -sh .pixi; find .pixi -type f | wc -l
h "add the Chapter 12 packages"
time pixi add r-ggplot2 r-dplyr r-readr r-tibble r-tidyr r-rmarkdown r-knitr \
  r-languageserver r-httpgd r-reprex r-later quarto 2>&1 | tail -n 14
# With two environments in pixi.toml (the book's default + tools),
# pixi add updates pixi.toml and pixi.lock but installs later;
# install now so "size after" measures the real environment
time pixi install 2>&1 | tail -n 2
h "size after"
du -sh .pixi; find .pixi -type f | wc -l
h "versions"
pixi run Rscript --version
pixi run quarto --version
pixi run quarto check knitr 2>&1 | tail -n 12
h "which R, inside and outside pixi"
type -a R Rscript 2>&1
pixi run bash -c 'type -a R Rscript'
h "library paths and package locations"
pixi run Rscript --vanilla -e '
cat("R.home:", R.home(), "\n")
cat(".libPaths():\n"); print(.libPaths())
cat("first library writable:", file.access(.libPaths()[1], 2) == 0, "\n")
cat("R_LIBS_USER:", Sys.getenv("R_LIBS_USER"), " exists:", dir.exists(Sys.getenv("R_LIBS_USER")), "\n")
for (p in c("ggplot2","dplyr","readr","tibble","tidyr","rmarkdown","knitr","languageserver","httpgd","reprex"))
  cat(sprintf("%-15s %-8s %s\n", p, as.character(packageVersion(p)), find.package(p)))
'
h "the same outside pixi (another R, if any)"
command -v Rscript >/dev/null && Rscript --vanilla -e 'cat(R.home(), "\n"); print(.libPaths())' 2>&1 || echo "no Rscript outside pixi"
} 2>&1 | tee "$CH12/../ch12-blockA-$(hostname -s).txt"
```

**Record:** the file `ch12-blockA-<machine>.txt`. It answers Decision 1's
"measure before release" (time, `du -sh .pixi`, file count before and
after) and the plan's §2/§6 points: `R.home()` inside `.pixi/`, every
package found inside `.pixi/`, and whether `install.packages()` would
write into the environment (first library writable: `TRUE`) or offer a
personal library. If your laptop has CRAN's R as well, the last section
shows its different home and libraries: the chapter's "which R?"
point.

### Block B: the chapter's R outputs, in R 4.4

After Block A. One paste. It downloads nf-core's
`countFile.tsv` from the book's pinned commit (1.7 kB), writes one R
script, runs it with `Rscript --vanilla`, and saves everything. Each
check prints its own heading; errors and warnings are caught and
printed so the script runs to the end. (The exact `Rscript` error
formats are Block C's job.)

```bash
cd "$CH12" && {
curl -fsSL -o countFile.tsv \
  https://raw.githubusercontent.com/nf-core/test-datasets/9dd6d014f560e182047992834a8d267214fbccd1/testdata/deseq2qc/countFile.tsv
md5sum countFile.tsv; wc -lc countFile.tsv
gzip -kf countFile.tsv
cat > blockB.R <<'EOF'
h <- function(x) cat("\n===", x, "\n")
show <- function(expr) withCallingHandlers(
  tryCatch(print(expr), error = function(e) cat("Error:", conditionMessage(e), "\n")),
  warning = function(w) { cat("Warning:", conditionMessage(w), "\n"); invokeRestart("muffleWarning") })
h("R"); cat(R.version.string, "\n")

h("§3 calls and rounding")
show(round(2.567)); show(round(2.567, digits = 1)); show(round(digits = 1, x = 2.567))
show(round(2.5)); show(log(100)); show(log(100, base = 10))

h("§3 types")
show(class(50000)); show(class(50000L)); show(class("WT_REP1")); show(class(TRUE)); show(class(NA))
show(is.integer(c(12, 7))); show(is.integer(7L)); show(class(5L / 2L)); show(class(5L %/% 2L))
show(c(1, "a")); show(c(TRUE, 2L)); show(as.integer(c("12", "7", "n/a"))); show(as.integer(2.9))
show(as.numeric(factor(c("10", "5"))))

h("§3 vectors and recycling")
lib <- c(WT_REP1 = 120, WT_REP2 = 95)
show(lib / 10); show(lib[1]); show(lib["WT_REP2"]); show(1:3)
show(1:6 + c(10, 20)); show(1:6 + 1:4)

h("§3 logicals and NA")
padj <- c(0.01, 0.2, 0.04)
show(padj < 0.05); show(sum(padj < 0.05))
show(mean(c(1, NA))); show(NA == NA); show(NA & FALSE); show(NA | TRUE)
show(sum(c(0.01, 0.2, NA) < 0.05)); show(sum(c(0.01, 0.2, NA) < 0.05, na.rm = TRUE))
show(0 / 0); show(is.na(c(1, NA, NaN)))

h("§3 floating point")
show(0.1 + 0.2 == 0.3); show(sprintf("%.17f", 0.1 + 0.2)); show(isTRUE(all.equal(0.1 + 0.2, 0.3)))
show(all.equal(1, 1.1)); show(sqrt(2)^2 == 2); show(0.5 + 0.25 == 0.75); show(0.1 * 3 == 0.3)
show(.Machine$integer.max)

h("§3 lists")
s <- list(sample = "WT_REP1", runs = c("SRR6357070", "SRR6357071"), paired = TRUE)
str(s); show(class(s["runs"])); show(s[["runs"]])

h("§4 read_tsv: column specification (printed as a message)")
suppressPackageStartupMessages({library(readr); library(dplyr); library(tibble); library(tidyr)})
cf <- read_tsv("countFile.tsv")
show(class(cf)); show(dim(cf)); print(cf, n = 3); glimpse(cf)
h("§4 read_tsv on .gz, and read.delim types")
show(dim(read_tsv("countFile.tsv.gz", show_col_types = FALSE)))
str(read.delim("countFile.tsv.gz"))
writeLines(c("gene_id\tA\tB", "g1\t56\t70", "g2\t34\tNA", "g3\t3000000000\t2"), "big.tsv")
str(read.delim("big.tsv")); str(read_tsv("big.tsv", show_col_types = FALSE))

h("§4 matrix route")
m_txt <- cf |> column_to_rownames("gene_id") |> as.matrix()
show(typeof(m_txt))
m <- cf |> select(-gene_name) |> column_to_rownames("gene_id") |> as.matrix()
show(typeof(m)); show(dim(m)); print(m[1:3, ])

h("§4 count checks")
show(all(vapply(cf[-(1:2)], is.numeric, logical(1))))
show(!anyNA(m)); show(all(is.finite(m))); show(all(m >= 0)); show(all(m == round(m)))
show(all(c(-3, 2) == round(c(-3, 2)))); show(all(c(1, NA) == round(c(1, NA))))

h("§5 dplyr verbs")
print(cf |> select(gene_id, WT_REP1, WT_REP2) |> head(3))
print(cf |> filter(WT_REP2 > 100) |> select(gene_id, WT_REP2))
print(cf |> filter(grepl("^YAL00", gene_id)) |> select(gene_id))
print(cf |> arrange(desc(WT_REP2)) |> slice_head(n = 3) |> select(gene_id, WT_REP2))
print(cf |> slice_max(WT_REP2, n = 1) |> select(gene_id, WT_REP2))
show(select(cf, WT_REP3))

h("§5 one column; $ on a data frame and a tibble")
show(head(pull(cf, WT_REP2), 3))
f <- data.frame(WT_REP2 = 1:2)
show(f$WT); show(f$WT_rep2); show(f$WT_rep2 + 1); show(f[, "WT_rep2"])
show(cf$WT); show(cf[["WT"]])
show(m[, "WT_REP2"][1:3]); show(dim(m[, "WT_REP2", drop = FALSE]))

h("§5 NA in a condition")
res <- tibble(gene = c("A", "B", "C", "D"), padj = c(0.01, NA, 0.3, 0.04))
print(filter(res, padj < 0.05)); print(res[res$padj < 0.05, ])
print(res[!is.na(res$padj) & res$padj < 0.05, ]); print(res[which(res$padj < 0.05), ])
rdf <- as.data.frame(res); print(rdf[rdf$padj < 0.05, ])

h("§5 membership vs order")
cs <- tibble(sample = c("WT_REP2", "WT_REP1", "RAP1_IAA_30M_REP1", "RAP1_UNINDUCED_REP2", "RAP1_UNINDUCED_REP1"))
show(all(colnames(m) %in% cs$sample)); show(anyDuplicated(cs$sample) == 0); show(identical(colnames(m), cs$sample))
show(setdiff(colnames(m), c("WT_REP1", "WT_REP2", "RAP1_IAA_30M_REP1")))

h("§5 colSums and rowSums")
toy <- matrix(c(5, 0, 2, 12), nrow = 2, dimnames = list(c("g1", "g2"), c("A", "B")))
show(toy); show(colSums(toy)); show(rowSums(toy)); show(toy >= 10); show(colSums(toy >= 10))
show(colSums(m)); show(sum(rowSums(m) == 0))
print(cf |> summarise(across(where(is.numeric), sum)))

h("§5 write_tsv vs write.table defaults")
summary_df <- tibble(sample = c("A", "B"), total_counts = c(5, 14), min_count = 10, genes_ge_min_count = c(0L, 1L))
write_tsv(summary_df, "summary_readr.tsv"); cat(readLines("summary_readr.tsv"), sep = "\n")
write.table(summary_df, "summary_default.txt"); cat(readLines("summary_default.txt"), sep = "\n")

h("§10 pivot_longer")
print(cf |> select(-gene_name) |> pivot_longer(-gene_id, names_to = "sample", values_to = "count") |> head(4))

h("§6 packages")
show(exists("ggplot")); show(class(ggplot2::ggplot)); library(ggplot2); show(exists("ggplot"))
show(tryCatch(library(notapkg), error = function(e) conditionMessage(e)))
show(packageVersion("ggplot2")); show(find.package("ggplot2"))
show(nrow(vignette(package = "ggplot2")$results))

h("§6 plot saved with plot = p")
p <- ggplot(cf, aes(x = gene_id, y = WT_REP2)) + geom_col()
q <- ggplot(cf, aes(x = WT_REP1, y = WT_REP2)) + geom_point()
ggsave("p.png", plot = p, width = 6, height = 4, dpi = 150)
print(q); ggsave("last.png", width = 6, height = 4, dpi = 150)
show(file.size(c("p.png", "last.png")))

h("§10 cores")
show(parallel::detectCores()); show(Sys.getenv("SLURM_CPUS_PER_TASK", "(not in a job)"))

h("§8 sessionInfo")
print(sessionInfo())
EOF
pixi run Rscript --vanilla blockB.R
} 2>&1 | tee "$CH12/../ch12-blockB-$(hostname -s).txt"
```

**Record:** `ch12-blockB-<machine>.txt`. I compare it line by line with the
plan. Things I'm most unsure of, so worth a glance as it scrolls by:
the `read_tsv()` column specification text, what `ggsave()` without
`plot =` saved (`last.png` should be the scatter plot `q`, not `p`;
open both), and the `vignette()` count.

### Block C: exact `Rscript` messages, startup files, and a fresh run

After Block B (it uses `countFile.tsv`). One paste. Each case is its own small script, so
the output shows `Rscript`'s real format (`Error in …`, `Calls:`,
`Execution halted`) and the exit status. Nothing here touches your
project.

```bash
mkdir -p "$CH12/c" && cd "$CH12/c" && {
run() { printf '\n=== %s\n' "$1"; shift; "$@"; echo "status $?"; }
printf 'x <- sqrt(16)\nx\nsqrt(16)\ncat("x is", x, "\\n")\n' > autoprint.R
run "Rscript prints bare values"           pixi run Rscript --vanilla autoprint.R
run "source() does not (default)"          pixi run Rscript --vanilla -e 'source("autoprint.R")'
run "source(echo = TRUE)"                  pixi run Rscript --vanilla -e 'source("autoprint.R", echo = TRUE)'

printf 'cat("before\\n")\nwriteLines("written", "made_before_error.txt")\ny <- c(1, 2\nz <- 3\n' > syntax.R
rm -f made_before_error.txt
run "syntax error under Rscript"           pixi run Rscript --vanilla syntax.R
ls made_before_error.txt 2>&1
rm -f made_before_error.txt
run "the same file under source()"         pixi run Rscript --vanilla -e 'source("syntax.R")'
ls made_before_error.txt 2>&1

printf 'counts <- 1:3\nprint(countz)\n' > object.R
run "object not found"                     pixi run Rscript --vanilla object.R
printf 'f <- read.delim("../countFile.tsv")\nf[, 10]\n' > column.R
run "undefined columns (base data frame)"  pixi run Rscript --vanilla column.R
printf 'df <- data.frame(x = 1:3)\nggplot(df, aes(x, x))\n' > nolibrary.R
run "library() line missing"               pixi run Rscript --vanilla nolibrary.R
printf 'read.delim("data/meta/samples.csv")\n' > missingfile_base.R
run "missing file, base R"                 pixi run Rscript --vanilla missingfile_base.R
printf 'readr::read_tsv("data/meta/samples.csv")\n' > missingfile_readr.R
run "missing file, readr"                  pixi run Rscript --vanilla missingfile_readr.R
printf 'x <- as.integer(c("12", "7", "n/a"))\nprint(x)\n' > warning.R
run "warning, script goes on"              pixi run Rscript --vanilla warning.R
printf 'library(dplyr)\nselect(tibble::tibble(a = 1), b)\n' > tidyerror.R
run "dplyr error format"                   pixi run Rscript --vanilla tidyerror.R

printf 'if (!exists("min_count")) stop("min_count is not set")\ncat("min_count is", min_count, "\\n")\n' > stale.R
printf 'min_count <- 99\n' > .Rprofile
run "plain Rscript reads ./.Rprofile"      pixi run Rscript stale.R
run "--vanilla does not"                   pixi run Rscript --vanilla stale.R
rm .Rprofile
run "Rscript -e cannot see console objects" pixi run Rscript --vanilla -e 'print(x)'

printf 'df <- data.frame(a = 1:3)\ndf$b + 1\nmean(df$a)\n' > small.R
run "reprex on a file (no clipboard needed?)" pixi run Rscript --vanilla -e 'reprex::reprex(input = "small.R", html_preview = FALSE)'
ls small_reprex* 2>&1; cat small_reprex.md 2>/dev/null
} 2>&1 | tee "$CH12/../ch12-blockC-$(hostname -s).txt"
```

**Record:** `ch12-blockC-<machine>.txt`. It settles §1 (auto-print,
`source()`), §8 (each message's first useful line, whether
`made_before_error.txt` exists after the syntax error under `Rscript`
but not under `source()`, exit statuses), the `.Rprofile` difference
between plain `Rscript` and `--vanilla`, and whether `reprex` writes a
file without a clipboard.

### Block D: the Quarto report from the project root

After Block B. One paste. It builds a miniature version of the
chapter's project (a `_quarto.yml` with `execute-dir: project`, a
results TSV and PNG made by a script, a report in `reports/` that reads
them), renders, copies the HTML away to test `embed-resources`, then
changes the result and re-renders to show the report follows it. Last,
it removes `_quarto.yml` and renders again to show the failure without
it.

````bash
mkdir -p "$CH12/d" && cd "$CH12/d" && {
h() { printf '\n=== %s\n' "$*"; }
mkdir -p src results reports
cat > _quarto.yml <<'EOF'
project:
  type: default
  execute-dir: project

format:
  html:
    embed-resources: true
EOF
cat > src/04_toy_summary.R <<'EOF'
#!/usr/bin/env Rscript
suppressPackageStartupMessages({library(readr); library(dplyr); library(ggplot2)})
min_count <- as.numeric(Sys.getenv("MIN_COUNT", "10"))
cf <- read_tsv("../countFile.tsv", show_col_types = FALSE)
m <- as.matrix(cf[, -(1:2)])
out <- tibble(sample = colnames(m), total_counts = colSums(m),
              min_count = min_count, genes_ge_min_count = colSums(m >= min_count))
write_tsv(out, "results/library_sizes.tsv")
p <- ggplot(out, aes(sample, total_counts / 1e3)) + geom_col() +
  labs(x = NULL, y = "Sum of counts (thousands)")
ggsave("results/library_sizes.png", plot = p, width = 6, height = 4, dpi = 150)
message("wrote results/library_sizes.tsv and .png")
EOF
cat > reports/count_summary.qmd <<'EOF'
---
title: "Toy count summary"
---

Working directory: `r getwd()`

@@@{r}
lib <- readr::read_tsv("results/library_sizes.tsv", show_col_types = FALSE)
knitr::kable(lib)
@@@

![Sum of counts per sample](../results/library_sizes.png)
EOF
sed -i.bak 's/^@@@/```/' reports/count_summary.qmd && rm reports/count_summary.qmd.bak
h "script, then render"
pixi run Rscript --vanilla src/04_toy_summary.R
pixi run quarto render reports/count_summary.qmd 2>&1 | tail -n 6
ls -la reports
h "embedded? copy away and look for the PNG and the table"
cp reports/count_summary.html "$CH12/copied_report.html"
grep -c 'data:image/png;base64' "$CH12/copied_report.html"
grep -o 'Working directory:.\{0,120\}' "$CH12/copied_report.html" | sed 's/<[^>]*>//g'
grep -o '<td[^>]*>[0-9][0-9.]*</td>' "$CH12/copied_report.html" | head -n 4
h "change min_count, rerun the script, re-render: does the report follow?"
MIN_COUNT=1 pixi run Rscript --vanilla src/04_toy_summary.R
pixi run quarto render reports/count_summary.qmd 2>&1 | tail -n 2
grep -o '<td[^>]*>[0-9][0-9.]*</td>' reports/count_summary.html | head -n 4
cat results/library_sizes.tsv
h "without _quarto.yml (paths now relative to reports/)"
mv _quarto.yml _quarto.yml.off
pixi run quarto render reports/count_summary.qmd 2>&1 | tail -n 12
mv _quarto.yml.off _quarto.yml
} 2>&1 | tee "$CH12/../ch12-blockD-$(hostname -s).txt"
````

**Record:** `ch12-blockD-<machine>.txt`, and open
`~/bioinf-computing-checks/ch12-checks/copied_report.html` in a browser
(table and plot both visible?). One thing to watch: the image line uses
`../results/…`, because Markdown image paths are relative to the
`.qmd` file even when R chunks run from the project root. If the copy
shows the plot, `embed-resources` handled it; if Quarto complains
about the image path, tell me and I'll change the report to include it
from an R chunk instead.

---

## Part 1: the Mac (Intel, iTerm2)

Needs: the Mac with `~/bioinf-computing` from Chapters 2–3. About 30
minutes, most of it Block A's download.

### 1.1 Block A

```bash
export CH12=~/bioinf-computing-checks/ch12-checks
```

then paste **Block A**.

What it settles: Decision 1's size and file count on macOS; whether
`install.packages()` would write into the pixi environment; that every
package is found inside `.pixi/`; and the Mac's CRAN R (`/usr/local/bin`,
R 4.5.3) as the "another R" example.

### 1.2 Block B

Paste **Block B**.

### 1.3 Block C

Paste **Block C**. Your `rm -i` alias does not matter here (the blocks
use `rm -f`, which the alias does not prompt for; tell me if it does).

### 1.4 Block D

Paste **Block D**, then open `copied_report.html` in a browser.

### 1.5 VS Code with the book's R (by hand)

The plan's main open question: can the R extension's **terminal** and
its **background R** (language server, help) both use the pixi R?

1. In VS Code, **File → Open Folder** →
   `~/bioinf-computing-checks/ch12-checks`. Install the **R** extension
   (REditorSupport) if it isn't there.
2. Create `.vscode/settings.json` in that folder:

   ```json
   {
     "r.rterm.mac": "${workspaceFolder}/.pixi/envs/default/bin/R",
     "r.rpath.mac": "${workspaceFolder}/.pixi/envs/default/bin/R",
     "r.plot.useHttpgd": true
   }
   ```

   (If VS Code says `${workspaceFolder}` is not allowed in these
   settings, replace it with the full path,
   `/Users/<you>/bioinf-computing-checks/ch12-checks`, and tell me which
   one worked.)
3. Command Palette → **R: Create R terminal**. In it:

   ```r
   R.home()
   R.version.string
   find.package("languageserver")
   commandArgs()
   ```

   **Record:** all four. `R.home()` should be inside `.pixi/`;
   `commandArgs()` shows whether the extension added `--no-save
   --no-restore`.
4. Create `try.R` with these lines, put the cursor on each, press
   **Cmd-Enter**:

   ```r
   library(ggplot2)
   counts <- readr::read_tsv("countFile.tsv")
   ggplot(counts, aes(WT_REP1, WT_REP2)) + geom_point()
   ```

   **Record:** did the lines run in the R terminal; where did the plot
   appear (a VS Code tab with httpgd, a separate window, nothing)?
5. Hover the mouse over `read_tsv` and over `geom_point` in the editor.
   **Record:** does a help popup appear (the language server works)?
   Then in the Output panel, choose **R Language Server** from the
   drop-down and copy any error lines.
6. In the R terminal, type `c(1, 2` and Enter (you see `+`). Press
   **Esc**: back to `>`? If not, press **Ctrl-C**. **Record:** which
   key worked.
7. Type `q()`. **Record:** did it ask "Save workspace image?" (it
   should not, if `--no-save` was passed).
8. **The test that matters:** quit VS Code completely, reopen the
   folder, and repeat step 3. Then rename `.vscode/settings.json` to
   `settings.json.off`, reload the window, create an R terminal, and
   run `R.home()` again. **Record:** which R the extension finds with
   no settings (CRAN's `/Library/Frameworks/R.framework/…` would show
   why the setting is needed).

---

### 1.5a Intel Mac, 2026-11-30: Blocks A–D run by Claude

::: {.callout-warning}
## Result: an old user R library crashes the book's R

Run locally (pixi 0.84.2); 1.5 (VS Code) is still yours, and
`~/bioinf-computing-checks/ch12-checks` is left for it. Values in the
Mac (Intel) column.

**The finding.** This Mac has `~/Library/R/x86_64/4.4/library` (133
packages, May 2026, from an old CRAN R 4.4). R's default
`R_LIBS_USER` points there, so inside `pixi run` it comes **first** in
`.libPaths()`, ahead of the environment. Its old `rlang` made the pixi
R segfault (`*** caught segfault *** … dyn.load …
requireNamespace("rlang") … R is aborting now`), first in `quarto
check knitr`, then at Block B's first tidyverse load (§4) and in the
3.3 command. Without a crash, ggplot2, dplyr, tibble, and tidyr still
loaded from there (ggplot2 4.0.0, not 4.0.4). With `R_LIBS_USER=NULL`
only the environment's library is used and Blocks B–D and 3.3 all
pass. This is §6's `install.packages()` pitfall in its worst form; an
open question in `chapter_12.md` proposed setting `R_LIBS_USER` in
the book's `pixi.toml`. **Done 2026-12-01** (`R_LIBS_USER = "NULL"`
under `[activation.env]`); the same line was added to
`~/bioinf-computing-checks/ch12-checks/pixi.toml`, where `.libPaths()`
now shows only `.pixi/envs/default/lib/R/library` and ggplot2 is
4.0.4.

3.3's laptop MD5 is `8608647f…`, the same as Nova's job.
:::

::: {.callout-note}
## Result 1.5.1: VS Code on the Intel Mac (2026-12-03–04, by hand)
VS Code 1.143.1, R extension (REditorSupport) **3.4.0**, folder
`ch12-checks` with `r-later` added (Decision 1) and the §2 settings
(`r.rterm.mac`, `r.rpath.mac` with `${workspaceFolder}`,
`r.plot.useHttpgd`).

- **sess installs** on the first R terminal ("Install bundled sess" →
  `* DONE (sess)`, `[sess] Connected to VS Code`): with `later` in the
  environment no compiler is needed (on Atlas it failed without
  `later`). It goes to the extension's own library
  (`~/Library/Application Support/Code/User/globalStorage/reditorsupport.r/sess/…`),
  not `.pixi`.
- **Then R segfaulted** (`*** caught segfault ***`, in `dyn.load`)
  when sess ran `requireNamespace("httpgd")`; the R Language Server
  log showed the same crash in `requireNamespace("languageserver")`.
  **Cause (reproduced from the terminal):** VS Code starts
  `.pixi/envs/default/bin/R` directly, not through `pixi run`, so the
  `[activation.env] R_LIBS_USER = "NULL"` line never applies. R then
  puts `~/Library/R/x86_64/4.4/library` (left from an old CRAN R,
  holding `systemfonts`, `cpp11`, `AsioHeaders`) **before** `.pixi`,
  and the CRAN-built `systemfonts` crashes conda's R. Same clash as
  the `rlang` crash in Block B, but `pixi.toml` cannot fix it here.
- **Fix that worked:** a project `.Renviron` with one line,
  `R_LIBS_USER=NULL`. R reads `.Renviron` from the folder it starts
  in, so both the R terminal and the language server then had only
  the `.pixi` library; no segfault, sess connected, status bar
  `R 4.4.3: <pid>`. (Tested also with `env -i … Rscript` in a scratch
  folder: one library path, `library(httpgd)` fine.)
- With the fix: Cmd-Enter sends each line; ggplot2 plot in an
  **"R Plot" tab beside the script**; hover help on `geom_point`
  works; Language Server log clean; `c(1, 2` → `+`, **Esc does
  nothing, Ctrl-C** returns `>`; `q()` quits without asking (`--no-save`).
- After quit and reopen, the log showed **two** language servers: one
  for the folder (`.pixi` only) and, 6 s earlier, one using CRAN R 4.5
  (`/Library/Frameworks/…`); probably the extension's server for files
  outside the folder. No user-level `r.*` settings.
- **No settings** (`settings.json` renamed away): the R terminal is
  CRAN R 4.5.3; "R Language Server … exited with code 10" and
  "R package {languageserver} is required … install it?"; a **new
  sess prompt** (for R 4.5) and the terminal stays **blank until it is
  answered** (looked like a hang); after "Not now": `Bundled sess was
  not installed`, `>`, and `library(ggplot2)` → `there is no package
  called 'ggplot2'`. (`.libPaths()` showed only the framework library,
  because the `.Renviron` was still there.)
- **Also seen:** opening a new folder without answering the trust
  prompt leaves VS Code in **Restricted Mode** (the Python extensions
  greyed out; see Chapter 13's checks). The Python Environments
  extension offers "Install the Pixi extension" when it sees `.pixi`.

**For the plan** (`chapter_12.md` open questions): readers who ever
installed packages into a CRAN R of the same minor version will hit
the segfault. Options: (a) a `.Renviron` with `R_LIBS_USER=NULL` in
the project, made in Chapter 2 or §2 beside `.vscode/settings.json`;
(b) a terminal profile or wrapper that runs R through `pixi run`; (c)
tell readers to empty or rename the old user library. (a) worked here
and needs no extension settings.
:::

### 1.6 Apple silicon (borrowed M1), 2026-11-30: Blocks A–D done over SSH

::: {.callout-note}
## Result: all four blocks run on `osx-arm64`
M1, 8 GB, macOS 27.2.1, pixi 0.85.0; `~/bioinf-computing` from commit
b95c0da. VS Code (1.5) not done. Values in the results table's
"Mac (M1)" column. Raw outputs kept locally by Claude.

- **Block A measured nothing new on the M1:** `pixi add`
  printed "✔ Added …" (3.6 s) but the "size after" was still 1.1 GB /
  11,978 files; the packages were installed by the next `pixi run`.
  Real size afterwards: **1.6 GB, 23,614 files**; 114 R packages
  (book env 15). **Changed in this file:** Block A now runs `pixi
  install` after `pixi add`. Check whether the plan's Chapter 12 text
  assumes `pixi add` installs at once (pixi 0.84.2 on the other
  machines may still behave the old way; compare). The progress
  spinner also fills the log with junk lines.
- `sessionInfo()`: `aarch64-apple-darwin20.0.0`, OpenBLAS, locale
  `en_US.UTF-8`. `R_LIBS_USER` would be `~/Library/R/arm64/4.4/library`
  (not created). `vignette()` count 5. `detectCores()` 8.
- `countFile.tsv`: MD5 `b851537f…`, 18 lines, 1,697 bytes; its counts
  are decimals (e.g. 3.019432), so `all(m == round(m))` is `FALSE`.
- Every Block B–D result matches the R 4.5.3 dry run.
:::

## Part 2: WSL (Ubuntu 26.04)

Needs: the Windows PC with `~/bioinf-computing` from Chapter 2. About
30 minutes.

### 2.1 Blocks A, B, C, D

```bash
export CH12=~/bioinf-computing-checks/ch12-checks
```

Then **Block A**, **Block B**, **Block C**, **Block D**. Ubuntu 26.04's
uutils tools do not matter much here (R does the work), but `md5sum`
and `wc` in Block B are uutils: tell me if any line looks different
from the Mac's.

What WSL settles: the Linux build of the environment (size, file
count; `linux-64` is also what the clusters get), R's outputs on Linux,
and `reprex` with no clipboard (WSL has no X clipboard by default).

### 2.2 VS Code with the book's R, through the WSL extension

As Part 1.5, but open the folder **in WSL** (Chapter 2: `code .` from
the Ubuntu terminal, or **Connect to WSL**), and use the Linux setting
names, in the folder's `.vscode/settings.json`:

```json
{
  "r.rterm.linux": "${workspaceFolder}/.pixi/envs/default/bin/R",
  "r.rpath.linux": "${workspaceFolder}/.pixi/envs/default/bin/R",
  "r.plot.useHttpgd": true
}
```

**Record:** steps 3–8 of Part 1.5. In particular: does the R extension
install itself on the WSL side ("Install in WSL: Ubuntu"), and where
does the httpgd plot open (a VS Code tab, a Windows browser)?

::: {.callout-note}
## Result 2.2.1: VS Code through WSL (2026-12-05, by hand)
Windows VS Code (updated itself during the check), opened with
`cd ~/bioinf-computing-checks/ch12-checks && code .` from Ubuntu;
folder with `r-later` added and the Linux settings above.

- **Opening:** no trust prompt (folder trusted from an earlier
  session); the remote box at the bottom left reads **WSL: Ubuntu**
  in **blue** (not green, as older screenshots show).
- **Extension:** the R extension showed a plain **Install** (no
  "Install in WSL: Ubuntu"), but it went to the WSL side ("Extension
  is enabled on WSL: Ubuntu"; `~/.vscode-server/extensions/`
  `reditorsupport.r-3.4.0` plus `r-syntax-0.1.5`).
- **sess:** installed quickly on the first R terminal, `[sess]
  Connected to VS Code`; no segfault. `.libPaths()` only `.pixi`:
  WSL has no `~/R/…` user library, so the Mac's `.Renviron` problem
  does not appear here (it would for a reader who once installed
  packages into Ubuntu's own R).
- **Running code:** Ctrl + Enter sends each line; ggplot2 plot in an
  "R Plot" tab beside the script; VS Code forwards ports for it
  (Ports 1 → 2). Hover help works. `c(1, 2` → `+`: **Esc does
  nothing, Ctrl + C** returns `>`. `q()` quits without asking.
- **New: ▷ (top right of the editor) is "R: Run Source"**, which
  types `source("…/try.R", encoding = "UTF-8")`. `read_tsv()`'s
  message shows, but **no plot**: inside `source()` the ggplot is not
  printed. **Ctrl + Shift + Enter** (Run Source with Echo,
  `echo = TRUE`) draws it. The chapter should say so (or use
  `print()` around plots in scripts).
- **Reopen:** after closing VS Code, `code .` updated the VS Code
  server in WSL first (expected after a Windows update), then
  reopened; new R terminal started quickly, no sess prompt.
- **No settings:** language server error "couldn't create connection
  to server. TypeError: The argument 'file' cannot be empty"; R
  terminal cannot start; `R: (not attached)`.
- **Also seen (in Chapter 13's folder):** extensions installed in WSL
  run in **every** WSL folder, so opening a folder with no R settings
  repeats that error. With `r.rpath.linux` set but no
  `languageserver` in the environment it becomes "exited … code 10".
  In the book this does not arise (one project, `languageserver` in
  the environment); in other folders, `"r.lsp.enabled": false`
  silences it.
:::

### 2.3 WSL, 2026-12-01: Blocks A–D run by Claude

::: {.callout-note}
## Result: all four blocks run on Ubuntu 26.04 (WSL2)
pixi 0.84.2, with the current `setup/pixi.toml` (with `R_LIBS_USER =
"NULL"`) and `pixi.lock` copied in; Austin's `~/bioinf-computing` was
not used. VS Code (2.2): Result 2.2.1 above. Values in the WSL column.

- **`pixi add` did not install, even with pixi 0.84.2.** File times
  show the packages arrived with the next `pixi install`. A side test
  with the same pixi: with the `tools` environment in `pixi.toml`,
  `pixi add jq` only updates `pixi.toml` and `pixi.lock`; with that
  section removed, it installs at once. So the M1's result comes from
  the book's second environment (added in b95c0da), not from pixi
  0.85; Nova and the Intel Mac copied an older `pixi.toml`. Block A's
  added `pixi install` line is needed.
- `.libPaths()` is only `.pixi/envs/default/lib/R/library`;
  `R_LIBS_USER` prints `NULL`. No R outside pixi.
- `sessionInfo()`: `x86_64-conda-linux-gnu`, OpenBLAS 0.3.34, locale
  **`C.UTF-8`** (WSL's default `LANG`), so its locale lines differ
  from the `en_US.UTF-8` on the Macs and Nova. `detectCores()` 16.
- uutils `md5sum` and `wc -lc` print exactly as GNU does on Nova. `ls`
  says `cannot access 'made_before_error.txt'` (the GNU wording; the
  Mac says `made_before_error.txt: No such file or directory`).
- 3.3's script with `MIN_COUNT=10`, run by hand: MD5 `8608647f…`, the
  same as the Intel Mac, Nova, and Ceres. **The M1 would not match:**
  its Block D sums differ in the last digit (`7105.618498918602`
  against `…601` on WSL and Nova), so its `library_sizes.tsv` is not
  byte-identical. Same numbers to 15 digits; worth knowing before the
  chapter promises one MD5 on every machine.
:::

---

## Part 3: Nova (ISU)

Needs: a Nova login (ISU VPN off campus). About 45 minutes, most of it
Block A inside a job.

### 3.1 Blocks A and B inside an interactive job

On the login node:

```bash
srun --cpus-per-task=2 --mem=8G --time=01:30:00 --pty bash -l
```

Then, on the compute node:

```bash
export CH12=/work/<group>/<netid>/bioinf-computing-checks/ch12-checks
```

Block A copies `~/bioinf-computing/pixi.toml`; on Nova the project is
at `/work/<group>/<netid>/bioinf-computing`, so first run:

```bash
mkdir -p "$CH12" && cp /work/<group>/<netid>/bioinf-computing/pixi.{toml,lock} "$CH12/"
```

and ignore Block A's "no ~/bioinf-computing here" line if it appears.
Then paste **Block A** and **Block B**. `exit` when done.

What Nova settles: install time and `du` on Nova's compressed `/work`;
`detectCores()` against `SLURM_CPUS_PER_TASK=2` inside a job (Block B's
last section: the plan's `detectcores-is-my-share`).

::: {.callout-note}
## Nova result (2026-11-30): 3.1–3.3 done by Claude over SSH (3.4 by hand still open)

Blocks A, B, and D in compute jobs (`nova18-71`), pixi 0.84.2. Values in
the Nova column. Notes:

- **`pixi add` installed at once here** (size grew 768 MB → 1.2 GB in
  the same block) because this copy of `pixi.toml` predates the
  `tools` environment, not because of the pixi version (see the WSL
  result: with two environments, 0.84.2 also defers the install;
  confirmed on the Intel Mac 2026-12-01). The added `pixi install`
  line is harmless here.
- `R_LIBS_USER` would be `~/R/x86_64-conda-linux-gnu-library/4.4` (not
  created). BLAS: OpenBLAS 0.3.34 from the environment.
- `detectCores()` = **96** in a 2-CPU interactive job (72 on the batch
  node), so the chapter's point holds: use `SLURM_CPUS_PER_TASK`.
- **3.3:** a job asking for 1 CPU got **AllocCPUS 2** (Nova rounds up
  to whole cores, as in Chapter 10). The laptop MD5 to compare with is
  captured since: the Intel Mac gives the same
  `8608647f…`, so the job reproduces the laptop.
- The `ch12-checks` folder is left on Nova for 3.4 (OnDemand).
:::

### 3.2 R modules (login node, one minute)

```bash
module spider r 2>&1 | head -n 30
```

**Record:** the module names and versions (Nova's `r/4.x` naming). The
chapter's §1 says "a cluster may also have an `R` module"; this names
it.

### 3.3 The chapter's job route (login node)

A small batch job that runs Block D's script with `Rscript --vanilla`,
then compares the result with the laptop's. From the check folder:

```bash
cd "$CH12/d"
mkdir -p logs jobs
cat > jobs/04_toy_summary.sbatch <<'EOF'
#!/usr/bin/env bash
#SBATCH --job-name=04_toy_summary
#SBATCH --nodes=1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --mem=2G
#SBATCH --time=00:10:00
#SBATCH --output=logs/%x_%j.out
set -euo pipefail
echo "job ${SLURM_JOB_ID:-local} on $(hostname), started $(date)"
pixi run Rscript --vanilla -e 'cat("detectCores:", parallel::detectCores(), " SLURM_CPUS_PER_TASK:", Sys.getenv("SLURM_CPUS_PER_TASK"), "\n")'
MIN_COUNT=10 pixi run Rscript --vanilla src/04_toy_summary.R
md5sum results/library_sizes.tsv
echo "job ${SLURM_JOB_ID:-local} finished $(date)"
EOF
sbatch jobs/04_toy_summary.sbatch
```

When `squeue -u $USER` no longer shows it:

```bash
sacct -j <jobid> --format=JobID%20,State%15,ExitCode,Elapsed,AllocCPUS,ReqMem,MaxRSS
cat logs/04_toy_summary_<jobid>.out
```

On the Mac, in `~/bioinf-computing-checks/ch12-checks/d`:

```bash
MIN_COUNT=10 pixi run Rscript --vanilla src/04_toy_summary.R && md5sum results/library_sizes.tsv
```

**Record:** the `sacct` lines, the log, and both MD5s (they should
match: same input, same setting, same column order).

### 3.4 Open OnDemand: VS Code and RStudio (by hand)

Two short checks for the plan's open questions.

1. **VS Code session** (Nova OnDemand → VS Code Server, small
   request): open
   `/work/<group>/<netid>/bioinf-computing-checks/ch12-checks`, add the
   Linux `.vscode/settings.json` from Part 2.2, and do Part 1.5 steps
   3–5. **Record:** `R.home()`, whether help popups work, where the plot
   appears.
2. **RStudio session**, if Nova's OnDemand offers one. **Record:** the
   form's R version choices; in the RStudio console, `R.home()` and
   `R.version.string`; whether there is any way in the form or the
   session to choose another R (for example an "R module" field). Then
   in RStudio's **Terminal** tab: `cd` to the check folder and `pixi
   run Rscript -e 'R.home()'` (does pixi work from inside RStudio's
   terminal?). End both sessions with **Delete** in OnDemand.

::: {.callout-note}
## Result 3.4.1: VS Code Server on Nova OnDemand (2026-12-01, by hand)
App **VS Code Server** (code-server 4.97, so extensions come from Open
VSX; there is also a **VS Code Tunnel** app). Form: Account (`abg`),
Slurm Partition, hours, tasks per node (1 → the card showed **2
cores**), memory (4G), extra Slurm arguments, **Extra Modules to Load
on Start**, Working Directory, code-server version. The form warns
that extensions fill `~/.local/share/code-server` and suggests linking
it to `/work`. Folder opened with File → Open Folder; workspace trust
prompt answered Yes.

- R extension (REditorSupport) 3.5.20261201 installed from Open VSX in
  seconds (R Syntax came with it).
- With the Linux settings (`${workspaceFolder}` form): `R.home()` =
  `<check folder>/.pixi/envs/default/lib/R`, R 4.4.3,
  `languageserver` found in `.pixi`, `commandArgs()` =
  `…/bin/exec/R --no-save --no-restore`. Status bar `R 4.4.3: <pid>`.
- **Cmd-Enter** sends one line and moves down. The plot opened in an
  **"R Plot" tab inside VS Code** (httpgd, through the session's
  forwarded ports). `read_tsv()` printed the usual column spec
  (17 rows, 7 columns).
- Hover help works for `read_tsv` and `ggplot`; inlay hints (`data =`,
  `mapping =`) appear. Output → R Language Server: started, library
  path only the `.pixi` one, no errors.
- `c(1, 2` + Enter → `+`: **Esc does nothing, Ctrl-C** returns to `>`.
  `q()` quits without asking to save.
- After a reload (browser Cmd-R does the same as Reload Window) the
  settings still work. **With `settings.json` renamed away, no R is
  found:** "Could not find R path. Please check r.rterm and r.rpath
  setting", "Cannot find R for creating R terminal. Change setting
  r.rterm.linux …", "Cannot find R to use for help, package
  installation etc." (no R on the session's `PATH`; modules only). So
  on Nova the settings file is required. Settings restored afterwards.
:::

::: {.callout-note}
## Result 3.4.2: RStudio Server on Nova OnDemand (2026-12-01, by hand)
Apps **RStudio Server** and **RStudio Server - Classic**. Form
(RStudio Server): Account (`abg`), Partition/Queue (`interactive`),
**R Version** (drop-down: **4.5.1, 4.4.1, 4.2.2**; none is the book's
4.4.3), cores, hours, memory, job name, optional Slurm arguments. No
module field and no way to give another R.

- Console: `R.home()` =
  `/opt/rit/el9/20250815/app/linux-rhel9-x86_64_v3/gcc-11.4.1/r-4.5.1-…/rlib/R`,
  `R version 4.5.1 (2025-06-13)`. `.libPaths()`: first
  `~/.ondemand/<netid>/rstudio-beta/libs/4.5.1` (in **home**, so
  `install.packages()` fills the 10 GB home quota), then the site
  library.
- Terminal tab: `which pixi` → `~/.pixi/bin/pixi` (the terminal reads
  `~/.bashrc`). In the check folder, `pixi run Rscript -e 'R.home();
  R.version.string'` printed `WARNING: ignoring environment value of
  R_HOME` (RStudio sets `R_HOME` for its own R), then the `.pixi` R
  and `R version 4.4.3`. The prompt came back after one Enter (not
  redrawn after a multi-line paste).
- So RStudio on Nova cannot use the book's R in its console; the pixi
  R is reachable only from its Terminal. Supports keeping RStudio to
  the comparison row (plan Open question).
:::

---

## Part 4: SCINet (Ceres; Atlas short)

Needs: a SCINet login. Same as Nova, with SCINet's paths and `-A`.

### 4.1 Ceres: Blocks A and B in an interactive job

```bash
srun -A <project> --cpus-per-task=2 --mem=8G --time=01:30:00 --pty bash -l
export CH12=/project/<project>/<user>/bioinf-computing-checks/ch12-checks
mkdir -p "$CH12" && cp /project/<project>/<user>/bioinf-computing/pixi.{toml,lock} "$CH12/"
```

Then **Block A** and **Block B**. `exit` when done.

::: {.callout-note}
## Ceres result (2026-11-30): Blocks A, B, D in a compute job, by Claude
RHEL 9.8, pixi 0.84.2. Values in the Ceres column. Same as Nova:
everything inside `.pixi`, `R_LIBS_USER` would be
`~/R/x86_64-conda-linux-gnu-library/4.4` (absent), OpenBLAS 0.3.34,
`detectCores()` 96 in a 2-CPU job.
:::

### 4.2 Ceres: modules, job, OnDemand

- `module spider r 2>&1 | head -n 30` (as 3.2).
- Part 3.3's job, with `#SBATCH --account=<project>` added under the
  job name, from `/project/<project>/<user>/bioinf-computing-checks/ch12-checks/d`.
- Part 3.4 on Ceres's OnDemand (SCINet's RStudio Server app is the
  likelier one to exist; its form's R choices are what I need).

::: {.callout-note}
## Ceres result (2026-11-30): modules and job done (OnDemand: 4.2.1–4.2.2 below)
Modules `r/3.4.4` … `r/4.5.3` (no hash suffixes, unlike Nova). The
job route: COMPLETED 0:0 in 10 s, AllocCPUS 2 for
`--cpus-per-task=1`, MaxRSS 317 MB, and the same `library_sizes.tsv`
MD5 as the Mac and Nova.
:::

::: {.callout-note}
## Result 4.2.1: VS Code on Ceres OnDemand (2026-12-01, by hand)
App **VS Code** (there is also **VS Code Tunnel**). Form: Account,
Queue, QOS, cores (**at least 2**: 1 is refused), memory, hours,
optional Slurm arguments, Working Directory, **Codeserver Version
4.17 / 4.8 / 3.10**. The newest, 4.17, reports VS Code **1.82.2**
(Nova's 4.97 is far newer). The page warns that OnDemand data in
`~/ondemand` counts against the home quota.

- **The current R extension does not install:** "Can't install
  'reditorsupport.r-syntax' extension because it is not compatible
  with the current version of code-server (version 1.82.2)." On Open
  VSX every R extension from 2.8.6 on needs `r-syntax`, and the 3.x
  versions need VS Code 1.94 to 1.110. The Install arrow offers only
  Release / Pre-Release, not "Install Another Version". **2.8.5**
  (April 2025; needs VS Code 1.75; no `r-syntax`) worked, from a
  `.vsix` downloaded from Open VSX (Extensions → ⋯ → Install from
  VSIX…). It then offers "Update to v2.8.8", which must be declined.
- With the Linux settings: `R.home()` = `<check folder>/.pixi/envs/default/lib/R`,
  R 4.4.3, `languageserver` in `.pixi`, `commandArgs()` = `…/bin/exec/R
  --no-save --no-restore`; status bar `R 4.4.3: <pid>` once code runs.
- Cmd-Enter sends line by line; the plot opens in an **R Plot** panel
  (httpgd). Hover help (`read_tsv`, `ggplot`, `geom_point`) and inlay
  hints (`data =`, `mapping =`) work. R Language Server output:
  started, library path only the `.pixi` one, no errors.
- With `settings.json` renamed away: the same three errors as Nova
  ("Could not find R path…", "Cannot find R for creating R
  terminal…", "Cannot find R to use for help…"). Settings restored
  afterwards.
- So on Ceres the R route works only with an old extension installed
  by hand. For the chapter: a short Ceres note, or send SCINet readers
  to the VS Code Tunnel app (current VS Code; not tested yet).
:::

::: {.callout-note}
## Result 4.2.2: RStudio Server on Ceres OnDemand (2026-12-03, by hand)
Apps **RStudio Server** and **RStudio Server - Classic**. Form
(RStudio Server): Account, Queue, QOS, **R Version 4.5.3 / 4.4.2 /
4.3.1** (none is the book's 4.4.3), hours, cores, memory, optional
Slurm arguments, **Additional modules** (space-separated), email
checkbox.

- Console: `R.home()` = `/software/el9/apps/r/4.5.3/lib64/R`, then
  `Warning message: Character set is not UTF-8; please change your
  locale` (not seen on Nova), `R version 4.5.3 (2026-03-11)`.
  `.libPaths()`: first `~/R/RStudio-beta-x86_64-pc-linux-gnu-library/4.5`
  (home), then the site library.
- Terminal tab: `LANG=C.utf8`; `pixi` found. In the check folder,
  `pixi run Rscript -e 'R.home()'` → `WARNING: ignoring environment
  value of R_HOME`, then the `.pixi` R. (`pixi run R --version | head
  -1` kept only that warning line.)
- Same conclusion as Nova: the console cannot use the book's R; the
  pixi R is reachable only from the Terminal.
:::

### 4.3 Atlas (optional, short)

Only if Ceres showed something odd: Block A inside an `srun -A
<project> …` job, and the RStudio form's R choices on Atlas's OnDemand.

---


::: {.callout-note}
## Atlas result (2026-11-30): Block A done, by Claude
Rocky 9.6, pixi 0.84.2: install 24 s, 1.3 GB / 13,001 files; add 53 s
→ 1.8 GB / 24,647 files; libraries as on Ceres. Over non-interactive
SSH (`bash -lc`) pixi was not found, because Atlas's `~/.bashrc`
returns early for non-interactive shells (as the book-folder checks
found); `PATH` and `PIXI_CACHE_DIR` had to be exported by hand.
:::

::: {.callout-note}
## Result 4.3.1: VS Code and RStudio on Atlas OnDemand (2026-12-03, by hand)
Apps: Atlas Desktop, ANSYS Workbench, Envi, NV5 IDL, Octave, QGIS,
labelme, **JupyterLab Server**, **RStudio Server**, **VSCode**.
Claude copied `.vscode/settings.json`, `try.R` and `countFile.tsv` from
Ceres into Atlas's `ch12-checks` (which had only Block A's `.pixi`).

- **VSCode form:** Partition (atlas, bigmem, gpu-v100, gpu-a100-mig7,
  gpu-a100, gpu-l40s, development), Account, QoS (debug, normal),
  hours, nodes, tasks, Additional Slurm Parameters (memory goes here:
  `--mem`), email checkbox, Working Directory. **No version field:**
  Help → About shows **code-server 4.105.1, VS Code 1.105.1**, the
  newest of the three clusters; it shows VS Code's built-in Chat
  panel.
- The R extension installed at once (the installed folder is
  `reditorsupport.r-3.4.0-universal`; the page showed the latest
  3.5.20261203). Its R terminal: `.pixi` R 4.4.3, languageserver in
  `.pixi`.
- **New: the extension needs its `sess` package.** Prompt: "vscode-R
  needs bundled sess to attach the session watcher. Install it in a
  vscode-R-managed library?" Install bundled sess → it builds `later`
  and `Rcpp` from CRAN source and fails: `x86_64-conda-linux-gnu-c++:
  command not found` (the environment has no compiler), "vscode-R
  could not start the session watcher: Could not install bundled
  sess". The managed library is in home:
  `~/.local/share/code-server/User/globalStorage/reditorsupport.r/sess/…`.
  Cmd-Enter then refuses: "R session did not attach, so code was not
  sent. Finish sess setup in the R terminal and retry, or disable
  r.sessionWatcher and reload VS Code before retrying."
- sess itself needs no compiling (Imports: processx, later, jsonlite);
  only `later` is missing from the environment. `pixi add r-later`
  (11 s, conda-forge binary; `later` 1.4.8, `Rcpp` 1.1.2) and
  `R CMD INSTALL` of the bundled sess into the managed library
  (by Claude) succeeded, **but a new R terminal then hung after R's
  banner** (session startup file stuck at `pending`; no prompt or
  notification). Ctrl-C: "vscode-R session watcher startup was
  interrupted", then `>`; code still refused.
- **`"r.sessionWatcher": false`** in `.vscode/settings.json` (Claude;
  old file kept as `settings.json.bak`) + reload: the R terminal
  starts and Cmd-Enter sends code. But plots go to **`Rplots.pdf`**
  (no viewer without the watcher). `httpgd::hgd()` prints
  `http://127.0.0.1:41003/live?token=…`; Cmd-click goes to a wrong
  proxied port (404); the hand-made address
  `…/rnode/<node>/<port>/proxy/41003/live?token=…` opens httpgd's page
  but it says "Connection lost. Reconnect" (websocket through the
  proxy).
- **RStudio Server form:** R Version **4.4.3 / 4.5.1** (blank by
  default), Partition, Account, QoS, hours, nodes, tasks, Additional
  Slurm Parameters, two email checkboxes. Not launched.
- So the newest R extension does not work with the book's environment
  as it stands; Nova (2026-12-01, same extension line) did not ask for
  sess. See the open question in `chapter_12.md`.
- Cleaned up afterwards by Claude: test files, `.vscode`, `r-later`
  (`pixi remove`), the R extensions and their `sess` library.
:::

## Results table

Fill in, or paste outputs into the chat and I'll fill it in.

| Check | Mac (Intel) | Mac (M1) | WSL | Nova | Ceres | Plan section it changes |
|:------|:-----------:|:---:|:---:|:----:|:-----:|:------------------------|
| Environment: install time; `du -sh .pixi` before → after; files before → after | 4.4 s (warm); 1.1 GB, 12,001 → 1.7 GB, 23,639 files (pixi 0.84.2: `pixi add` 7.5 s installed at once) | 1.2 s (warm); 1.1 GB → **1.6 GB**; 11,978 → **23,614** files (measured after the next `pixi run`; see note) | 0.6 s (warm); 1.3 GB, 13,003 → **1.9 GB**, 24,649 files (`pixi add` 4.5 s did **not** install; the next `pixi install` 10.0 s did; see note) | 5.1 s; 768 MB → 1.2 GB; 13,003 → 24,649 files (pixi 0.84.2: `pixi add` 13.8 s installed at once) | 41.5 s; 1.3 GB, 13,001 → 1.8 GB, 24,647 files (add 1 m 19 s) | Decision 1; Chapter 2 sizes |
| `R.home()` and every package inside `.pixi/` | `R.home()` in `.pixi`; **4 of 10 packages from the old user library** (ggplot2 4.0.0) | yes: `R.home()` in `.pixi/envs/default/lib/R`; all 10 packages in `.pixi` | yes, all inside `.pixi` | yes, all inside `.pixi` | yes, all inside `.pixi` | §2, §6 |
| First library writable (`install.packages()` target) | `TRUE`, but it is `~/Library/R/x86_64/4.4/library`, **not** `.pixi` | yes: only the env library, writable `TRUE` | yes: only the env library (`R_LIBS_USER` is `NULL`), `TRUE` | yes (`TRUE`) | yes (`TRUE`) | §6 pitfall, `fig-package-routes` |
| Another R outside pixi (home, version) | `/usr/local/bin/R`, CRAN R 4.5 | none (`R: not found`) | none (`R: not found`) | none on `PATH` (modules only) | none on `PATH` (modules only) | §1 "which R" |
| `quarto check knitr` finds the pixi R | **segfault** (old `rlang`); OK with `R_LIBS_USER=NULL` | yes (Quarto 1.11.9, knitr 1.52) | yes (Quarto 1.11.9, knitr 1.52, rmarkdown 2.32) | yes (knitr 1.52, rmarkdown 2.32) | yes (knitr 1.52, rmarkdown 2.32) | §9 |
| Block B matches the plan's R 4.5.3 outputs | yes with `R_LIBS_USER=NULL`; as written, crashed at §4 | yes (17 rows × 7; counts not whole numbers, `FALSE`) | yes (locale `C.UTF-8`, WSL's default) | yes | yes | §3–§6, tables |
| `read_tsv()` column specification text | `Rows: 17 Columns: 7`, `chr (2)`, `dbl (5)`, both ℹ lines | `Rows: 17 Columns: 7`, `chr (2)`, `dbl (5)`, both ℹ lines | as planned | | as planned | §4 |
| `ggsave()` without `plot =` saves the last shown plot | yes (39,169 / 29,084 B) | yes (`last.png` = `q`) | yes (12,789 / 9,805 B, as Nova) | yes (12,789 / 9,805 B) | yes (12,789 / 9,805 B) | §6 |
| Rscript auto-prints; `source()` does not | yes | yes | yes | | | §1, `tbl-r-run-modes` |
| Syntax error: earlier lines ran (file made) under Rscript, not under `source()` | yes (file made, status 1; not under `source()`) | yes (file made, status 1; not under `source()`) | yes (file made, status 1; not under `source()`) | | | §8 |
| First useful line of each error (object, columns, no `library()`, missing file base/readr, dplyr) | as expected | as expected (`Calls:` lines, readr/vroom, dplyr backtraces) | as expected (same as M1) | | | §8, `tbl-r-errors` |
| Plain `Rscript` reads `./.Rprofile`; `--vanilla` does not | yes (`min_count is 99`; `--vanilla` stops, status 1) | yes ("min_count is 99"; `--vanilla` stops) | yes (`min_count is 99`; `--vanilla` stops, status 1) | | | §8 |
| `reprex` on a file writes `small_reprex.md` without a clipboard | yes, status 0 | yes, status 0 (`CLIPR_ALLOW` note) | yes, status 0 (`CLIPR_ALLOW` note) | | | §8 |
| Report: renders; table + plot embedded; follows `min_count`; fails without `_quarto.yml` | yes (1.25 MB, 1 PNG); 10 → 1, genes 13 → 16; fails without `_quarto.yml` | yes: 1 PNG embedded; 10 → 1, genes 13 → 16; fails without `_quarto.yml` | yes (1.22 MB, 1 PNG); 10 → 1, genes 13 → 16; fails without `_quarto.yml` (`vroom:::check_path`) | yes (1.22 MB HTML); follows `min_count`; fails without `_quarto.yml` (readr path error, `Execution halted`) | yes; follows `min_count`; fails without `_quarto.yml` (`vroom:::check_path`) | §9, Decision 4 |
| VS Code: `r.rterm`/`r.rpath` with `${workspaceFolder}` work? | **yes, once `.Renviron` keeps the old user library out** (VS Code 1.143.1, R extension 3.4.0): `R.home()` and languageserver in `.pixi`; status bar `R 4.4.3: <pid>`. Before that, sess and languageserver **segfaulted** loading CRAN-built `systemfonts` from `~/Library/R/x86_64/4.4/library` (VS Code starts R without pixi's activation, so `R_LIBS_USER = "NULL"` never applies; Result 1.5.1) | — | **yes, with no extra steps** (R extension 3.4.0, opened with `code .` from Ubuntu): the plain **Install** button put it in WSL ("Extension is enabled on WSL: Ubuntu"); sess installed at once; `.libPaths()` only `.pixi` (no user library on WSL, so no `.Renviron` needed); `R.home()` and languageserver in `.pixi`; status bar `R 4.4.3: <pid>` | **yes** (OnDemand VS Code Server 4.97): `R.home()` in `.pixi`, languageserver too | **yes, after a workaround** (OnDemand code-server **4.17** = VS Code 1.82.2): the current R extension will not install (needs 1.101); **2.8.5 from a `.vsix`** works: `R.home()` in `.pixi`, languageserver too | §2 |
| VS Code: `--no-save --no-restore`; Esc or Ctrl-C cancels `+`; plot viewer | yes (`q()` does not ask); **Ctrl-C** (Esc does nothing); "R Plot" tab beside the script (httpgd); hover help works | — | yes (`q()` does not ask); **Ctrl-C** (Esc does nothing); "R Plot" tab beside the script; hover help works. **▷ (Run Source) draws no plot** (`source()` without echo); **Ctrl + Shift + Enter** (`echo = TRUE`) does | yes; **Ctrl-C** (Esc does nothing); httpgd "R Plot" tab in VS Code | `--no-save --no-restore` yes; "R Plot" panel (httpgd); Esc/Ctrl-C not checked | §1, §2 |
| VS Code with no settings finds which R | **CRAN R 4.5.3** (`/Library/Frameworks/R.framework`): no `languageserver` ("exited … code 10", offers to install it), a new sess prompt holds R's startup until answered, then `there is no package called 'ggplot2'` | — | **none** (no R outside pixi): "R Language Server client: couldn't create connection to server. TypeError: The argument 'file' cannot be empty"; R terminal fails; status bar `R: (not attached)` | **none**: "Could not find R path" (no R on `PATH`) | **none**: the same three "Cannot find R" errors as Nova | §2 |
| `detectCores()` vs `SLURM_CPUS_PER_TASK` in a 2-CPU job | 16 (no job) | 8 (no SLURM) | 16 (no SLURM) | **96** vs `"2"`; batch job: 72 vs `1` | 96 vs `"2"`; batch job 96 vs `1` | §10 |
| R module names (`module spider r`) | — | — | — | `r/4.1.3` … `r/4.5.1`, e.g. `r/4.4.3-py311-xspgsan` | `r/3.4.4`, 4.2.2, 4.2.3, 4.3.0, 4.3.1, 4.4.1, 4.5.3 | §1 |
| Job: `COMPLETED 0:0`; MD5 matches the laptop | — | — | no SLURM; the script run by hand: MD5 `8608647f…` (matches) | COMPLETED 0:0, 7 s, **AllocCPUS 2** (asked 1), MaxRSS 263 MB; MD5 `8608647f…` = Intel Mac's (matches) | COMPLETED 0:0, 10 s, **AllocCPUS 2** (asked 1), MaxRSS 317 MB; MD5 `8608647f…` (matches Mac and Nova) | §10, Outcome |
| OnDemand RStudio: R choices; can it use the pixi R? pixi from its terminal? | — | — | — | R Version 4.5.1 / 4.4.1 / 4.2.2 only (site R under `/opt/rit/…`); no way to pick the pixi R; first library `~/.ondemand/<netid>/rstudio-beta/libs/4.5.1` (home); **pixi works in its Terminal** (`pixi run` → `.pixi` R 4.4.3, warning `ignoring environment value of R_HOME`) | R Version **4.5.3 / 4.4.2 / 4.3.1** only (`/software/el9/apps/r/…`); first library `~/R/RStudio-beta-…/4.5` (home); console warns `Character set is not UTF-8` (Terminal has `LANG=C.utf8`); **pixi works in its Terminal** (`.pixi` R, same `R_HOME` warning) | Open question |
