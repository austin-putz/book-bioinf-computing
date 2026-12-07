# Computing for Bioinformatics: book project

Worked project for the book *Computing for Bioinformatics*. Counts the
reads in one yeast RNA-seq run; later chapters add to it.

## Layout

- data/raw/   reads as received, read-only; checksums in checksums.md5
- data/meta/  sample sheets and metadata
- data/ref    link to the shared reference (see data/README.md)
- src/        scripts, numbered in run order
- results/    made by the scripts; can be rebuilt
- logs/       one log per run

## Data

Where every input came from: data/README.md.

## How to rerun

    pixi install --locked
    pixi run bash src/01_count_reads.sh

## Software

pixi.toml and pixi.lock (installed with pixi 0.84.2).
