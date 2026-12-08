---
title: "Chapter NN — Title"
subtitle: "Chapter plan · [core / overview / optional] · draft"
date: YYYY-MM-DD
---

<!-- Copy to chapter_NN.md. Files starting with _ are not rendered.
     Worked example of a filled-in plan: chapter_01.md.
     § numbers refer to book-bioinf-theme/STYLE-GUIDE.md; every feature is
     demonstrated in book-bioinf-theme/example/. -->

**Part:** · **Label:** · **Status:** draft

## From `PLAN_CHAPTERS.md`

- (topic bullets copied from the chapter plan)

## Outcome and check

- **Outcome:** what readers can do after this chapter.
- **Check:** one thing readers can verify themselves (exact expected
  output where possible).

## Learning goals (draft of the opening callout)

1. (3–5 goals, each a verb readers can do)

## Before you start (callout) and the catch-up script

<!-- Every chapter from 3 on (plans/book_folder_setup.md; checklist in
     setup/README.md, "Adding a chapter"). Practice files go in the
     chapter's own folder ~/bioinf-computing/chNN (git and rsync leave it
     out); files several chapters reuse go in ~/bioinf-computing/practice/. -->

- **Know:** 2–5 links to earlier sections.
- **Have:** files, environment, accounts the chapter uses, in plain
  words, with the chapter that makes each. The callout ends "Skipped
  ahead? On the [laptop / cluster]: `bash ~/bioinf-computing-setup.sh
  NN` (@sec-book-setup-skipping)".
- **Adds to the project:** what this chapter leaves for later chapters
  (becomes a `setup/snapshots/chNN/` entry, manifest rows for new
  downloads, and `tests/catchup/chNN+1.sh`; raise `LAST_KNOWN`).

## Sections

<!-- For each key concept: something the reader runs or computes first,
     then the name and the general rule (examples first). Tag each section
     with its visuals in brackets, e.g. [fig-x, tbl-y; key idea; self-check]. -->

1.

## Visuals and teaching aids

### Figures (SVG, §7)

<!-- Hand-drawn SVGs in figures/, colours from theme classes only. Say the
     kind: static, CSS-animated (only when something moves), or stepped
     (pipelines and concepts with 4–7 steps). Name the colour roles (§2). -->

| Label | Section | Kind | What it shows |
|:------|:-------:|:-----|:--------------|
| `fig-` | | | |

### Interactive figure (Observable JS, optional)

- (none, or one figure with one or two inputs and the lesson in words)

### Tables (§5)

| Label | Section | Columns |
|:------|:-------:|:--------|
| `tbl-` | | |

### Code (§6)

- Where each command runs (laptop / login node / compute node), shown as
  `filename="Terminal (laptop)"` etc.; tier
  (executed / shown, not run / precomputed); compute notes for heavy steps;
  annotations for new commands; captured output in `.console` blocks.

### Plots

- (ggplot2 or matplotlib/seaborn; Okabe-Ito; axis units. "None" is fine
  if nothing measured needs plotting.)

### Animation (manim)

- (Usually none. Only for a hard sequence of steps over time; say why an
  SVG, stepped SVG, or CSS animation would not do. Inline clip 20–75 s,
  or a chapter feature 1–4 min.)

### Callouts (§3, at most ~3 per screen)

| Section | Type | Content |
|:-------:|:-----|:--------|
| 1 | Learning goals | |

### Self-checks and exercises (§4)

- Self-checks: one per concept section, with the answer.
- Exercises: required for core chapters; run, inspect, and adapt supplied
  examples rather than write from a blank file.

## Examples and data

- Toy example:
- Running dataset (yeast nf-core/rnaseq test data): exact file, URL,
  size, read count (verified, with date).
- Where commands run (laptop / login node / compute node):

## Misconceptions

<!-- One entry each for the book's misconceptions.yml: id, claim (student's
     voice), reality, probe. Say where each is handled (callout, table,
     text, self-check). -->

- `id`: "claim." Reality. [where]

## Links to other chapters and books

- Builds on:
- Leads to:

## Official links to include

- (project and documentation sites, standards bodies, DOIs; no unofficial
  tutorials or mirrors)

## Further reading (candidates)

<!-- Final list: 3–6 annotated picks, cited by key (§9). Verify with scite
     and fetch BibTeX from the DOI before adding. -->

-

## Austin's notes

-

## Open questions

-
