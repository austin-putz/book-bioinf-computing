# _lib.sh: shared by tests/catchup/chNN.sh (sourced, not run).
# Each chNN.sh runs, in ~/bioinf-computing, commands from chapter NN that
# use what `bioinf-computing-setup.sh NN` built, and stops at the first
# failure. BOOK_REPO is the book repository (default: two folders up).
# Code: MIT (LICENSE-CODE).
set -euo pipefail
BOOK_REPO=${BOOK_REPO:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}
# As a reader's new terminal would after the script's ~/.bashrc line
# (a fresh machine has no pixi on PATH yet).
export PATH="$HOME/.pixi/bin:$PATH"
cd ~/bioinf-computing
step() { printf '  %s\n' "$*"; }
has_md5() {   # file md5
  [[ $(md5sum "$1" | cut -d ' ' -f 1) == "$2" ]] || { echo "FAIL: $1 has the wrong MD5" >&2; exit 1; }
}
cannot_write() {   # dir
  if touch "$1/.catchup-test" 2>/dev/null; then rm -f "$1/.catchup-test"; echo "FAIL: $1 is writable" >&2; exit 1; fi
}
