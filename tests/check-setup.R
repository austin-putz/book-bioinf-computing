#!/usr/bin/env Rscript
# check-setup.R: checks the catch-up script's inputs in setup/ against the
# chapters and data/README.md.
#
# Usage, from the book folder (or `make check-setup`):
#   Rscript tests/check-setup.R
# Prints every problem found and exits 1 if there is any; exits 0 and
# prints a one-line summary otherwise. No network access.
#
# Checks:
#   1. setup/manifest.tsv: fields well formed; every source is a URL
#      variable in _variables.yml; every MD5 matches the row for that file
#      in data/README.md; every data/raw/, @shared/, and @ensembl116/ file is listed, with
#      the same MD5, in the checksums.md5 snapshot in place at its chapter.
#   2. setup/snapshots/index.tsv: every row's check passes (block, md5,
#      append, printf, blockwith; see the header of index.tsv). Chapter
#      blocks are compared as the book renders them: {{< var … >}}
#      replaced from _variables.yml, `# <n>` annotation markers removed,
#      and Quarto's unexecuted-chunk escape ```{{r}} shown as ```{r}.
#   3. every file under setup/snapshots/ and setup/practice/ has a row in
#      the index, and every row's file exists; the catch-up script's
#      SETUP_URL, TESTDATA_URL, and PIXI_VERSION match _variables.yml, and
#      it knows every download source in the manifest; chapters 3-10 each
#      have a Before-you-start callout whose script line names their own
#      chapter, and a tests/catchup/chNN.sh.
#
# Code: MIT (LICENSE-CODE).

suppressPackageStartupMessages(library(yaml))
if (!file.exists("setup/manifest.tsv")) stop("Run from the book folder (setup/manifest.tsv not found).")

problems <- character()
fail <- function(...) problems <<- c(problems, paste0(...))

vars <- read_yaml("_variables.yml")
read_tsv <- function(path) {
  read.delim(path, comment.char = "#", colClasses = "character",
             quote = "", na.strings = character())
}
read_text <- function(path) paste(readLines(path, warn = FALSE), collapse = "\n")

chapter_file <- function(n) {
  f <- Sys.glob(sprintf("chapters/%s-*.qmd", n))
  if (length(f) != 1) stop("no single chapter file for ", n)
  f
}

render <- function(x) {
  for (v in names(vars)) {
    x <- gsub(sprintf("\\{\\{<\\s*var\\s+%s\\s*>\\}\\}", v), vars[[v]], x, perl = TRUE)
  }
  x <- sub("^(`{3,})\\{\\{([^{}]+)\\}\\}", "\\1{\\2}", x, perl = TRUE)  # ```{{r}} shows as ```{r}
  sub("[ \t]+# <[0-9]+>[ \t]*$", "", x, perl = TRUE)
}

# Every fenced block with attributes: filename (or NA) and rendered lines.
chapter_blocks <- function(n) {
  lines <- readLines(chapter_file(n), warn = FALSE)
  out <- list()
  i <- 1
  while (i <= length(lines)) {
    m <- regmatches(lines[i], regexec("^(\\s*)(`{3,})\\{(.*)\\}\\s*$", lines[i]))[[1]]
    if (length(m)) {
      indent <- m[2]; fence <- m[3]; attrs <- m[4]
      fn <- regmatches(attrs, regexec('filename="([^"]*)"', attrs))[[1]]
      j <- i + 1
      while (j <= length(lines) && !grepl(sprintf("^\\s*%s\\s*$", fence), lines[j])) j <- j + 1
      body <- if (j > i + 1) lines[(i + 1):(j - 1)] else character()
      body <- ifelse(startsWith(body, indent), substring(body, nchar(indent) + 1), body)
      out[[length(out) + 1]] <- list(filename = if (length(fn)) fn[2] else NA,
                                     start = i, lines = render(body))
      i <- j
    }
    i <- i + 1
  }
  out
}

blocks_cache <- list()
blocks_of <- function(n) {
  if (is.null(blocks_cache[[n]])) blocks_cache[[n]] <<- chapter_blocks(n)
  blocks_cache[[n]]
}

find_block <- function(n, filename = NULL, contains = NULL) {
  hits <- Filter(function(b) {
    (is.null(filename) || identical(b$filename, filename)) &&
      (is.null(contains) || any(grepl(contains, b$lines, fixed = TRUE)))
  }, blocks_of(n))
  what <- if (!is.null(filename)) sprintf('filename="%s"', filename) else sprintf('containing "%s"', contains)
  if (length(hits) != 1) {
    return(list(missing = sprintf("chapter %s: %d blocks %s (expected 1)", n, length(hits), what)))
  }
  hits[[1]]
}

same <- function(expected, file) {
  identical(expected, readLines(file.path("setup", file), warn = FALSE))
}

# --- 1. manifest.tsv ------------------------------------------------------
man <- read_tsv("setup/manifest.tsv")
data_readme <- readLines("data/README.md", warn = FALSE)
for (k in seq_len(nrow(man))) {
  r <- man[k, ]
  where <- sprintf("manifest.tsv, %s: ", r$path)
  if (!grepl("^[0-9a-f]{32}$", r$md5)) fail(where, "md5 is not 32 hex digits")
  if (!grepl("^[0-9]+$", r$from_ch)) fail(where, "from_ch is not a chapter number")
  if (!grepl("^(@shared/|@ensembl116/)?[A-Za-z0-9_./-]+$", r$path) || grepl("\\.\\.", r$path)) {
    fail(where, "path must be relative, without ..")
  }
  url <- vars[[paste0(r$source, "-url")]]
  if (is.null(url)) fail(where, "source '", r$source, "' has no ", r$source, "-url in _variables.yml")
  row <- grep(sprintf("`%s`", basename(r$url_path)), data_readme, fixed = TRUE, value = TRUE)
  row <- row[grepl(r$md5, row, fixed = TRUE)]
  if (!length(row)) fail(where, "MD5 not on the data/README.md row for ", basename(r$url_path))
}

# Each data/raw/ and @shared/ file is in the checksums.md5 snapshot that is
# in place at its chapter (the latest snapshots/chNN with NN < from_ch).
snap_dirs <- sort(list.files("setup/snapshots", pattern = "^ch[0-9]{2}$"))
for (k in seq_len(nrow(man))) {
  r <- man[k, ]
  sub_path <- if (startsWith(r$path, "data/raw/")) "data/raw/checksums.md5" else
    if (startsWith(r$path, "@shared/")) "_shared/checksums.md5" else
    if (startsWith(r$path, "@ensembl116/")) "_ensembl116/checksums.md5" else next
  before <- snap_dirs[as.integer(sub("ch", "", snap_dirs)) < as.integer(r$from_ch)]
  have <- before[file.exists(file.path("setup/snapshots", before, sub_path))]
  if (!length(have)) {
    fail(sprintf("manifest.tsv, %s: no %s snapshot before chapter %s", r$path, sub_path, r$from_ch))
    next
  }
  sums <- readLines(file.path("setup/snapshots", tail(have, 1), sub_path), warn = FALSE)
  if (!sprintf("%s  %s", r$md5, basename(r$path)) %in% sums) {
    fail(sprintf("manifest.tsv, %s: not in %s/%s with the same MD5", r$path, tail(have, 1), sub_path))
  }
}

# --- 2. index.tsv: each check ---------------------------------------------
idx <- read_tsv("setup/snapshots/index.tsv")
for (k in seq_len(nrow(idx))) {
  r <- idx[k, ]
  where <- sprintf("index.tsv, %s (%s): ", r$file, r$check)
  path <- file.path("setup", r$file)
  if (!file.exists(path)) next   # reported in section 3
  if (r$check %in% c("block", "blockwith")) {
    b <- if (r$check == "block") find_block(r$chapter, filename = r$arg) else find_block(r$chapter, contains = r$arg)
    if (!is.null(b$missing)) fail(where, b$missing)
    else if (!same(b$lines, r$file)) fail(where, sprintf("differs from the block at chapter %s line %d", r$chapter, b$start))
  } else if (r$check == "md5") {
    got <- unname(tools::md5sum(path))
    if (got != r$arg) fail(where, "MD5 is ", got, ", expected ", r$arg)
    text <- read_text(chapter_file(r$chapter))
    if (!grepl(r$arg, text, fixed = TRUE) && !grepl(paste0(substr(r$arg, 1, 8), "…"), text, fixed = TRUE)) {
      fail(where, "chapter ", r$chapter, " does not print ", r$arg)
    }
  } else if (r$check == "append") {
    parts <- strsplit(r$arg, "|", fixed = TRUE)[[1]]
    b <- find_block(r$chapter, filename = parts[2])
    if (!is.null(b$missing)) fail(where, b$missing)
    else {
      expected <- c(readLines(file.path("setup", parts[1]), warn = FALSE), b$lines)
      if (!same(expected, r$file)) fail(where, "is not ", parts[1], " plus the block at chapter ", r$chapter, " line ", b$start)
    }
  } else if (r$check == "printf") {
    pattern <- sprintf("^printf .*>>? ?%s$", gsub("([.])", "\\\\\\1", r$target))
    cmds <- unlist(lapply(blocks_of(r$chapter), function(b) grep(pattern, b$lines, value = TRUE)))
    if (!length(cmds)) { fail(where, "no printf lines for ", r$target, " in chapter ", r$chapter); next }
    tmp <- tempfile("printf"); dir.create(file.path(tmp, dirname(r$target)), recursive = TRUE)
    if (r$arg != "-") file.copy(file.path("setup", r$arg), file.path(tmp, r$target))
    status <- system2("bash", c("-c", shQuote(paste(c(sprintf("cd %s", shQuote(tmp)), cmds), collapse = "\n"))))
    if (status != 0 || !identical(readLines(file.path(tmp, r$target), warn = FALSE),
                                  readLines(path, warn = FALSE))) {
      fail(where, "differs from what chapter ", r$chapter, "'s printf lines write")
    }
    unlink(tmp, recursive = TRUE)
  } else {
    fail(where, "unknown check '", r$check, "'")
  }
}

# --- 3b. the script's built-in values match _variables.yml ----------------
script <- readLines("setup/bioinf-computing-setup.sh", warn = FALSE)
script_value <- function(name) {
  line <- grep(sprintf('^%s="[^"]*"$', name), script, value = TRUE)
  if (length(line) != 1) return(NA)
  sub('^[A-Z_]+="([^"]*)"$', "\\1", line)
}
for (pair in list(c("SETUP_URL", "setup-url"), c("TESTDATA_URL", "testdata-url"),
                  c("ENSEMBL_URL", "ensembl-url"),
                  c("PIXI_VERSION", "pixi-version"))) {
  got <- script_value(pair[1])
  if (is.na(got) || got != vars[[pair[2]]]) {
    fail("setup/bioinf-computing-setup.sh: ", pair[1], " is '", got, "', _variables.yml ", pair[2], " is '", vars[[pair[2]]], "'")
  }
}
for (src in unique(man$source)) {
  if (!any(grepl(sprintf("^\\s+%s\\) base=", src), script))) {
    fail("setup/bioinf-computing-setup.sh: no download base for manifest source '", src, "'")
  }
}

# --- 3b2. env-versions.tsv: the last row is the current environment pair --
env <- read_tsv("setup/env-versions.tsv")
cur <- unname(tools::md5sum(c("setup/pixi.toml", "setup/pixi.lock")))
if (!nrow(env) || !identical(c(env$toml_md5[nrow(env)], env$lock_md5[nrow(env)]), cur)) {
  fail("setup/env-versions.tsv: the last row must be the current pixi.toml and pixi.lock (",
       cur[1], ", ", cur[2], "); add a row whenever the pair changes")
}

# --- 3c. Before-you-start callouts ----------------------------------------
# Chapters 3 to LAST_KNOWN-1 each have one, whose script line names the
# chapter's own number and links the explanation; a test exists for it.
last_known <- as.integer(sub("^LAST_KNOWN=([0-9]+).*", "\\1",
                          grep("^LAST_KNOWN=", script, value = TRUE)))
for (n in 3:(last_known - 1)) {
  where <- sprintf("chapter %d: ", n)
  text <- readLines(chapter_file(sprintf("%02d", n)), warn = FALSE)
  if (sum(grepl(".before-start", text, fixed = TRUE)) != 1) { fail(where, "needs one Before-you-start callout"); next }
  cmds <- regmatches(text, regexpr("bash ~/bioinf-computing-setup\\.sh [0-9]+", text))
  if (!identical(unique(cmds), sprintf("bash ~/bioinf-computing-setup.sh %d", n))) {
    fail(where, "its script line should be `bash ~/bioinf-computing-setup.sh ", n, "`")
  }
  if (!any(grepl("@sec-book-setup-skipping", text, fixed = TRUE))) fail(where, "callout does not link @sec-book-setup-skipping")
  if (!file.exists(sprintf("tests/catchup/ch%02d.sh", n))) fail(where, "no tests/catchup/ch", sprintf("%02d", n), ".sh")
}

# --- 3. no orphans, no missing files --------------------------------------
on_disk <- c(file.path("snapshots", list.files("setup/snapshots", recursive = TRUE, all.files = TRUE)),
             file.path("practice", list.files("setup/practice", recursive = TRUE, all.files = TRUE)))
on_disk <- setdiff(on_disk, "snapshots/index.tsv")
for (f in setdiff(on_disk, idx$file)) fail("setup/", f, ": not in index.tsv")
for (f in setdiff(unique(idx$file), on_disk)) fail("index.tsv: ", f, " does not exist")

# A snapshot's own .gitignore (e.g. ch12's data/) also applies inside this
# repository: a file it ignores is never committed, and the catch-up script
# fails for every reader (CI, 2026-12-09). Run git check-ignore on them all.
if (nzchar(Sys.which("git")) && dir.exists(".git")) {
  paths <- file.path("setup", unique(idx$file))
  ignored <- suppressWarnings(system2("git", c("check-ignore", "--no-index", paths), stdout = TRUE))
  ignored <- ignored[ignored %in% paths & !ignored %in% system2("git", c("ls-files", "setup"), stdout = TRUE)]
  for (f in ignored) fail(f, ": ignored by git and not tracked; add it with git add -f")
}

# --- Report ---------------------------------------------------------------
if (length(problems)) {
  cat(sprintf("setup/: %d problem(s)\n", length(problems)))
  cat(paste0("- ", problems), sep = "\n")
  quit(status = 1)
}
cat(sprintf("setup/ OK: %d downloads, %d snapshot checks over %d files.\n",
            nrow(man), nrow(idx), length(unique(idx$file))))
