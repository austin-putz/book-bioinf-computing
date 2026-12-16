#!/usr/bin/env bash
# Chapter 20 on Apple silicon: every box of the chapter, compared with the
# output the chapter prints (made on an Intel Mac), and the download job
# run as ordinary bash for six small runs. scripts/ch20_values.py does it
# and prints a diff of anything that differs. Needs Ensembl, UCSC, NCBI,
# and ENA to be up. run.sh starts it in the book folder, with BOOK_REPO set.
set -euo pipefail
pixi run python "$BOOK_REPO/scripts/ch20_values.py"
