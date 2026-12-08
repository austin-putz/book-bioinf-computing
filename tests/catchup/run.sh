#!/usr/bin/env bash
# run.sh N: the catch-up test for one chapter, as CI runs it.
#   1. bioinf-computing-setup.sh N   (expect exit 0: no ✗)
#   2. tests/catchup/chNN.sh         (the chapter's commands that use it)
#   3. bioinf-computing-setup.sh N   again: exit 0, no "+" lines, and no
#      file in the book folders or ~/.bashrc changed.
# Runs in the current $HOME; CI gives each run a fresh machine. To try it
# locally without touching your own folders:
#   HOME=$(mktemp -d) bash tests/catchup/run.sh 9
# From the book repository. Code: MIT (LICENSE-CODE).
set -euo pipefail
n=$((10#${1:?usage: run.sh N}))
repo=$(cd "$(dirname "$0")/../.." && pwd)
setup="$repo/setup/bioinf-computing-setup.sh"
out=$(mktemp -d)

state() {   # every file in the book folders and ~/.bashrc, with its MD5
  { find -L ~/bioinf-computing ~/bioinf-computing-shared -path '*/.pixi' -prune -o -type f -print 2>/dev/null || true
    if [ -f ~/.bashrc ]; then echo ~/.bashrc; fi; } | LC_ALL=C sort | while IFS= read -r f; do md5sum "$f"; done
}

echo "== 1. setup $n"
"$BASH" "$setup" "$n" | tee "$out/first.txt"
echo "== 2. tests/catchup/ch$(printf '%02d' "$n").sh"
BOOK_REPO=$repo bash "$repo/tests/catchup/ch$(printf '%02d' "$n").sh"
echo "== 3. setup $n again"
state > "$out/before.txt"
"$BASH" "$setup" "$n" > "$out/second.txt"
state > "$out/after.txt"
if grep -q '^+ ' "$out/second.txt"; then
  echo "FAIL: the second run changed something:"; grep '^+ ' "$out/second.txt"; exit 1
fi
if ! diff "$out/before.txt" "$out/after.txt"; then
  echo "FAIL: files changed during the second run (above)"; exit 1
fi
grep -E '^(!|○)' "$out/second.txt" || true
echo "PASS: chapter $n"
