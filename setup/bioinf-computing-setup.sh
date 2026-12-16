#!/usr/bin/env bash
# bioinf-computing-setup.sh: build what a chapter of "Computing for
# Bioinformatics" needs on disk, for readers who skipped ahead.
#
# Usage:
#   bash ~/bioinf-computing-setup.sh N                 # N = the chapter you are starting
#   bash ~/bioinf-computing-setup.sh N --dir PARENT    # first run on a cluster: where the folder goes
#   bash ~/bioinf-computing-setup.sh N --cluster       # treat this machine as a cluster
#
# From a clone of the book repository: bash setup/bioinf-computing-setup.sh N
# (it then uses the clone's setup/ files instead of downloading them).
#
# What it does: works out the state at the START of chapter N (the latest
# version of every file from the chapters before N, in its final place),
# then creates, downloads, or installs only what is missing. It never
# overwrites or moves your files: a file that differs from the book's is
# kept, with a "!" line. Safe to run again.
#
# Report, one line per item:
#   ✓ already there   + done now   ! kept yours   ○ advice   ✗ blocked
# Exit status 1 if any line is ✗, else 0.
#
# The only file outside the book folders it may change is ~/.bashrc: one
# marked block (# >>> bioinf-computing >>> … # <<< bioinf-computing <<<)
# with pixi's PATH line and, on a cluster, PIXI_CACHE_DIR. Delete the
# block to undo it. It never touches SSH config or keys, Homebrew, or
# accounts.
#
# Runs on bash 3.2 (macOS's built-in bash) and newer.
# Plan: plans/book_folder_setup.md in the book repository.
# Code: MIT (LICENSE-CODE in the book repository).

# shellcheck disable=SC2088  # a "~" in a message is text for the reader, not a path
set -u

SETUP_VERSION="2026-12-15"
SETUP_URL="https://raw.githubusercontent.com/austin-putz/book-bioinf-computing/main/setup"
ENSEMBL_URL="https://ftp.ensembl.org/pub/release-116"
TESTDATA_URL="https://raw.githubusercontent.com/nf-core/test-datasets/9dd6d014f560e182047992834a8d267214fbccd1"
PIXI_VERSION="0.84.2"
FIRST_CHAPTER=3
LAST_KNOWN=21              # the last chapter whose start this version knows
BOOK="$HOME/bioinf-computing"
SHARED_SUB="bioinf-computing-shared/references/yeast_R64-1-1_test"
ENSEMBL_SUB="bioinf-computing-shared/references/yeast_R64-1-1_ensembl116"   # Chapter 20
PERSONAL_FILES="README.md NOTEBOOK.md data/README.md @ensembl116/README.md"   # yours once they exist
BLOCK_START="# >>> bioinf-computing >>>"
FA_MD5=e050100d0a9a7d06a8accf8424ad0d98    # genome.fa, decompressed (Chapter 15)
FAI_MD5=2cd76d936cbfa386b14154506c2041b2   # its genome.fa.fai, from seqkit faidx
BLOCK_END="# <<< bioinf-computing <<<"

# --- Report ----------------------------------------------------------------

n_bad=0
n_added=0
ok()    { printf '✓ %s\n' "$*"; }
added() { printf '+ %s\n' "$*"; n_added=$((n_added + 1)); }
kept()  { printf '! %s\n' "$*"; }
note()  { printf '○ %s\n' "$*"; }
bad()   { printf '✗ %s\n' "$*"; n_bad=$((n_bad + 1)); }
hint()  { printf '    %s\n' "$*"; }

finish() {
  echo
  if [ "$n_bad" -gt 0 ]; then
    echo "Blocked: fix the ✗ lines above, then run this script again."
    exit 1
  fi
  echo "Ready for Chapter $N."
  exit 0
}

usage() {
  sed -n '4,10p' "$0" | sed 's/^# \{0,1\}//'
  exit 2
}

# --- Arguments ---------------------------------------------------------------

N=""
DIR_ARG=""
FORCE_CLUSTER=0
while [ $# -gt 0 ]; do
  case "$1" in
    --dir) [ $# -ge 2 ] || usage; DIR_ARG="$2"; shift 2 ;;
    --dir=*) DIR_ARG="${1#--dir=}"; shift ;;
    --cluster) FORCE_CLUSTER=1; shift ;;
    -h|--help) usage ;;
    *) if [ -z "$N" ] && printf '%s' "$1" | grep -Eq '^[0-9]+$'; then N="$1"; shift; else usage; fi ;;
  esac
done
[ -n "$N" ] || usage
N=$(printf "%s" "$N" | sed "s/^0*//"); N=${N:-0}
if [ "$N" -lt "$FIRST_CHAPTER" ]; then
  echo "Chapters 1 and 2 are the setup itself: work through them in order."
  echo "To skip them, run this script with the chapter you are starting (3 or later)."
  exit 2
fi
STATE=$N
[ "$N" -gt "$LAST_KNOWN" ] && STATE=$LAST_KNOWN

# --- Helpers -----------------------------------------------------------------

have() { command -v "$1" >/dev/null 2>&1; }

md5of() {
  if have md5sum; then md5sum "$1" | awk '{print $1}'
  elif have md5; then md5 -q "$1"
  else echo "no-md5-tool"; fi
}

# Absolute, link-free path of an existing folder.
real_dir() { (cd -P "$1" 2>/dev/null && pwd -P); }

# Where this script's setup/ files come from: a clone, or the web.
SCRIPT_DIR=$(cd "$(dirname "$0")" 2>/dev/null && pwd -P)
if [ -f "$SCRIPT_DIR/snapshots/index.tsv" ] && [ -f "$SCRIPT_DIR/../_quarto.yml" ]; then
  FROM_CLONE=1
else
  FROM_CLONE=0
fi
WORK=$(mktemp -d "${TMPDIR:-/tmp}/bioinf-computing-setup.XXXXXX") || { echo "cannot make a temporary folder"; exit 1; }
trap 'rm -rf "$WORK"' EXIT

# Copy (from a clone) or download (from SETUP_URL) one setup/ file.
get_setup_file() {   # rel dest
  mkdir -p "$(dirname "$2")"
  if [ "$FROM_CLONE" = 1 ]; then
    cp "$SCRIPT_DIR/$1" "$2"
  else
    curl -fsSL --retry 2 -o "$2" "$SETUP_URL/$1"
  fi
}

# Download to NAME.part, check the MD5, then rename: an interrupted run
# leaves nothing half-written.
fetch_verified() {   # url dest md5
  mkdir -p "$(dirname "$2")" || return 1
  rm -f "$2.part"
  curl -fsSL --retry 2 -o "$2.part" "$1" || { rm -f "$2.part"; return 1; }
  if [ "$(md5of "$2.part")" != "$3" ]; then rm -f "$2.part"; return 2; fi
  mv "$2.part" "$2"
}

# Make a read-only folder writable for a moment; relock() restores it.
LOCKED_DIRS=""
unlock() {   # dir
  if [ -d "$1" ] && [ ! -w "$1" ]; then
    chmod u+w "$1" && LOCKED_DIRS="$LOCKED_DIRS
$1"
  fi
}
relock() {
  printf '%s\n' "$LOCKED_DIRS" | while IFS= read -r d; do
    [ -n "$d" ] && chmod a-w "$d"/* "$d" 2>/dev/null
  done
  LOCKED_DIRS=""
}

# Path of a target in the report and on disk: @shared/ is the shared folder,
# @ensembl116/ the second one (Chapter 20).
on_disk() {
  case "$1" in
    @shared/*) printf '%s/%s' "$SHARED" "${1#@shared/}" ;;
    @ensembl116/*) printf '%s/%s' "$ENSEMBL" "${1#@ensembl116/}" ;;
    *) printf '%s/%s' "$BOOK" "$1" ;;
  esac
}
shown() {
  case "$1" in
    @shared/*) printf '%s/%s' "$SHARED_SHOWN" "${1#@shared/}" ;;
    @ensembl116/*) printf '%s/%s' "$ENSEMBL_SHOWN" "${1#@ensembl116/}" ;;
    *) printf '%s' "$1" ;;
  esac
}

# --- Header ------------------------------------------------------------------

IS_CLUSTER=0
SCHEDULER=""
for s in sbatch qsub bsub; do
  if have "$s"; then SCHEDULER=$s; break; fi
done
[ -n "$SCHEDULER" ] && IS_CLUSTER=1
[ "$FORCE_CLUSTER" = 1 ] && IS_CLUSTER=1
MACHINE="laptop"; [ "$IS_CLUSTER" = 1 ] && MACHINE="cluster"

echo "bioinf-computing-setup.sh (setup files of $SETUP_VERSION)"
if [ "$FROM_CLONE" = 1 ]; then echo "Files from the clone: $SCRIPT_DIR"; else echo "Files from: $SETUP_URL"; fi
echo "Getting ready for Chapter $N, on this $MACHINE${SCHEDULER:+ ($SCHEDULER found)}."
if [ "$N" -gt "$LAST_KNOWN" ]; then
  echo "This version knows chapters up to $LAST_KNOWN; it builds the state at the start of Chapter $LAST_KNOWN."
fi
echo

if ! have curl; then bad "curl not found: install it, then run this again"; finish; fi

if [ "$FROM_CLONE" = 1 ]; then
  cp "$SCRIPT_DIR/manifest.tsv" "$WORK/manifest.tsv"
  cp "$SCRIPT_DIR/snapshots/index.tsv" "$WORK/index.tsv"
else
  if ! get_setup_file manifest.tsv "$WORK/manifest.tsv" || ! get_setup_file snapshots/index.tsv "$WORK/index.tsv"; then
    bad "could not download the setup file list from $SETUP_URL"
    hint "Check your internet connection (on a cluster: are you on a node with internet?)."
    finish
  fi
fi

# --- Old layout --------------------------------------------------------------

old=$(ls -d "$HOME"/bioinf-computing-ch[0-9][0-9] "$HOME/bioinf-shared" 2>/dev/null)
if [ -n "$old" ]; then
  note "folders from the book's old layout:"
  printf '%s\n' "$old" | sed "s|^$HOME|    ~|"
  hint "The book now keeps chapter folders inside ~/bioinf-computing (ch01/, ch02/, …) and"
  hint "the shared reference in ~/$SHARED_SUB. Move them yourself if you want"
  hint "them (for example: mv ~/bioinf-computing-ch07 ~/bioinf-computing/ch07). This script moves nothing."
fi

# --- The book folder ---------------------------------------------------------

# A clone of the book repository has a book project's _quarto.yml; the
# reader's own project has a small one from Chapter 12 (type: default).
is_book_clone() { [ -f "$1/_quarto.yml" ] && grep -qE '^[[:space:]]*type:[[:space:]]*book' "$1/_quarto.yml"; }

PARENT=""
if [ -n "$DIR_ARG" ]; then
  if [ ! -d "$DIR_ARG" ]; then
    bad "--dir $DIR_ARG: no such folder (give an existing folder; the script makes bioinf-computing inside it)"
    finish
  fi
  PARENT=$(real_dir "$DIR_ARG")
  if [ ! -w "$PARENT" ]; then bad "--dir $PARENT: you cannot write there"; finish; fi
  case "$PARENT" in
    *scratch*|*tmp*|*TMP*) note "--dir $PARENT looks like scratch or temporary storage, which clusters purge; prefer work or project storage" ;;
  esac
  case "$PARENT" in
    "$(real_dir "$HOME")"|"$(real_dir "$HOME")"/*) [ "$IS_CLUSTER" = 1 ] && note "--dir $PARENT is inside your home folder, which is small on most clusters" ;;
  esac
fi

if [ -L "$BOOK" ]; then
  target=$(real_dir "$BOOK")
  if [ -z "$target" ]; then
    bad "~/bioinf-computing is a link to a folder that does not exist: $(readlink "$BOOK")"
    hint "Make that folder again, or remove the link (rm ~/bioinf-computing, no slash) and rerun with --dir."
    finish
  fi
  if [ -n "$PARENT" ] && [ "$target" != "$PARENT/bioinf-computing" ]; then
    bad "~/bioinf-computing already links to $target, not to $PARENT/bioinf-computing"
    hint "Run without --dir to use the existing folder."
    finish
  fi
  ok "~/bioinf-computing (a link to $target)"
  [ -z "$PARENT" ] && PARENT=$(dirname "$target")
elif [ -d "$BOOK" ]; then
  if [ -n "$PARENT" ] && [ "$(real_dir "$BOOK")" != "$PARENT/bioinf-computing" ]; then
    bad "~/bioinf-computing is a real folder; this script will not move your files to $PARENT"
    hint "To move it yourself:  mv ~/bioinf-computing $PARENT/  &&  ln -s $PARENT/bioinf-computing ~/bioinf-computing"
    finish
  fi
  ok "~/bioinf-computing"
  if [ "$IS_CLUSTER" = 1 ] && [ -z "$PARENT" ]; then
    note "~/bioinf-computing is in your home folder, which is small on most clusters (Chapter 10)"
  fi
  [ -z "$PARENT" ] && PARENT=$(dirname "$(real_dir "$BOOK")")
elif [ -e "$BOOK" ]; then
  bad "~/bioinf-computing exists but is not a folder; rename it, then rerun"
  finish
else
  if [ "$IS_CLUSTER" = 1 ] && [ -z "$PARENT" ]; then
    bad "on a cluster the first run needs --dir: home folders are small, and pixi's files would fill yours"
    hint "Find your site's work or project storage (large, not purged; often /work, /project, /projects,"
    hint "/storage); never /scratch or \$TMPDIR. The book's sites are in Appendix A. Then:"
    hint "  bash ~/bioinf-computing-setup.sh $N --dir /work/<group>/<user>"
    finish
  fi
  if [ -n "$PARENT" ]; then
    if [ -e "$PARENT/bioinf-computing" ] && is_book_clone "$PARENT/bioinf-computing"; then
      bad "$PARENT/bioinf-computing is a clone of the book repository, not a book folder"
      finish
    fi
    if ! { mkdir -p "$PARENT/bioinf-computing" && ln -s "$PARENT/bioinf-computing" "$BOOK"; }; then
      bad "could not make $PARENT/bioinf-computing and the link ~/bioinf-computing"
      finish
    fi
    added "~/bioinf-computing (a link to $PARENT/bioinf-computing)"
    df -h "$PARENT" 2>/dev/null | tail -n 1 | awk '{print "    free space there: " $4 " of " $2}'
  else
    mkdir -p "$BOOK" || { bad "could not make ~/bioinf-computing"; finish; }
    added "~/bioinf-computing"
    PARENT=$HOME
  fi
fi

if is_book_clone "$BOOK"; then
  bad "~/bioinf-computing contains the book's _quarto.yml: it is a clone of the book repository, not your book folder"
  hint "Clone the repository under another name (it is book-bioinf-computing by default)."
  finish
fi

# The shared reference sits beside the book folder on a cluster (home is
# small there), and in your home folder on a laptop.
if [ "$IS_CLUSTER" = 1 ]; then SHARED_ROOT=$PARENT; else SHARED_ROOT=$HOME; fi
SHARED="$SHARED_ROOT/$SHARED_SUB"
ENSEMBL="$SHARED_ROOT/$ENSEMBL_SUB"
if [ "$SHARED_ROOT" = "$HOME" ]; then SHARED_SHOWN="~/$SHARED_SUB"; else SHARED_SHOWN=$SHARED; fi
if [ "$SHARED_ROOT" = "$HOME" ]; then ENSEMBL_SHOWN="~/$ENSEMBL_SUB"; else ENSEMBL_SHOWN=$ENSEMBL; fi

# --- pixi --------------------------------------------------------------------

BASHRC="$HOME/.bashrc"
block_lines=""   # lines the marked block should hold

if [ "$IS_CLUSTER" = 1 ]; then
  if [ -n "${PIXI_CACHE_DIR:-}" ]; then
    ok "PIXI_CACHE_DIR=$PIXI_CACHE_DIR"
  else
    export PIXI_CACHE_DIR="$PARENT/pixi-cache"
    mkdir -p "$PIXI_CACHE_DIR"
    if [ -f "$BASHRC" ] && grep -q 'PIXI_CACHE_DIR' "$BASHRC"; then
      note "~/.bashrc sets PIXI_CACHE_DIR, but not in this shell; using $PIXI_CACHE_DIR for this run"
    else
      block_lines="${block_lines}export PIXI_CACHE_DIR=\"$PIXI_CACHE_DIR\"
"
    fi
  fi
fi

PIXI=""
if have pixi; then
  PIXI=$(command -v pixi)
elif [ -x "$HOME/.pixi/bin/pixi" ]; then
  PIXI="$HOME/.pixi/bin/pixi"
fi
if [ -n "$PIXI" ]; then
  v=$("$PIXI" --version 2>/dev/null | awk '{print $2}')
  ok "pixi $v ($PIXI)"
  if [ "$v" != "$PIXI_VERSION" ]; then
    note "the book was tested with pixi $PIXI_VERSION (Chapter 2, \"Reading a version number\")"
  fi
else
  if [ "$IS_CLUSTER" = 1 ]; then echo "    Installing pixi; this can take a minute."; fi
  if curl -fsSL https://pixi.sh/install.sh |
       PIXI_VERSION="v$PIXI_VERSION" PIXI_NO_PATH_UPDATE=1 PIXI_NO_TELEMETRY=1 bash >"$WORK/pixi-install.log" 2>&1 &&
     [ -x "$HOME/.pixi/bin/pixi" ]; then
    PIXI="$HOME/.pixi/bin/pixi"
    added "pixi $PIXI_VERSION in ~/.pixi/bin (installer telemetry off)"
  else
    bad "pixi did not install; the installer said:"
    tail -n 5 "$WORK/pixi-install.log" | sed 's/^/    /'
    finish
  fi
fi
case "$PIXI" in
  "$HOME/.pixi/bin/pixi")
    if [ ! -f "$BASHRC" ] || ! grep -q '\.pixi/bin' "$BASHRC"; then
      block_lines="${block_lines}export PATH=\"\$HOME/.pixi/bin:\$PATH\"
"
    fi ;;
esac

# Add missing lines to the marked block at the end of ~/.bashrc.
if [ -n "$block_lines" ]; then
  touch "$BASHRC"
  if grep -qF "$BLOCK_START" "$BASHRC"; then
    printf '%s' "$block_lines" > "$WORK/block-add"
    awk -v end="$BLOCK_END" -v add="$WORK/block-add" '
      $0 == end { while ((getline l < add) > 0) print l }
      { print }' "$BASHRC" > "$WORK/bashrc.new" && cat "$WORK/bashrc.new" > "$BASHRC"
  else
    { echo; echo "$BLOCK_START"; printf '%s' "$block_lines"; echo "$BLOCK_END"; } >> "$BASHRC"
  fi
  printf '%s' "$block_lines" | while IFS= read -r l; do added "~/.bashrc: $l"; done
fi
if [ -f "$BASHRC" ] && grep -qF "$BLOCK_START" "$BASHRC"; then
  start_line=$(grep -nF "$BLOCK_START" "$BASHRC" | head -n 1 | cut -d: -f1)
  early=$(head -n "$((start_line - 1))" "$BASHRC" | grep -nE '(^|[;&|[:space:]])return([[:space:];)]|$)' | head -n 1 | cut -d: -f1)
  if [ -n "$early" ]; then
    note "~/.bashrc returns early for non-interactive shells (line $early), above the bioinf-computing block"
    hint "Interactive terminals see the block; scripts and 'ssh host command' do not. Call pixi as ~/.pixi/bin/pixi there."
  fi
fi

# --- Book environment ----------------------------------------------------------

cd "$BOOK" || { bad "cannot enter ~/bioinf-computing"; finish; }
for f in pixi.toml pixi.lock env-versions.tsv; do
  get_setup_file "$f" "$WORK/$f" || { bad "could not get the book's $f"; finish; }
done
# Both files exactly as an older book version had them (env-versions.tsv):
# a reader who never changed them gets the book's current pair, with a
# backup of theirs. Anything else (edited, pixi add, a mixed pair) is kept.
older_env_pair() {
  [ -f pixi.toml ] && [ -f pixi.lock ] || return 1
  cmp -s pixi.toml "$WORK/pixi.toml" && cmp -s pixi.lock "$WORK/pixi.lock" && return 1
  t=$(md5of pixi.toml); l=$(md5of pixi.lock)
  grep -v '^#' "$WORK/env-versions.tsv" | tail -n +2 |
    awk -F '\t' -v t="$t" -v l="$l" '$2 == t && $3 == l { found = 1 } END { exit !found }'
}
if older_env_pair; then
  if cp pixi.toml pixi.toml.bak && cp pixi.lock pixi.lock.bak &&
     cp "$WORK/pixi.toml" pixi.toml && cp "$WORK/pixi.lock" pixi.lock; then
    added "pixi.toml, pixi.lock updated to the book's (yours matched an older book version; saved as pixi.toml.bak, pixi.lock.bak)"
  else
    bad "could not update pixi.toml and pixi.lock to the book's"
  fi
fi
for f in pixi.toml pixi.lock; do
  if [ ! -e "$f" ]; then
    cp "$WORK/$f" "$f" && added "$f (the book's)"
  elif cmp -s "$f" "$WORK/$f"; then
    ok "$f"
  else
    kept "$f differs from the book's (kept yours)"
    hint "If you did not change it on purpose, get the book's: curl -fLO $SETUP_URL/$f"
  fi
done
# Chapter 15: Biostrings needs GenomeInfoDbData, which installs through a
# post-link script; pixi skips those unless this project allows them.
if [ "$STATE" -ge 15 ]; then
  if grep -qs '^run-post-link-scripts *= *"insecure"' .pixi/config.toml; then
    ok "pixi setting run-post-link-scripts = insecure (this project only)"
  elif "$PIXI" config set --local run-post-link-scripts insecure >"$WORK/config.log" 2>&1; then
    added "pixi setting run-post-link-scripts = insecure (this project only; Chapter 15 explains it)"
  else
    bad "could not set pixi's run-post-link-scripts:"
    tail -n 3 "$WORK/config.log" | sed 's/^/    /'
  fi
fi
had_env=0; [ -d .pixi/envs/default ] && had_env=1
[ "$had_env" = 0 ] && echo "    Installing the book environment with pixi; the first time takes a few minutes."
if "$PIXI" install --locked >"$WORK/pixi.log" 2>&1; then
  if [ "$had_env" = 1 ]; then ok "book environment (pixi install --locked)"; else added "book environment (pixi install --locked)"; fi
  # Installed before the setting was made: its post-link script never ran,
  # and pixi install does not rerun it (Chapter 15).
  if [ "$STATE" -ge 15 ] && ls .pixi/envs/default/conda-meta/bioconductor-genomeinfodbdata-*.json >/dev/null 2>&1 &&
     [ ! -d .pixi/envs/default/lib/R/library/GenomeInfoDbData ]; then
    if "$PIXI" reinstall bioconductor-genomeinfodbdata >"$WORK/pixi.log" 2>&1 &&
       [ -d .pixi/envs/default/lib/R/library/GenomeInfoDbData ]; then
      added "GenomeInfoDbData installed (pixi reinstall bioconductor-genomeinfodbdata; Biostrings needs it)"
    else
      bad "GenomeInfoDbData could not be installed (Biostrings needs it):"
      tail -n 4 "$WORK/pixi.log" | sed 's/^/    /'
      hint "It downloads from bioconductor.org; check the connection and rerun."
    fi
  fi
else
  bad "pixi install --locked failed:"
  tail -n 6 "$WORK/pixi.log" | sed 's/^/    /'
  hint "If pixi.toml and pixi.lock do not match, download both again (Chapter 2)."
  finish
fi
# Chapter 20: the SRA Toolkit, in an environment of its own.
if [ "$STATE" -ge 21 ]; then
  had_sra=0; [ -d .pixi/envs/sra ] && had_sra=1
  if "$PIXI" install --locked -e sra >"$WORK/pixi.log" 2>&1; then
    if [ "$had_sra" = 1 ]; then ok "sra environment (pixi install --locked -e sra)"; else added "sra environment (pixi install --locked -e sra)"; fi
  else
    bad "pixi install --locked -e sra failed:"
    tail -n 6 "$WORK/pixi.log" | sed 's/^/    /'
    hint "If your pixi.toml has no sra environment, get the book's (Chapter 2)."
  fi
fi

# --- Folders -------------------------------------------------------------------

make_dir() {   # path (relative to the book folder)
  if [ -d "$1" ]; then ok "$1/"; else mkdir -p "$1" && added "$1/"; fi
}
[ "$STATE" -le 3 ] && make_dir ch01
if [ "$STATE" -ge 4 ]; then
  made=""
  for d in data/raw data/meta src results logs; do
    [ -d "$d" ] || { mkdir -p "$d" && made="$made $d/"; }
  done
  if [ -n "$made" ]; then added "project folders:$made"; else ok "project folders (data/raw, data/meta, src, results, logs)"; fi
fi
[ "$STATE" -ge 11 ] && make_dir jobs
if [ "$STATE" -ge 4 ] && [ ! -d "$SHARED" ]; then
  mkdir -p "$SHARED" && added "$(shown @shared/)"
fi
if [ "$STATE" -ge 21 ] && [ ! -d "$ENSEMBL" ]; then
  mkdir -p "$ENSEMBL" && added "$(shown @ensembl116/)"
fi

# --- Downloads -----------------------------------------------------------------

# For each file (source and URL), the row with the highest from_ch <= STATE.
grep -v '^#' "$WORK/manifest.tsv" | tail -n +2 |
  awk -F '\t' -v n="$STATE" '$5 <= n { k = $2 FS $3; if (!(k in best) || $5 > from[k]) { best[k] = $0; from[k] = $5 } }
                             END { for (u in best) print best[u] }' | sort > "$WORK/downloads.tsv"
grep -v '^#' "$WORK/manifest.tsv" | tail -n +2 > "$WORK/all-downloads.tsv"

while IFS="$(printf '\t')" read -r path source url_path md5 from_ch; do
  dest=$(on_disk "$path")
  label=$(shown "$path")
  if [ -f "$dest" ]; then
    if [ "$(md5of "$dest")" = "$md5" ]; then ok "$label  checksum OK"
    else
      bad "$label: checksum does not match the book's"
      hint "Blocked until it does. Remove it and rerun: chmod u+w \"$(dirname "$dest")\" && rm \"$dest\""
    fi
    continue
  fi
  # Already moved on by a later chapter (e.g. Chapter 3 moves the reads to data/raw)?
  later=$(awk -F '\t' -v s="$source" -v u="$url_path" -v f="$from_ch" '$2 == s && $3 == u && $5 > f { print $1 }' "$WORK/all-downloads.tsv")
  moved=""
  for p in $later; do
    if [ -f "$(on_disk "$p")" ] && [ "$(md5of "$(on_disk "$p")")" = "$md5" ]; then moved=$p; fi
  done
  if [ -n "$moved" ]; then ok "$label  (already moved to $(shown "$moved"))"; continue; fi
  unlock "$(dirname "$dest")"
  case "$source" in
    testdata) base=$TESTDATA_URL ;;
    ensembl) base=$ENSEMBL_URL ;;
    *) bad "$label: unknown source '$source' in manifest.tsv"; continue ;;
  esac
  fetch_verified "$base/$url_path" "$dest" "$md5"
  case $? in
    0) added "$label  downloaded, checksum OK" ;;
    2) bad "$label: downloaded, but the checksum does not match; nothing kept, rerun to try again" ;;
    *) bad "$label: download failed ($base/$url_path); rerun to try again" ;;
  esac
done < "$WORK/downloads.tsv"

# --- Files from the chapters (snapshots) -----------------------------------------

# For each target, the latest snapshots/chK/ file with K < STATE.
grep -v '^#' "$WORK/index.tsv" | tail -n +2 | cut -f 1,2 | sort -u |
  awk -F '\t' -v n="$STATE" '
    $1 ~ /^snapshots\/ch[0-9][0-9]\// { k = substr($1, 13, 2) + 0
      if (k < n && (!($2 in best) || k > kk[$2])) { best[$2] = $1; kk[$2] = k } }
    END { for (t in best) print t "\t" best[t] }' | sort > "$WORK/snapshots.tsv"
# Every book version of every target, to tell "an older book version"
# (brought up to date) from "yours" (kept).
grep -v '^#' "$WORK/index.tsv" | tail -n +2 | cut -f 1,2 | sort -u |
  awk -F '\t' '$1 ~ /^snapshots\/ch[0-9][0-9]\// { print $2 "\t" $1 }' > "$WORK/all-snapshots.tsv"

# A job script that differs only in its #SBATCH --account line: Chapter 10
# has Nova readers delete it and SCINet readers fill in their account.
same_but_account() {   # target file-on-disk book-copy
  case "$1" in jobs/*.sbatch) ;; *) return 1 ;; esac
  cmp -s <(grep -v '^#SBATCH --account=' "$2") <(grep -v '^#SBATCH --account=' "$3")
}

# Is FILE (on disk) identical to an older book version of TARGET?
older_book_version() {   # target newest-snapshot file
  local f
  while IFS= read -r f; do
    if get_setup_file "$f" "$WORK/older" 2>/dev/null && cmp -s "$WORK/older" "$3"; then return 0; fi
  done < <(awk -F '\t' -v t="$1" -v n="$2" '$1 == t && $2 != n { print $2 }' "$WORK/all-snapshots.tsv")
  return 1
}

gitignore_missing=""
while IFS="$(printf '\t')" read -r target file; do
  dest=$(on_disk "$target")
  label=$(shown "$target")
  get_setup_file "$file" "$WORK/snap" || { bad "$label: could not get the book's copy ($file)"; continue; }
  if [ ! -e "$dest" ]; then
    unlock "$(dirname "$dest")"
    mkdir -p "$(dirname "$dest")" && cp "$WORK/snap" "$dest" && added "$label"
    case "$target" in ch07/bin/count_lines.sh) chmod u+x "$dest" ;; esac
  elif cmp -s "$dest" "$WORK/snap"; then
    ok "$label"
  elif [ "$target" = "@shared/checksums.md5" ] && [ "$STATE" -ge 16 ] &&
       cmp -s "$dest" <(cat "$WORK/snap"; printf '%s  genome.fa\n%s  genome.fa.fai\n' "$FA_MD5" "$FAI_MD5"); then
    ok "$label (with Chapter 15's genome.fa and genome.fa.fai)"
  elif same_but_account "$target" "$dest" "$WORK/snap"; then
    ok "$label (yours: only the --account line differs)"
  elif older_book_version "$target" "$file" "$dest"; then
    unlock "$(dirname "$dest")"
    chmod u+w "$dest" 2>/dev/null
    if cp "$WORK/snap" "$dest"; then
      added "$label (updated to the book's Chapter $(printf '%s' "$file" | cut -c 13-14 | sed 's/^0//') version)"
    else
      bad "$label: could not update it to the book's newer version"
    fi
  elif printf ' %s ' "$PERSONAL_FILES" | grep -qF " $target "; then
    ok "$label (yours)"
  elif [ "$target" = ".gitignore" ]; then
    while IFS= read -r rule; do
      bare=${rule#/}
      grep -qxF "$rule" "$dest" || grep -qxF "$bare" "$dest" || gitignore_missing="$gitignore_missing$rule
"
    done < "$WORK/snap"
    if [ -n "$gitignore_missing" ]; then
      kept ".gitignore lacks lines the book uses (kept yours); add them with: code .gitignore"
      printf '%s' "$gitignore_missing" | while IFS= read -r rule; do hint "$rule"; done
    else
      ok ".gitignore (yours, with the book's lines)"
    fi
  else
    kept "$label differs from the book's copy (kept yours)"
    if [ "$FROM_CLONE" = 1 ]; then hint "The book's copy: cp \"$SCRIPT_DIR/$file\" \"$dest.book\""
    else hint "The book's copy: curl -fL -o \"$dest.book\" $SETUP_URL/$file"; fi
  fi
done < "$WORK/snapshots.tsv"

# Chapter 12's count tables are read-only, like data/raw (a copy cannot do that).
if [ "$STATE" -ge 13 ] && [ -d data/counts ]; then
  if [ -w data/counts ] || [ -n "$(find data/counts -type f -perm -u+w 2>/dev/null)" ]; then
    chmod a-w data/counts/* data/counts && added "data/counts/ made read-only"
  else
    ok "data/counts/ read-only"
  fi
fi

# --- Practice files and the reference link -----------------------------------------

if [ "$STATE" -ge 6 ]; then
  if [ -d practice/share ]; then ok "practice/share/"
  else
    if get_setup_file practice/share.sh "$WORK/share.sh" &&
       bash "$WORK/share.sh" >/dev/null 2>"$WORK/share.err" && [ -d practice/share ]; then
      added "practice/share/ and practice/where.sh (Chapter 5's practice files)"
    else
      bad "practice/share/ could not be made:"
      sed 's/^/    /' "$WORK/share.err" 2>/dev/null
    fi
  fi
fi

if [ "$STATE" -ge 4 ]; then
  if [ -L data/ref ]; then
    if [ -d data/ref ] && [ -f data/ref/genome.fa.gz ] && [ -f data/ref/genes.gtf.gz ]; then
      ok "data/ref -> $(readlink data/ref)"
    else
      bad "data/ref is a link to $(readlink data/ref), which has no genome.fa.gz and genes.gtf.gz"
      hint "Relink it: unlink data/ref && ln -s $SHARED data/ref"
    fi
  elif [ -e data/ref ]; then
    kept "data/ref is not a link (kept yours); the book links it to $SHARED"
  else
    unlock data
    ln -s "$SHARED" data/ref && added "data/ref -> $SHARED"
  fi
  # Read-only, as Chapter 3 leaves them.
  relock
  if [ -w data/raw ] || [ -n "$(find data/raw -type f -perm -u+w 2>/dev/null | head -n 1)" ]; then
    chmod a-w data/raw/* data/raw 2>/dev/null && added "data/raw/ made read-only (Chapter 3)"
  else
    ok "data/raw/ read-only"
  fi
  if [ -w "$SHARED" ]; then
    chmod a-w "$SHARED"/* "$SHARED" 2>/dev/null && added "$(shown @shared/) made read-only (Chapter 3)"
  fi
fi
relock
# Chapter 20's Ensembl reference: check all four files, then read-only.
if [ "$STATE" -ge 21 ] && [ "$n_bad" -eq 0 ]; then
  if (cd "$ENSEMBL" && md5sum -c --quiet checksums.md5 >/dev/null 2>&1); then
    if [ -w "$ENSEMBL" ]; then
      chmod a-w "$ENSEMBL"/* "$ENSEMBL" && added "$(shown @ensembl116/) checked and made read-only (Chapter 20)"
    else
      ok "$(shown @ensembl116/) read-only, checksums OK"
    fi
  else
    bad "$(shown @ensembl116/checksums.md5): md5sum -c fails"
  fi
fi

# --- The indexed reference (Chapter 15) -----------------------------------------
# genome.fa, genome.fa.fai, and checksums.md5 in the shared folder are one
# unit: whatever is missing is built and checked in a folder beside it, and
# moved in only when both checksums match. A file of yours is never replaced;
# if one stands in the way, Chapter 16 has no usable reference, so the script
# reports it as blocking (✗) and says how to clear it.
if [ "$STATE" -ge 16 ] && [ "$n_bad" -eq 0 ]; then
  fa="$SHARED/genome.fa"; fai="$SHARED/genome.fa.fai"; sums="$SHARED/checksums.md5"
  ref_ok=1
  if [ -f "$fa" ] && [ "$(md5of "$fa")" != "$FA_MD5" ]; then
    bad "$(shown @shared/genome.fa) differs from the book's (MD5 $FA_MD5); kept yours, not indexed"
    hint "Chapter 16 needs the book's genome.fa there. Move yours elsewhere (chmod u+w the folder first), then run this script again."
    ref_ok=0
  fi
  get_setup_file snapshots/ch03/_shared/checksums.md5 "$WORK/sums2" || ref_ok=0
  { cat "$WORK/sums2"; printf '%s  genome.fa\n%s  genome.fa.fai\n' "$FA_MD5" "$FAI_MD5"; } > "$WORK/sums4"
  if [ "$ref_ok" = 1 ] && [ -f "$sums" ] && ! cmp -s "$sums" "$WORK/sums2" && ! cmp -s "$sums" "$WORK/sums4"; then
    bad "$(shown @shared/checksums.md5) has other entries than the book's; kept yours, not indexed"
    hint "Chapter 16 needs genome.fa and genome.fa.fai there, listed in checksums.md5: add them as Chapter 15 (\"Index the shared reference, once\") does, then run this script again."
    ref_ok=0
  fi
  if [ "$ref_ok" = 1 ] && [ -f "$fa" ] && [ -f "$fai" ] && [ "$(md5of "$fai")" = "$FAI_MD5" ] && cmp -s "$sums" "$WORK/sums4"; then
    ok "$(shown @shared/genome.fa), genome.fa.fai  checksums OK"
  elif [ "$ref_ok" = 1 ]; then
    stage=$(mktemp -d "$(dirname "$SHARED")/.stage.XXXXXX")
    if [ -f "$fa" ]; then cp "$fa" "$stage/genome.fa"
    else gzip -dc "$SHARED/genome.fa.gz" > "$stage/genome.fa"
    fi
    "$PIXI" run seqkit faidx "$stage/genome.fa" >"$WORK/faidx.log" 2>&1
    cp "$WORK/sums4" "$stage/checksums.md5"
    if [ "$(md5of "$stage/genome.fa")" = "$FA_MD5" ] && [ -f "$stage/genome.fa.fai" ] &&
       [ "$(md5of "$stage/genome.fa.fai")" = "$FAI_MD5" ]; then
      unlock "$SHARED"
      chmod u+w "$fai" "$sums" 2>/dev/null
      [ -f "$fa" ] || mv "$stage/genome.fa" "$fa"
      mv -f "$stage/genome.fa.fai" "$fai" && mv -f "$stage/checksums.md5" "$sums"
      relock
      if (cd "$SHARED" && md5sum -c --quiet checksums.md5 >/dev/null 2>&1); then
        added "$(shown @shared/genome.fa), genome.fa.fai  built, checked, installed (Chapter 15)"
      else
        bad "$(shown @shared/checksums.md5): md5sum -c fails after installing genome.fa and genome.fa.fai"
      fi
    else
      bad "genome.fa or genome.fa.fai did not match the book's checksums; nothing installed"
      tail -n 3 "$WORK/faidx.log" | sed 's/^/    /'
    fi
    rm -rf "$stage"
  fi
fi

# --- The STAR index (Chapter 16) ---------------------------------------------------
# star_index/ in the shared folder, with BUILD.txt last: the STAR version, the
# setting, and the checksums of genome.fa and genes.gtf.gz it was built from.
# Built in a folder beside the shared one and moved in (one rename) only when
# STAR finished. An index is kept when it has its main files and its BUILD.txt
# says exactly what a build now would say (the check src/08_align.sh makes);
# any other (another STAR version, a changed reference, an interrupted or
# incomplete build) is renamed star_index.bak and built again.
star_build_record() {
  echo "star $STAR_V"
  echo "settings --genomeSAindexNbases 7, annotation genes.gtf.gz"
  (cd "$SHARED" && md5sum genome.fa genes.gtf.gz)
}
star_index_ok() {   # folder
  [ -s "$1/Genome" ] && [ -s "$1/SA" ] && [ -s "$1/SAindex" ] &&
    [ "$(cat "$1/BUILD.txt" 2>/dev/null)" = "$(star_build_record 2>/dev/null)" ]
}
if [ "$STATE" -ge 17 ] && [ "$n_bad" -eq 0 ]; then
  idx="$SHARED/star_index"
  STAR_V=$("$PIXI" run STAR --version 2>/dev/null)
  if star_index_ok "$idx"; then
    ok "$(shown @shared/star_index)  BUILD.txt matches STAR $STAR_V and the reference"
  elif [ -e "$idx.bak" ] && [ -e "$idx" ]; then
    bad "$(shown @shared/star_index) does not match its BUILD.txt, and star_index.bak exists too"
    hint "Delete one of them (chmod -R u+w first), then run this script again (Chapter 16 builds the index)."
  else
    stage=$(mktemp -d "$(dirname "$SHARED")/.stage.XXXXXX")
    mkdir "$stage/star_index"
    gzip -dc "$SHARED/genes.gtf.gz" > "$stage/genes.gtf"
    if "$PIXI" run STAR --runMode genomeGenerate --runThreadN 2 \
         --genomeDir "$stage/star_index" --genomeFastaFiles "$SHARED/genome.fa" \
         --sjdbGTFfile "$stage/genes.gtf" --genomeSAindexNbases 7 \
         --outFileNamePrefix "$stage/" >"$WORK/star.log" 2>&1; then
      star_build_record > "$stage/star_index/BUILD.txt"
      unlock "$SHARED"
      moved=""
      if [ -e "$idx" ]; then chmod -R u+w "$idx" && mv "$idx" "$idx.bak" && moved=" (yours did not match; saved as star_index.bak)"; fi
      if [ ! -e "$idx" ] && mv "$stage/star_index" "$idx" && chmod -R a-w "$idx" && star_index_ok "$idx"; then
        added "$(shown @shared/star_index)  built, checked, installed (Chapter 16)$moved"
      else
        bad "$(shown @shared/star_index): could not install the new index"
      fi
      relock
    else
      bad "the STAR index could not be built; the last lines:"
      tail -n 4 "$WORK/star.log" | sed 's/^/    /'
    fi
    rm -rf "$stage"
  fi
fi

# --- Results the next chapters read ------------------------------------------------

run_step() {   # description, command...
  local what=$1; shift
  if "$@" >"$WORK/run.log" 2>&1; then added "$what"
  else
    bad "$what failed; the last lines:"
    tail -n 6 "$WORK/run.log" | sed 's/^/    /'
  fi
}
if [ "$n_bad" -eq 0 ]; then
  if [ "$STATE" -ge 9 ]; then
    if [ -f results/read_counts.tsv ] && [ -f results/gtf_feature_counts.tsv ]; then
      ok "results/read_counts.tsv, results/gtf_feature_counts.tsv"
    else
      run_step "results/ made by running src/run_all.sh" "$PIXI" run bash src/run_all.sh
    fi
    # Chapter 16's alignment (src/run_all.sh runs it too, from Chapter 16 on):
    # ready only when the BAM, its index, and flagstat are all there, the BAM
    # passes quickcheck, a full read gives exactly the saved flagstat, and the
    # index (as samtools finds it) answers a known region with the book's count.
    if [ "$STATE" -ge 17 ] && [ "$n_bad" -eq 0 ]; then
      bam=results/align/SRR6357070.sorted.bam fs=results/align/SRR6357070.flagstat.txt
      if [ -f "$bam" ] && [ -f "$bam.bai" ] && [ -f "$fs" ] &&
         "$PIXI" run samtools quickcheck "$bam" >/dev/null 2>&1 &&
         [ "$("$PIXI" run samtools flagstat "$bam" 2>/dev/null)" = "$(cat "$fs")" ] &&
         [ "$("$PIXI" run samtools view -c "$bam" I:164000-165000 2>/dev/null)" = 13267 ]; then
        ok "results/align/SRR6357070.sorted.bam, .bai, flagstat (full read and region check passed)"
      else
        echo "    Aligning SRR6357070 with src/08_align.sh; about a minute."
        run_step "results/align/ made by running src/08_align.sh" "$PIXI" run bash src/08_align.sh
      fi
    fi
  elif [ "$STATE" -ge 4 ]; then
    if [ -f results/read_counts.tsv ]; then ok "results/read_counts.tsv"
    else run_step "results/read_counts.tsv made by running src/01_count_reads.sh" "$PIXI" run bash src/01_count_reads.sh
    fi
  fi
fi

# --- git (from Chapter 9 on) -----------------------------------------------------------

git_usable() {
  have git || return 1
  # macOS: /usr/bin/git is a stub that opens an install dialog without the
  # Command Line Tools.
  if [ "$(uname)" = Darwin ] && [ "$(command -v git)" = /usr/bin/git ]; then
    xcode-select -p >/dev/null 2>&1 || return 1
  fi
  return 0
}
# The first commit: the book's project files only (-- paths), so anything
# else the reader has staged stays staged. Made when the repository has no
# commit yet: right after git init, or on a later run once git has a name
# and email (a repository made before they were set).
first_commit() {
  if [ -n "$(git config user.name)" ] && [ -n "$(git config user.email)" ]; then
    files=".gitignore src README.md NOTEBOOK.md pixi.toml pixi.lock"
    [ "$STATE" -ge 11 ] && files="$files jobs"
    [ "$STATE" -ge 13 ] && files="$files reports _quarto.yml"
    [ "$STATE" -ge 14 ] && files="$files .vscode"
    # shellcheck disable=SC2086
    git add -- $files && git commit -q -m "Catch-up to Chapter $N" -- $files &&
      added "first commit, \"Catch-up to Chapter $N\" ($(git rev-parse --short HEAD))"
  else
    note "git has no name and email yet, so nothing is committed: Chapter 8 sets them"
    told_identity=1
  fi
}
if [ "$STATE" -ge 9 ]; then
  if ! git_usable; then
    note "git not found: Chapter 8 installs and sets it up; the project is not a repository yet"
  elif [ -d .git ]; then
    ok "git repository"
    git rev-parse -q --verify HEAD >/dev/null || first_commit
  else
    git init -q && git symbolic-ref HEAD refs/heads/main && added "git repository (git init)"
    first_commit
  fi
fi

# --- Checks that point to a chapter --------------------------------------------------------

if [ "$(uname)" = Darwin ]; then
  bv=$(bash -c 'echo ${BASH_VERSINFO[0]}' 2>/dev/null)
  if [ "${bv:-3}" -lt 4 ] || ! sed --version >/dev/null 2>&1; then
    note "macOS without a current bash or the GNU tools first on PATH: Chapter 1 sets them up"
  fi
fi
if [ -n "${CONDA_PREFIX:-}" ]; then
  note "a conda environment is active ($CONDA_PREFIX); it can shadow the book's tools (Chapter 7). Run 'conda deactivate' first"
fi
told_identity=${told_identity:-0}
if [ "$STATE" -ge 9 ] && [ "$told_identity" = 0 ] && git_usable && { [ -z "$(git config --global user.name)" ] || [ -z "$(git config --global user.email)" ]; }; then
  note "git name or email not set: Chapter 8 sets them"
fi
if [ "$IS_CLUSTER" = 0 ] && [ "$STATE" -ge 9 ]; then
  if [ ! -f "$HOME/.ssh/config" ] || ! grep -qiE '^[[:space:]]*Host[[:space:]]' "$HOME/.ssh/config"; then
    note "no SSH alias in ~/.ssh/config: needed to reach the cluster; Chapter 2, \"Just enough SSH\""
  fi
  rv=$(rsync --version 2>/dev/null | head -n 1 | awk '{print $3}')
  case "$rv" in
    [3-9].*) : ;;
    *) note "rsync ${rv:-not found}: Chapter 9 uses rsync 3 or newer (its setup installs it)" ;;
  esac
  have tmux || note "tmux not found: Chapter 9's setup installs it"
fi
if [ "$STATE" -ge 11 ] && [ -d jobs ] && grep -q -- '--account=<project>' jobs/*.sbatch 2>/dev/null; then
  note "jobs/*.sbatch have '#SBATCH --account=<project>': put in your account, or delete that line on Nova (Chapter 10)"
fi
case "$N" in
  9)  [ "$IS_CLUSTER" = 1 ] && note "Chapter 9 starts on the laptop: run this there too" ;;
  10) [ "$IS_CLUSTER" = 0 ] && note "Chapter 10 runs on the cluster: run this script there too (with --dir the first time)" ;;
esac

finish
