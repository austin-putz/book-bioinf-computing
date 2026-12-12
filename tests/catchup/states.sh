#!/usr/bin/env bash
# states.sh: the catch-up script on readers' existing states, not just
# clean installs (plan: "Separate state tests"). Each case runs in a fresh
# fake home under one temporary folder, sharing one pixi cache.
#   bash tests/catchup/states.sh        (from the book repository)
# Code: MIT (LICENSE-CODE).
set -uo pipefail
repo=$(cd "$(dirname "$0")/../.." && pwd)
setup="$repo/setup/bioinf-computing-setup.sh"
root=$(mktemp -d)
export PIXI_CACHE_DIR=${PIXI_CACHE_DIR:-$root/pixi-cache}
failures=0

new_home() { HOME="$root/$1"; export HOME; mkdir -p "$HOME"; B="$HOME/bioinf-computing"; echo "== $1"; }
run() { "$BASH" "$setup" "$@" > "$HOME/out.txt" 2>&1; echo $? > "$HOME/status"; }
fail() { echo "  FAIL: $*"; sed 's/^/    | /' "$HOME/out.txt"; failures=$((failures + 1)); }
ok() { echo "  ok: $*"; }
expect_status() {
  if [ "$(cat "$HOME/status")" = "$1" ]; then ok "exit status $1"; else fail "exit status $(cat "$HOME/status"), expected $1"; fi
}
expect_line() {
  if grep -qF -- "$1" "$HOME/out.txt"; then ok "line: $1"; else fail "no line: $1"; fi
}

new_home moved-reads   # Chapter 3 moved the reads out of ch01/
run 3; expect_status 0
mkdir -p "$B/data/raw" && mv "$B"/ch01/*.fastq.gz "$B/data/raw/"
run 3; expect_status 0; expect_line "(already moved to data/raw/SRR6357070_1.fastq.gz)"
run 4; expect_status 0
if ls "$B"/ch01/*.fastq.gz >/dev/null 2>&1; then fail "reads downloaded into ch01/ again"; else ok "ch01/ not refilled"; fi

new_home edited-script   # Chapter 8 to 9 with the reader's own edit
run 8; expect_status 0
echo "# my change" >> "$B/src/01_count_reads.sh"
run 9; expect_status 0; expect_line "! src/01_count_reads.sh differs from the book's copy (kept yours)"
if grep -q "# my change" "$B/src/01_count_reads.sh"; then ok "edited script kept"; else fail "edited script replaced"; fi

new_home older-version   # Chapter 3's script, untouched, brought up to Chapter 8's
run 4; expect_status 0
run 9; expect_status 0; expect_line "+ src/01_count_reads.sh (updated to the book's Chapter 8 version)"

new_home corrupt-and-partial   # a damaged file blocks; a leftover .part is retried
run 4; expect_status 0
chmod u+w "$B/data/raw" "$B/data/raw/SRR6357070_1.fastq.gz"
echo junk >> "$B/data/raw/SRR6357070_1.fastq.gz"
before=$(md5sum < "$B/data/raw/SRR6357070_1.fastq.gz")
run 4; expect_status 1; expect_line "✗ data/raw/SRR6357070_1.fastq.gz: checksum does not match the book's"
if [ "$(md5sum < "$B/data/raw/SRR6357070_1.fastq.gz")" = "$before" ]; then ok "damaged file left as it was"; else fail "damaged file changed"; fi
chmod u+w "$B/data/raw"; rm -f "$B/data/raw/SRR6357070_1.fastq.gz"
echo partial > "$B/data/raw/SRR6357070_1.fastq.gz.part"
run 4; expect_status 0; expect_line "+ data/raw/SRR6357070_1.fastq.gz  downloaded, checksum OK"
if [ ! -e "$B/data/raw/SRR6357070_1.fastq.gz.part" ]; then ok ".part gone after the retry"; else fail ".part left behind"; fi

new_home account-line   # Chapter 10's jobs with the account line deleted (Nova) or filled in (SCINet)
run 11; expect_status 0
grep -v -- '--account=' "$B/jobs/01_count_reads.sbatch" > "$HOME/j" && mv "$HOME/j" "$B/jobs/01_count_reads.sbatch"
awk '{ sub(/--account=<project>/, "--account=mylab") } 1' "$B/jobs/02_stats_array.sbatch" > "$HOME/j" && mv "$HOME/j" "$B/jobs/02_stats_array.sbatch"
echo "# my change" >> "$B/jobs/ch10_staging.sbatch"
run 11; expect_status 0
expect_line "✓ jobs/01_count_reads.sbatch (yours: only the --account line differs)"
expect_line "✓ jobs/02_stats_array.sbatch (yours: only the --account line differs)"
expect_line "! jobs/ch10_staging.sbatch differs from the book's copy (kept yours)"

new_home git-identity-later   # repository made before git had a name and email
run 9; expect_status 0; expect_line "git has no name and email yet, so nothing is committed"
if git -C "$B" rev-parse -q --verify HEAD >/dev/null; then fail "committed without a name"; else ok "no commit yet"; fi
git config --global user.name "Test Reader"; git config --global user.email "reader@example.org"
echo "mine" > "$B/ch09-notes.txt"; git -C "$B" add ch09-notes.txt 2>/dev/null || true
run 9; expect_status 0; expect_line "+ first commit, \"Catch-up to Chapter 9\""
if git -C "$B" ls-files --error-unmatch ch09-notes.txt >/dev/null 2>&1 && ! git -C "$B" show --name-only --format= HEAD | grep -qx ch09-notes.txt; then
  ok "the reader's staged file is still staged, not committed"; else fail "the reader's staged file was committed or unstaged"; fi
run 9; expect_status 0
if grep -q '^+ ' "$HOME/out.txt"; then fail "third run added something"; else ok "third run adds nothing"; fi

new_home old-gitignore   # a .gitignore from before the one-folder layout
mkdir -p "$B" && printf 'data/\nresults/\nlogs/\n.pixi/\n' > "$B/.gitignore"
run 9; expect_status 0; expect_line "! .gitignore lacks lines the book uses"; expect_line "    /practice/"
if grep -qx '/practice/' "$B/.gitignore"; then fail ".gitignore was edited"; else ok ".gitignore left alone"; fi

new_home cluster-link   # first cluster run with --dir; ~/.bashrc returns early
mkdir -p "$root/work-cluster-link"
printf 'case $- in\n  *i*) ;;\n    *) return;;\nesac\n' > "$HOME/.bashrc"
run 4 --cluster; expect_status 1; expect_line "✗ on a cluster the first run needs --dir"
run 4 --cluster --dir "$root/work-cluster-link"; expect_status 0
expect_line "+ ~/bioinf-computing (a link to"
run 4 --cluster; expect_status 0; expect_line "✓ ~/bioinf-computing (a link to"

new_home early-return   # the marked block lands below an early return
mkdir -p "$HOME/.pixi/bin"
pixi_bin=$(command -v pixi || find "$root" -path "*/.pixi/bin/pixi" -print -quit)
ln -s "$pixi_bin" "$HOME/.pixi/bin/pixi"
printf 'case $- in\n  *i*) ;;\n    *) return;;\nesac\n' > "$HOME/.bashrc"
PATH=$(printf '%s' "$PATH" | tr ':' '\n' | grep -v '\.pixi' | paste -sd: -) run 4
expect_status 0; expect_line "+ ~/.bashrc: export PATH=\"\$HOME/.pixi/bin:\$PATH\""
expect_line "○ ~/.bashrc returns early for non-interactive shells (line 3)"

new_home refusals   # a clone as the book folder; a dangling link
mkdir -p "$B" && printf 'project:\n  type: book\n' > "$B/_quarto.yml"
run 4; expect_status 1; expect_line "it is a clone of the book repository"
rm -rf "$B" && ln -s "$root/no-such-folder" "$B"
run 4; expect_status 1; expect_line "is a link to a folder that does not exist"

new_home indexed-reference   # Chapter 15's genome.fa, genome.fa.fai, checksums.md5 as one unit
S="$HOME/bioinf-computing-shared/references/yeast_R64-1-1_test"
run 16; expect_status 0; expect_line "genome.fa.fai  built, checked, installed (Chapter 15)"
run 16; expect_status 0
if grep -q '^+ ' "$HOME/out.txt"; then fail "second run added something"; else ok "second run adds nothing"; fi
chmod u+w "$S"; rm -f "$S/genome.fa.fai"; chmod a-w "$S"
run 16; expect_status 0; expect_line "genome.fa.fai  built, checked, installed (Chapter 15)"
chmod u+w "$S" "$S/genome.fa.fai"; printf 'I\t230218\t9\t60\t61\n' > "$S/genome.fa.fai"; chmod a-w "$S" "$S/genome.fa.fai"
run 16; expect_status 0; expect_line "genome.fa.fai  built, checked, installed (Chapter 15)"
if [ "$(md5sum < "$S/genome.fa.fai" | cut -c1-32)" = 2cd76d936cbfa386b14154506c2041b2 ] && (cd "$S" && md5sum -c --quiet checksums.md5); then
  ok "stale .fai replaced, md5sum -c passes"; else fail "stale .fai not replaced"; fi
chmod u+w "$S" "$S"/*; printf '>I\nACGT\n' > "$S/genome.fa"; rm -f "$S/genome.fa.fai"; chmod a-w "$S" "$S"/*
run 16; expect_status 1; expect_line "✗ ~/bioinf-computing-shared/references/yeast_R64-1-1_test/genome.fa differs from the book's (MD5 e050100d0a9a7d06a8accf8424ad0d98); kept yours, not indexed"
expect_line "Blocked: fix the ✗ lines above"
if [ "$(cat "$S/genome.fa")" = "$(printf '>I\nACGT')" ] && [ ! -e "$S/genome.fa.fai" ]; then ok "the reader's genome.fa kept, nothing indexed"; else fail "the reader's genome.fa changed"; fi

new_home post-link-repair   # installed before the setting: GenomeInfoDbData missing
run 15; expect_status 0
rm -f "$B/.pixi/config.toml"; chmod -R u+w "$B/.pixi/envs/default/lib/R/library/GenomeInfoDbData"
rm -rf "$B/.pixi/envs/default/lib/R/library/GenomeInfoDbData"
run 15; expect_status 0
expect_line "+ pixi setting run-post-link-scripts = insecure (this project only; Chapter 15 explains it)"
expect_line "+ GenomeInfoDbData installed (pixi reinstall bioconductor-genomeinfodbdata; Biostrings needs it)"
pixi_bin=$(command -v pixi || echo "$HOME/.pixi/bin/pixi")
if (cd "$B" && "$pixi_bin" run Rscript -e 'suppressPackageStartupMessages(library(Biostrings))' >/dev/null 2>&1); then
  ok "Biostrings loads"; else fail "Biostrings does not load"; fi

new_home alignment   # Chapter 16's STAR index and BAM: kept when ready, rebuilt when not
S="$HOME/bioinf-computing-shared/references/yeast_R64-1-1_test"
run 17; expect_status 0
# The pixi the script uses: CI has none on PATH, only the one the script installed
px=$(command -v pixi || echo "$HOME/.pixi/bin/pixi")
expect_line "star_index  built, checked, installed (Chapter 16)"
expect_line "+ results/ made by running src/run_all.sh"   # run_all.sh aligns from Chapter 16 on
expect_line "results/align/SRR6357070.sorted.bam, .bai, flagstat (full read and region check passed)"
run 17; expect_status 0
expect_line "BUILD.txt matches STAR 2.7.11b and the reference"
expect_line "results/align/SRR6357070.sorted.bam, .bai, flagstat (full read and region check passed)"
rm -f "$B/results/align/SRR6357070.sorted.bam.bai"   # a BAM without its index
run 17; expect_status 0; expect_line "+ results/align/ made by running src/08_align.sh"
cp "$B/results/align/SRR6357070.sorted.bam.bai" "$HOME/good.bai"
(cd "$B" && cp results/align/SRR6357070.sorted.bam x.bam && "$px" run samtools view --no-PG -O bam,level=1 -o y.bam x.bam &&
  "$px" run samtools index y.bam && mv y.bam.bai results/align/SRR6357070.sorted.bam.bai && rm -f x.bam y.bam) >/dev/null 2>&1
if cmp -s "$HOME/good.bai" "$B/results/align/SRR6357070.sorted.bam.bai"; then fail "could not make a wrong .bai"; fi
run 17; expect_status 0; expect_line "+ results/align/ made by running src/08_align.sh"   # a wrong, newer .bai
bam=$B/results/align/SRR6357070.sorted.bam
printf 'XXXXXXXX' | dd of="$bam" bs=1 seek=1800000 conv=notrunc 2>/dev/null   # damage inside; .bai and flagstat kept
run 17; expect_status 0; expect_line "+ results/align/ made by running src/08_align.sh"
head -c "$(( $(wc -c < "$bam") - 28 ))" "$bam" > "$bam.cut" && mv "$bam.cut" "$bam"   # the end-of-file block gone
run 17; expect_status 0; expect_line "+ results/align/ made by running src/08_align.sh"
(cd "$B" && "$px" run samtools view --no-PG -O bam,level=1 -o x.bam results/align/SRR6357070.sorted.bam >/dev/null 2>&1 &&
  "$px" run samtools index -c -o results/align/SRR6357070.sorted.bam.csi x.bam >/dev/null 2>&1 && rm -f x.bam)   # a wrong .csi, which samtools prefers
[ -e "$bam.csi" ] || fail "could not make a wrong .csi"
run 17; expect_status 0; expect_line "+ results/align/ made by running src/08_align.sh"
if [ ! -e "$bam.csi" ]; then ok "the wrong .csi removed"; else fail "the wrong .csi is still there"; fi
chmod -R u+w "$S/star_index"   # an incomplete index with a plausible BUILD.txt
rm -f "$S/star_index/SA"; sed -i '/genes.gtf.gz$/d; /^settings/d' "$S/star_index/BUILD.txt"; chmod -R a-w "$S/star_index"
run 17; expect_status 0; expect_line "(yours did not match; saved as star_index.bak)"
if [ -d "$S/star_index.bak" ] && [ -s "$S/star_index/SA" ]; then ok "incomplete index kept as .bak, new one built"; else fail "index not rebuilt"; fi
chmod u+w "$S" && chmod -R u+w "$S/star_index.bak" && rm -rf "$S/star_index.bak"; chmod a-w "$S"
chmod -R u+w "$S/star_index"; rm -f "$S/star_index/BUILD.txt"; chmod a-w "$S/star_index"   # an interrupted build
run 17; expect_status 0; expect_line "(yours did not match; saved as star_index.bak)"
if [ -d "$S/star_index.bak" ] && [ -f "$S/star_index/BUILD.txt" ]; then ok "old index kept as .bak, new one built"; else fail "index not rebuilt"; fi

# The environment pair (Chapter 12 is the first chapter that changes it).
# A copy of setup/ whose env-versions.tsv also lists a made-up older pair.
fake=$root/fake-repo
mkdir -p "$fake" && cp "$repo/_quarto.yml" "$fake/" && (cd "$repo" && tar cf - --exclude=.pixi setup) | (cd "$fake" && tar xf -)
printf '# an older book version\n' | cat - "$repo/setup/pixi.toml" > "$root/old.toml"
printf '# an older book version\n' | cat - "$repo/setup/pixi.lock" > "$root/old.lock"
printf 'test-older\t%s\t%s\n' "$(md5sum < "$root/old.toml" | cut -c1-32)" "$(md5sum < "$root/old.lock" | cut -c1-32)" >> "$fake/setup/env-versions.tsv"
run_fake() { "$BASH" "$fake/setup/bioinf-computing-setup.sh" "$@" > "$HOME/out.txt" 2>&1; echo $? > "$HOME/status"; }

new_home env-older-pair   # both files as an older book version: replaced, with backups
run 12; expect_status 0
cp "$root/old.toml" "$B/pixi.toml"; cp "$root/old.lock" "$B/pixi.lock"
run_fake 12; expect_status 0
expect_line "+ pixi.toml, pixi.lock updated to the book's (yours matched an older book version; saved as pixi.toml.bak, pixi.lock.bak)"
if cmp -s "$B/pixi.toml" "$repo/setup/pixi.toml" && cmp -s "$B/pixi.toml.bak" "$root/old.toml" && cmp -s "$B/pixi.lock.bak" "$root/old.lock"; then
  ok "book's pair in place, the old pair in .bak"; else fail "pair or backups wrong"; fi
run_fake 12; expect_status 0
if grep -q '^+ ' "$HOME/out.txt"; then fail "second run added something"; else ok "second run adds nothing"; fi

new_home env-edited-pair   # edited by the reader: kept
run 12; expect_status 0
printf '# my note\n' >> "$B/pixi.toml"
run_fake 12; expect_status 0; expect_line "! pixi.toml differs from the book's (kept yours)"
if grep -q '# my note' "$B/pixi.toml" && [ ! -e "$B/pixi.toml.bak" ]; then ok "edited pixi.toml kept, no backup"; else fail "edited pixi.toml replaced"; fi

new_home env-mixed-pair   # an older pixi.toml with the current pixi.lock: kept
run 12; expect_status 0
cp "$root/old.toml" "$B/pixi.toml"
run_fake 12; expect_line "! pixi.toml differs from the book's (kept yours)"
if cmp -s "$B/pixi.toml" "$root/old.toml" && [ ! -e "$B/pixi.toml.bak" ]; then ok "mixed pair kept"; else fail "mixed pair changed"; fi

chmod -R u+w "$root" 2>/dev/null; rm -rf "$root"
echo
if [ "$failures" -gt 0 ]; then echo "states.sh: $failures failure(s)"; exit 1; fi
echo "states.sh: all cases passed"
