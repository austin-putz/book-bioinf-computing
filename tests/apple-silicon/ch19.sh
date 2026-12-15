#!/usr/bin/env bash
# Chapter 19 on Apple silicon: every command, R, and Python, compared with
# ch19/expected.txt (made on an Intel Mac by this script, --expected).
# run.sh starts it in the book folder, with BOOK_REPO set.
set -euo pipefail
here=$BOOK_REPO/tests/apple-silicon/ch19
export NO_COLOR=1
if [ -e ch19 ]; then echo "ch19/ already exists: run this in a throwaway home" >&2; exit 1; fi
mkdir ch19; cp "$here/build_db.sql" ch19/
got=$(mktemp)
{ bash "$here/boxes.sh" 2> ch19/messages.txt || true
  echo "##### explore.R"; pixi run Rscript --no-echo "$here/explore.R" 2>> ch19/messages.txt
  echo "##### explore.py"; pixi run python -i < "$here/explore.py" 2>> ch19/messages.txt
  echo "##### bytes"
  md5sum ch19/read_stats.tsv
  head -c 16 ch19/results.sqlite | od -c
  od -A n -c -j 8 -N 4 ch19/yeast.duckdb
} > "$got"
echo "== Messages, and values that differ between computers"; cat ch19/messages.txt
file --version | head -n 1; file ch19/yeast.duckdb ch19/results.sqlite
if [ "${1:-}" = --expected ]; then cp "$got" "$here/expected.txt"; exit; fi
echo "== Output"; cat "$got"
echo "== Differences from the Intel Mac"
if diff "$here/expected.txt" "$got"; then echo "none"; else echo "FAIL: see the lines above"; exit 1; fi
# Errors in messages.txt: only section 2's, which is meant to fail
grep -q "Cannot compare values of type VARCHAR" ch19/messages.txt
if grep -iE 'error|halted' ch19/messages.txt | grep -v 'Binder Error: Cannot compare'; then
  echo "FAIL: an unexpected error (above)"; exit 1
fi
