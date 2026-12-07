#!/usr/bin/env Rscript
# check-tools.R: checks tools.yml and the files generated from it.
#
# Usage, from the book folder (or `make check`):
#   Rscript tests/check-tools.R
# Prints every problem found and exits 1 if there is any; exits 0 and
# prints a one-line summary otherwise. No network access.
#
# Checks:
#   1. the generated files (appendices/_tools/) match what tools.yml and
#      pixi.lock give now (else: run `make tools-tables`);
#   2. ids are unique; every tool and use has its required fields;
#      every use names a declared table, and every table has rows;
#   3. every docs and repo link is https (or http) on an allowed host;
#   4. every taught_in value is a planned book or a sec- anchor that
#      exists in chapters/ or appendices/;
#   5. every package with an environment is in pixi.lock for that
#      environment on every locked platform, and the locked major version
#      matches the release the facts were checked against;
#   6. every facts block has release, language, license, source, and a
#      checked date (web resources: source and checked only);
#   7. DOIs look like DOIs.
#
# Code: MIT (LICENSE-CODE).

suppressPackageStartupMessages(library(yaml))
if (!file.exists("tools.yml")) stop("Run from the book folder (tools.yml not found).")

problems <- character()
fail <- function(...) problems <<- c(problems, paste0(...))

reg <- read_yaml("tools.yml")
lock <- read_yaml(file.path("setup", "pixi.lock"), handlers = list(int = as.numeric))

# --- 1. Generated files are current -----------------------------------------
gen_dir <- file.path("appendices", "_tools")
tmp <- file.path(tempdir(), "tools-check")
unlink(tmp, recursive = TRUE)
status <- system2("Rscript", c(file.path("scripts", "appB_tool_tables.R"), tmp),
                  stdout = FALSE, stderr = FALSE)
if (status != 0) {
  fail("scripts/appB_tool_tables.R failed; run it to see the error.")
} else {
  fresh <- sort(list.files(tmp, pattern = "\\.md$"))
  committed <- sort(list.files(gen_dir, pattern = "\\.md$"))
  stale <- union(setdiff(fresh, committed), setdiff(committed, fresh))
  for (f in intersect(fresh, committed)) {
    if (!identical(readLines(file.path(tmp, f)), readLines(file.path(gen_dir, f)))) {
      stale <- c(stale, f)
    }
  }
  if (length(stale)) {
    fail("appendices/_tools/ is out of date (", paste(sort(stale), collapse = ", "),
         "): run `make tools-tables`.")
  }
}

# --- 2. Ids, required fields, tables ----------------------------------------
ids <- vapply(reg$tools, function(t) t$id %||% "", "")
for (d in unique(ids[duplicated(ids)])) fail("Duplicate tool id: ", d)
table_ids <- vapply(reg$tables, function(t) t$id, "")
rows_per_table <- setNames(integer(length(table_ids)), table_ids)

for (t in reg$tools) {
  who <- t$id %||% "(tool without id)"
  for (f in c("id", "name", "docs", "facts", "uses")) {
    if (is.null(t[[f]])) fail(who, ": missing `", f, "`.")
  }
  for (u in t$uses) {
    where <- paste0(who, " in table ", u$table %||% "?")
    for (f in c("table", "does", "input", "output", "use_when", "taught_in")) {
      if (is.null(u[[f]]) || identical(u[[f]], "")) fail(where, ": missing `", f, "`.")
    }
    if (!is.null(u$table)) {
      if (u$table %in% table_ids) rows_per_table[[u$table]] <- rows_per_table[[u$table]] + 1
      else fail(where, ": table `", u$table, "` is not declared in `tables`.")
    }
  }
}
for (tb in names(rows_per_table)[rows_per_table == 0]) fail("Table ", tb, " has no rows.")

# --- 3. Links on official hosts ---------------------------------------------
host_ok <- function(url) {
  if (!grepl("^https?://", url)) return(FALSE)
  host <- sub("^https?://([^/:]+).*$", "\\1", url)
  any(host == reg$allowed_hosts | endsWith(host, paste0(".", reg$allowed_hosts)))
}
for (t in reg$tools) {
  for (f in c("docs", "repo")) {
    url <- t[[f]]
    if (!is.null(url) && !host_ok(url)) {
      fail(t$id, ": ", f, " link ", url, " is not on a host in `allowed_hosts`.")
    }
  }
  # Where the facts were checked: a web page, which must be official too.
  src <- t$facts$source
  if (!is.null(src) && grepl("^https?://", src) && !host_ok(src)) {
    fail(t$id, ": facts source ", src, " is not on a host in `allowed_hosts`.")
  }
}

# --- 4. taught_in values ----------------------------------------------------
qmd <- c(list.files("chapters", "\\.qmd$", full.names = TRUE),
         list.files("appendices", "\\.qmd$", full.names = TRUE))
anchors <- unique(unlist(regmatches(
  unlist(lapply(qmd, readLines, warn = FALSE)),
  gregexpr("\\{#sec-[A-Za-z0-9_-]+", unlist(lapply(qmd, readLines, warn = FALSE)))
)))
anchors <- sub("^\\{#", "", anchors)
for (t in reg$tools) for (u in t$uses) for (v in unlist(u$taught_in)) {
  if (startsWith(v, "sec-")) {
    if (!v %in% anchors) fail(t$id, ": taught_in `", v, "` is not an anchor in chapters/ or appendices/.")
  } else if (is.null(reg$books[[v]])) {
    fail(t$id, ": taught_in `", v, "` is neither a sec- anchor nor a book in `books`.")
  }
}

# --- 5. Packages against pixi.lock ------------------------------------------
locked <- function(env) {
  per_platform <- lock$environments[[env]]$packages
  if (is.null(per_platform)) return(NULL)
  lapply(per_platform, function(entries) {
    urls <- unlist(lapply(entries, function(e) e$conda))
    stem <- sub("\\.(conda|tar\\.bz2)$", "", basename(urls))
    parts <- strsplit(stem, "-", fixed = TRUE)
    setNames(vapply(parts, function(p) p[length(p) - 1], ""),
             vapply(parts, function(p) paste(head(p, -2), collapse = "-"), ""))
  })
}
# The part of a version whose change may break things: the major number,
# or for 0.x releases the minor too (0.12 -> 0.13 can break; Chapter 2).
major <- function(v) {
  m <- sub("^([0-9]+).*$", "\\1", v)
  if (m == "0") sub("^(0\\.[0-9]+).*$", "\\1", v) else m
}
platforms <- vapply(lock$platforms, function(p) p$name, "")
for (t in reg$tools) for (p in t$packages) {
  env <- p$environment
  if (is.null(env)) next
  versions <- locked(env)
  if (is.null(versions)) {
    fail(t$id, ": environment `", env, "` is not in setup/pixi.lock.")
    next
  }
  for (pl in platforms) {
    v <- versions[[pl]][p$name]
    if (is.null(versions[[pl]]) || is.na(v)) {
      fail(t$id, ": package `", p$name, "` is not locked for ", env, " on ", pl, ".")
    } else if (!is.null(t$facts$release) && major(v) != major(t$facts$release)) {
      fail(t$id, ": locked ", p$name, " ", v, " on ", pl, " but facts were checked for release ",
           t$facts$release, " (major version, or 0.x minor, differs: recheck the facts).")
    }
  }
}

# --- 6. Facts blocks --------------------------------------------------------
for (t in reg$tools) {
  need <- if (identical(t$kind, "web")) c("source", "checked")
          else c("release", "language", "license", "source", "checked")
  for (f in need) if (is.null(t$facts[[f]])) fail(t$id, ": facts has no `", f, "`.")
  if (!is.null(t$facts$checked) && !grepl("^\\d{4}-\\d{2}-\\d{2}$", t$facts$checked)) {
    fail(t$id, ": facts checked `", t$facts$checked, "` is not a date (YYYY-MM-DD).")
  }
}

# --- 7. DOIs ----------------------------------------------------------------
for (t in reg$tools) for (d in unlist(t$doi)) {
  if (!grepl("^10\\.\\d{4,9}/\\S+$", d)) fail(t$id, ": `", d, "` does not look like a DOI.")
}

# --- Report -----------------------------------------------------------------
if (length(problems)) {
  cat(sprintf("tools.yml: %d problem(s)\n", length(problems)))
  cat(paste0("  - ", problems), sep = "\n")
  quit(status = 1)
}
cat(sprintf("tools.yml OK: %d tools, %d tables, generated files current.\n",
            length(reg$tools), length(reg$tables)))
