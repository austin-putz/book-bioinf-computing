#!/usr/bin/env bash
# run.sh N: test Chapter N on an Apple silicon Mac, the reader's way:
#   1. the catch-up test (tests/catchup/run.sh N): a fresh install of the
#      book environment, the files, and Chapter N-1's commands
#   2. tests/apple-silicon/chNN.sh, if there is one: Chapter N's own
#      commands, compared with values from another computer
# Started by hand on GitHub (.github/workflows/apple-silicon.yml).
# Code: MIT (LICENSE-CODE).
set -euo pipefail
n=$((10#${1:?usage: run.sh N}))
BOOK_REPO=$(cd "$(dirname "$0")/../.." && pwd); export BOOK_REPO
nn=$(printf '%02d' "$n")
bash "$BOOK_REPO/tests/catchup/run.sh" "$n"
export PATH="$HOME/.pixi/bin:$PATH"
cd ~/bioinf-computing
echo "== Environment: $(uname -sm), $(du -sh .pixi | cut -f 1)"
own="$BOOK_REPO/tests/apple-silicon/ch$nn.sh"
if [ -f "$own" ]; then echo "== Chapter $n's own commands"; bash "$own"
else echo "No tests/apple-silicon/ch$nn.sh: only the catch-up test ran."; fi
echo "PASS: Apple silicon, chapter $n"
