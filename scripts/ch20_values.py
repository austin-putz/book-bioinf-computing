#!/usr/bin/env python3
"""ch20_values.py: run Chapter 20's boxes and compare what they print.

Reads chapters/20-reference-data.qmd, runs its bash, R, and Python boxes
in order in a book folder, and compares each command's output with the
output printed in the chapter. It stops with exit status 1, and a diff,
if anything differs. Nothing is typed twice: the chapter is the script.

    cd ~/bioinf-computing      # a throwaway copy: it writes ch20/ and
                               # installs the shared Ensembl reference
    python3 <book repo>/scripts/ch20_values.py

Make a throwaway folder with
    HOME=$(mktemp -d) bash setup/bioinf-computing-setup.sh 20
and keep that HOME while this runs. Needs the internet (Ensembl, UCSC,
NCBI, ENA). Live services change: a difference in an annotation date or a
release number means the chapter needs an update, not that this failed.
A command that fails counts as a difference too, even if it prints
nothing, except in the one box that shows a failed download on purpose.
The job's failure cases, with fake tools and no internet, are in
tests/ch20-job.sh.

The cluster's part is run here as ordinary bash: the sheet, the dry run,
and each task, with SLURM_ARRAY_TASK_ID set by hand. sbatch and the job
logs are skipped. Differences it allows: dates and times, tool progress,
curl's retry messages, the reader's home folder, and the order in which
tree lists files.

Run 2026-12-15 on osx-64 (Intel Mac). The job itself was run on Ceres
and Atlas the same day. Code: MIT (LICENSE-CODE).
"""
import difflib
import os
import re
import subprocess
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
QMD = REPO / "chapters" / "20-reference-data.qmd"
BOOK = Path.cwd()
HOME = os.environ["HOME"]
MARK = "@@ch20-end@@"
FAILED = "@@ch20-failed@@"
NOISE = re.compile(r"^curl: \((7|52|56)\)|New version of client|^Downloading|"
                   r"^Validating|Collecting genome")

if not (BOOK / "pixi.toml").exists() or (REPO == BOOK):
    sys.exit("run this in a (throwaway) book folder")
if (BOOK / "ch20").exists():
    sys.exit("ch20/ exists already: use a throwaway book folder")

variables = dict(re.findall(r'^([\w-]+): "(.*)"$',
                            (REPO / "_variables.yml").read_text(), re.M))
text = re.sub(r"\{\{< var ([\w-]+) >\}\}", lambda m: variables[m[1]],
              QMD.read_text())

# Every fenced box: (attributes, lines)
boxes = [(m[1], m[2].splitlines()) for m in
         re.finditer(r"^```\{(.*?)\}\n(.*?)^```$", text, re.M | re.S)]

# English messages. Ubuntu on WSL has only C.UTF-8, so take what is there
have = subprocess.run(["locale", "-a"], capture_output=True, text=True).stdout
english = re.search(r"^en_US\.utf-?8$", have, re.M | re.I)
env = dict(os.environ, LC_ALL="en_US.UTF-8" if english else "C.UTF-8")
shell = subprocess.Popen(["bash", "--noprofile", "--norc"], cwd=BOOK, env=env,
                         stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                         stderr=subprocess.STDOUT, text=True, bufsize=1)


checked = failed = 0

# Print a line for every command that fails, also inside a longer box
shell.stdin.write(f"trap 'echo \"{FAILED} $? $BASH_COMMAND\"' ERR\n")


def run(command):
    """Run one command in the one bash, and return its output lines."""
    shell.stdin.write(f"{command}\necho; echo '{MARK}'\n")
    shell.stdin.flush()
    out = []
    for line in shell.stdout:
        line = re.split(r"\r", line.rstrip("\n"))[-1]
        if line == MARK:
            break
        out.append(re.sub(r"\x1b\[[0-9;]*[A-Za-z]", "", line))
    else:
        sys.exit(f"bash ended during: {command}")
    if out and out[-1] == "":
        out.pop()          # the newline echo added
    for x in [x for x in out if x.startswith(FAILED)]:
        out.remove(x)
        if "exit status" not in command:      # the box that fails on purpose
            problem(f"exit status{x[len(FAILED):]}, in: {command}")
    return [x for x in out if not NOISE.search(x)]


def problem(what):
    global failed
    failed += 1
    print(f"FAILED: {what}", flush=True)


def same(lines):
    """Make lines comparable: home folder, dates, times, the
    no-break spaces of tree, trailing space."""
    out = []
    for x in lines:
        x = x.replace(HOME, "/home/you").replace("\xa0", " ").rstrip()
        x = re.sub(r"\d{4}-\d\d-\d\dT[\d:]+", "TIME", x)
        x = re.sub(r"^(SRR\d+\t.*\t)\d{4}-\d\d-\d\d$", r"\1DATE", x)
        x = re.sub(r" on \S+$", " on NODE", x)
        if x:
            out.append(x)
    return out


def compare(what, printed, got):
    global checked, failed
    printed, got = same(printed), same(got)
    checked += 1
    if "..." in printed:       # a trimmed box: every line shown must be there
        missing = [x for x in printed if x != "..." and x not in got]
        good, diff = not missing, missing
    else:
        good = printed == got
        diff = difflib.unified_diff(printed, got, "chapter", "now", lineterm="")
    if not good:
        failed += 1
        print(f"DIFFERS: {what}", *diff, sep="\n", flush=True)


def transcript(lines, first, more):
    """Split a transcript box into (command, printed lines)."""
    out = []
    for x in lines:
        if x.startswith(first) or x == first.strip():
            out.append([x[len(first):], []])
        elif x.startswith(more) and not out[-1][1]:
            out[-1][0] += "\n" + x[len(more):]
        else:
            out[-1][1].append(x)
    return out


def tasks(numbers):
    for n in numbers:
        out = run(f"TMPDIR=$PWD/ch20/tmp SLURM_ARRAY_TASK_ID={n} "
                  "bash ch20/jobs/fetch_runs.sbatch")
        if not re.search(r"checks passed|already done", out[-1]):
            sys.exit(f"task {n}:\n" + "\n".join(out))


def last_block(i):
    """The .console box printed for box i, if the next box is one."""
    return boxes[i + 1][1] if i + 1 < len(boxes) and boxes[i + 1][0] == ".console" else None


merges = 0
for i, (attrs, lines) in enumerate(boxes):
    name = re.search(r'filename="(.*?)"', attrs)
    name = name[1] if name else ""
    body = "\n".join(lines)
    if name.startswith("ch20/"):                     # a file the reader saves
        path = BOOK / name.split(" ")[0]
        if "(step 3)" in name:                       # the ENA version
            job = path.read_text()               # the copy made with sed
            start, end = job.index("# 3. "), job.index("# 4. ")
            body = job[:start] + body + "\n\n" + job[end:].rstrip("\n")
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(body + "\n")
        if "README" not in name:
            run("cd " + str(BOOK))
        print(f"== wrote {name}", flush=True)
    elif attrs.startswith((".r .transcript", ".python .transcript")):
        is_r = attrs.startswith(".r ")
        parts = transcript(lines, *(("> ", "+ ") if is_r else (">>> ", "... ")))
        script = BOOK / "ch20" / ("genes_box.R" if is_r else "genes_box.py")
        # A bare Python expression prints at the prompt, not in a script
        code = [c if is_r or not p or c.startswith("print") else f"print({c})"
                for c, p in parts]
        script.write_text("\n".join(code) + "\n")
        got = run(("pixi run Rscript --vanilla " if is_r else "pixi run python ")
                  + str(script.relative_to(BOOK)))
        compare(name, [x for _, p in parts for x in p], got)
    elif name.startswith("Terminal") and ".transcript" in attrs:
        if "provenance.tsv" in body:
            merges += 1
            tasks([1, 2, 3, 4] if merges == 1 else [5, 6])
        print(f"== {name}: {lines[0][:60]}", flush=True)
        for command, printed in transcript(lines, "$ ", "> "):
            if command.startswith("#") or re.search(r"sbatch --array|^grep -v -E 'prefetch", command):
                continue
            got = run(command)
            if command.startswith("pixi run tree"):
                # Same files in any order: WSL's C.UTF-8 puts capitals first
                printed, got = (sorted(re.sub(r"^[\s\xa0│├└─]+", "", x)
                                       for x in y) for y in (printed, got))
            compare(command, printed, got)
    elif name.startswith("Terminal") and "compute node" not in name:
        print(f"== {name}: {lines[0][:60]}", flush=True)
        got = run(body)
        if last_block(i) is not None:
            compare(body, last_block(i), got)

# The other route: it must refuse the toolkit's folder. Then, for one run,
# with that folder moved away; its MD5s are ENA's
out = run("TMPDIR=$PWD/ch20/tmp SLURM_ARRAY_TASK_ID=1 bash ch20/jobs/fetch_runs_ena.sbatch; echo exit status $?")
compare("ENA over the toolkit's run", ["ch20/runs/SRR3198407 has another route or count, or changed files: move it away first", "exit status 1"], out[-2:])
run("mv ch20/runs ch20/runs_sra")
out = run("TMPDIR=$PWD/ch20/tmp SLURM_ARRAY_TASK_ID=1 bash ch20/jobs/fetch_runs_ena.sbatch")
compare("the ENA version", ["SRR3198407: done, checks passed (FASTQ from ENA)"], out[-1:])
compare("ENA's MD5s in done.tsv", ["2605fe1276fe55142cbdba86e52360a0"],
        run("tail -n 1 ch20/runs/SRR3198407/done.tsv | cut -f 5"))
print(f"{checked} outputs compared, {failed} differ")
sys.exit(1 if failed else 0)
