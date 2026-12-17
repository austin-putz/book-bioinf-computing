#!/usr/bin/env bash
# Chapter 20's download job and its shared-reference install, when things go
# wrong. Takes both from the chapter, and runs them with fake tools: no
# internet, no pixi, no SLURM. Run from the book folder (make check does):
#   bash tests/ch20-job.sh
# The real downloads are checked by scripts/ch20_values.py.
# Code: MIT (LICENSE-CODE).
set -euo pipefail
export LC_ALL=C   # English messages
qmd=$PWD/chapters/20-reference-data.qmd
dir=$(mktemp -d "${TMPDIR:-/tmp}/ch20-job_XXXXXX")
trap 'chmod -R u+w "$dir"; rm -rf "$dir"' EXIT
cd "$dir"
mkdir -p bin tmp ch20/jobs
export TMPDIR=$dir/tmp PATH=$dir/bin:$PATH

# box TITLE: the lines of the box with this filename
box() { awk -v t="filename=\"$1\"" '/^```$/ { on = 0 } on; /^```\{/ && index($0, t) { on = 1 }' "$qmd"; }
job=ch20/jobs/fetch_runs.sbatch
ena=ch20/jobs/fetch_runs_ena.sbatch
box "$job" > "$job"
{ sed -n '1,/^# 3\. /p' "$job" | sed '$d; s/^route=.*/route=ENA/'
  box "$ena (step 3)"; echo; sed -n '/^# 4\. /,$p' "$job"; } > "$ena"

# Fake tools: a run of two pairs. FAIL names the one that goes wrong
cat > bin/pixi <<'EOF'
#!/usr/bin/env bash
[ "$2" = -e ] && shift 2
shift
fq() { printf '@%s\nA\n+\nI\n' "$@"; }
case "$1 ${2:-}" in
  "prefetch --version") echo "prefetch : 0.0" ;;
  "prefetch "*) mkdir -p "$3/$4"; echo x > "$3/$4/$4.sra" ;;
  "vdb-validate "*) [ "${FAIL:-}" != validate ] ;;
  "fasterq-dump "*)
    run=$(basename "$8")
    fq a b > "$7/${run}_1.fastq"
    if [ "${FAIL:-}" = order ]; then fq b a; else fq a b; fi > "$7/${run}_2.fastq"
    if [ "${FAIL:-}" = unpaired ]; then fq c > "$7/$run.fastq"; fi ;;
  "seqkit stats") printf 'file\tformat\ttype\tnum_seqs\nx\tx\tx\t%s\n' "$(($(gzip -dc "$4" | wc -l) / 4))" ;;
  "seqkit seq")
    if [ "${FAIL:-}" = ids ]; then echo "seqkit: failed" >&2; exit 1; fi
    gzip -dc "$5" | awk 'NR % 4 == 1 { print substr($1, 2) }' ;;
esac
EOF
cat > bin/curl <<'EOF'
#!/usr/bin/env bash
if [ "$1" = --version ]; then echo "curl 0.0"; exit; fi
while [ "$1" != -o ]; do shift; done
cp "$REAL_FQ" "$2"
EOF
chmod +x bin/pixi bin/curl
printf '@a\nA\n+\nI\n@b\nA\n+\nI\n' | gzip -n > real.fq.gz
export REAL_FQ=$dir/real.fq.gz
good=$(md5sum < real.fq.gz | cut -d ' ' -f 1)

bad=0
# expect STATUS PATTERN WHAT COMMAND...: check exit status and output
expect() {
  local want=$1 pattern=$2 what=$3 got=0; shift 3
  "$@" > out.txt 2>&1 || got=$?
  if [ "$got" = "$want" ] && grep -q -- "$pattern" out.txt; then echo "ok    $what"
  else echo "FAIL  $what: exit $got, wanted $want and '$pattern'"; cat out.txt; bad=1; fi
}
sheet() {  # sheet PAIRS [URLS [MD5S [SIZES]]]: one run, SRR1
  printf 'run_accession\tlibrary_layout\tread_count\tfastq_ftp\tfastq_md5\tfastq_bytes\n'
  printf 'SRR1\tPAIRED\t%s\t%s\t%s\t%s\n' "$1" "${2:-h/SRR1_1.fastq.gz;h/SRR1_2.fastq.gz}" \
    "${3:-$good;$good}" "${4:-9;9}"
} > ch20/runs.tsv
export SLURM_ARRAY_TASK_ID=1

sheet 2;                     expect 0 "sheet OK: 1 runs" "a good sheet" bash $job --dry-run
sheet 2 "" ";";              expect 1 "no MD5 for file 1" "empty MD5s" bash $job --dry-run
sheet 2 "" "$good;";         expect 1 "no MD5 for file 2" "one MD5 missing" bash $job --dry-run
sheet 2 "" "" ";";           expect 1 "no size for file 1" "empty sizes" bash $job --dry-run
sheet 2 "h/SRR1_2.fastq.gz;h/SRR1_1.fastq.gz"
                             expect 1 "file 1 is" "files in the wrong order" bash $job --dry-run
sheet 2 "h/SRR1.fastq.gz;h/SRR1_1.fastq.gz;h/SRR1_2.fastq.gz"
                             expect 1 "does not have two files" "a third file" bash $job --dry-run
sheet 0;                     expect 1 "no read count" "a count of 0" bash $job --dry-run
sheet 2
for f in "ids:seqkit: failed" "order:2 out of step" "unpaired:have no mate" "validate:task 1"; do
  expect 1 "${f#*:}" "the job stops: ${f%%:*}" env FAIL="${f%%:*}" bash $job
  if [ -n "$(ls -A ch20/runs 2> /dev/null)" ]; then echo "FAIL  ${f%%:*} left files"; bad=1; fi
done
expect 0 "checks passed (Normalized)" "a good run" bash $job
expect 0 "is already done" "the same task again" bash $job
expect 1 "another route or count" "the other route, same folder" bash $ena
sheet 3;                     expect 1 "another route or count" "a changed count" bash $job
sheet 2
mv ch20/runs/SRR1/SRR1_2.fastq.gz kept; expect 1 "changed files" "a lost file" bash $job
echo x > ch20/runs/SRR1/SRR1_2.fastq.gz; expect 1 "changed files" "a changed file" bash $job
mv ch20/runs ch20/runs_sra
expect 0 "checks passed (FASTQ from ENA)" "the other route, after moving" bash $ena
rm -r ch20/runs
sheet 2 "" "$good;${good//[0-9]/0}"; expect 1 "SRR1_2.fastq.gz" "ENA: a wrong MD5" bash $ena
if [ -n "$(ls -A tmp)" ]; then echo "FAIL  scratch folders left behind"; bad=1; fi

# The shared reference: the install commands, without prompts
box "Terminal (laptop, writes the shared references)" | sed -n 's/^[$>] //p' > install.sh
grep -q 'mv -T' install.sh || { echo "FAIL  no install box"; bad=1; }
export HOME=$dir fa=a.fa.gz gtf=a.gtf.gz
refs=$HOME/bioinf-computing-shared/references
new=$refs/yeast_R64-1-1_ensembl116
mkdir -p "$refs" ch20/stage
(cd ch20/stage; touch README.md CHECKSUMS.fasta CHECKSUMS.gtf; echo a > $fa
 md5sum CHECKSUMS.fasta CHECKSUMS.gtf $fa $gtf > checksums.md5 2> /dev/null || true)
expect 1 "a.gtf.gz" "install: a file is missing" bash install.sh
if [ -e "$new" ]; then echo "FAIL  an incomplete reference was installed"; bad=1; fi
echo b > ch20/stage/$gtf; (cd ch20/stage; md5sum CHECKSUMS.* $fa $gtf > checksums.md5)
echo c > ch20/stage/$gtf; expect 1 "FAILED" "install: a file has changed" bash install.sh
if [ -e "$new" ]; then echo "FAIL  a changed reference was installed"; bad=1; fi
echo b > ch20/stage/$gtf; expect 0 "a.gtf.gz: OK" "install: all there" bash install.sh
echo "echo status \$?" >> install.sh
expect 0 "^status 1" "install: there already" bash install.sh
if [ "$(ls "$refs")" != yeast_R64-1-1_ensembl116 ] || [ "$(ls "$new" | wc -l)" != 6 ]; then
  echo "FAIL  installed folder is not as expected"; ls -R "$refs"; bad=1
fi
exit $bad
