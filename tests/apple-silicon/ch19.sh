#!/usr/bin/env bash
# Chapter 19 on Apple silicon: every command, R, and Python, compared with
# ch19/expected.txt (made on an Intel Mac by this script, --expected).
# The commands are scripts/ch19_values.sh --here, which also checks each
# value the text depends on and stops at the first that differs.
# run.sh starts it in the book folder, with BOOK_REPO set.
set -euo pipefail
here=$BOOK_REPO/tests/apple-silicon/ch19
got=$(mktemp); messages=$(mktemp)
status=0
bash "$BOOK_REPO/scripts/ch19_values.sh" --here > "$got" 2> "$messages" || status=$?
echo "== Messages, and values that differ between computers"; cat "$messages"
if [ "$status" != 0 ]; then tail -n 30 "$got"; echo "FAIL: ch19_values.sh stopped (above)"; exit 1; fi
if [ "${1:-}" = --expected ]; then cp "$got" "$here/expected.txt"; exit; fi
echo "== Output"; cat "$got"
echo "== Differences from the Intel Mac"
if diff "$here/expected.txt" "$got"; then echo "none"; else echo "FAIL: see the lines above"; exit 1; fi
