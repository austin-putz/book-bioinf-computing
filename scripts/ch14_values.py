#!/usr/bin/env python3
# ch14_values.py --------------------------------------------------------------
# Rebuilds every value Chapter 14 (Tabular data) shows: the shell outputs,
# the Python tab of every tabset, and the two supplied scripts
# (src/06_run_table.R and .py) in each input state, with their breakages.
# scripts/ch14_values.R prints the R tab; this script runs it at the end.
#
#   pixi run --manifest-path setup/pixi.toml python scripts/ch14_values.py [workdir]
#
# Run from the book repo. In [workdir] (default: a new temporary folder) it
# builds a stand-in home with ~/bioinf-computing in the four-run state:
# Chapter 10's eight FASTQ files and metadata (pinned test data and the
# setup snapshots), Chapter 12's tables, Chapter 5's practice/share (by
# setup/practice/share.sh), results/read_counts.tsv from seqkit, and the
# supplied scripts from setup/snapshots/ch14/. Then
#
#   1. runs the chapter's shell blocks (practice files, cat -A, cut);
#   2. prints the Python values of sections 1-9;
#   3. runs both supplied scripts in the four-run, one-run, and mixed
#      states (MD5 of each output), the mixed-state recovery with
#      Chapter 8's and Chapter 10's src/01_count_reads.sh, and every
#      breakage set (exit status, message, scratch output unchanged);
#   4. runs scripts/ch14_values.R for the R values.
#
# Needs the book environment (setup/pixi.toml): Python, pandas, R with
# readr/dplyr/tidyr, seqkit, GNU sed. Run 2026-12-10 on osx-64: Python
# 3.12.16, pandas 3.1.2, R 4.4.3, readr 2.2.0, dplyr 1.2.1, tidyr 1.3.2.
#
# Inputs and checksums: data/README.md. Code: MIT (LICENSE-CODE).

import hashlib
import os
import shutil
import subprocess
import sys
import tempfile
import urllib.request
from pathlib import Path

BASE = "https://raw.githubusercontent.com/nf-core/test-datasets/9dd6d014f560e182047992834a8d267214fbccd1"
RUNS = ["SRR6357070", "SRR6357071", "SRR6357072", "SRR6357076"]
BOOK = Path(__file__).resolve().parent.parent
SNAP = BOOK / "setup" / "snapshots"
SHOWN = "/home/you/bioinf-computing"


def heading(text):
    print(f"\n=== {text}", flush=True)


def md5(path):
    return hashlib.md5(Path(path).read_bytes()).hexdigest()


def sh(cmd, cwd, show=True, env=None):
    """Run bash code in a folder; print its output and exit status."""
    p = subprocess.run(cmd, shell=True, cwd=cwd, capture_output=True, text=True,
                       errors="backslashreplace", executable="/bin/bash", env=env)
    if show:
        print((p.stdout + p.stderr).replace(str(cwd), SHOWN), end="")
        print(f"[exit status {p.returncode}]")
    return p


def build(work):
    heading("a four-run project")
    home = work / "home"
    proj = home / "bioinf-computing"
    for d in ("data/raw", "data/meta", "data/counts", "results", "src", "ch14"):
        (proj / d).mkdir(parents=True, exist_ok=True)
    for run in RUNS:
        for m in "12":
            dest = proj / f"data/raw/{run}_{m}.fastq.gz"
            if not dest.exists():
                urllib.request.urlretrieve(f"{BASE}/testdata/GSE110004/{run}_{m}.fastq.gz", dest)
    urllib.request.urlretrieve(f"{BASE}/samplesheet/v3.10/samplesheet_test.csv",
                               proj / "data/meta/samplesheet_upstream.csv")
    shutil.copy(SNAP / "ch10/data/raw/checksums.md5", proj / "data/raw/checksums.md5")
    print(sh("md5sum -c checksums.md5 | grep -c OK", proj / "data/raw", show=False).stdout, end="")
    for f in ("reads.tsv", "samples.tsv"):
        shutil.copy(SNAP / "ch10/data/meta" / f, proj / "data/meta" / f)
    for f in ("gene_counts.tsv", "deseq2_results.tsv"):
        shutil.copy(SNAP / "ch12/data/counts" / f, proj / "data/counts" / f)
    shutil.copy(SNAP / "ch12/data/meta/count_samples.tsv", proj / "data/meta/count_samples.tsv")
    shutil.copy(SNAP / "ch10/src/01_count_reads.sh", proj / "src/01_count_reads.sh")
    for ext in ("R", "py"):
        shutil.copy(SNAP / f"ch14/src/06_run_table.{ext}", proj / f"src/06_run_table.{ext}")
    (proj / "pixi.toml").touch()   # src/01_count_reads.sh checks it is in the project folder
    sh("seqkit stats --quiet -T data/raw/*.fastq.gz > results/read_counts.tsv", proj, show=False)
    print(sh("wc -l < results/read_counts.tsv", proj, show=False).stdout, end="")
    env = dict(os.environ, HOME=str(home))
    sh(f"bash {BOOK}/setup/practice/share.sh > /dev/null", proj, show=False, env=env)
    print("practice/share:", sorted(p.name for p in (proj / "practice/share/meta").iterdir()))
    return proj


def shell_blocks(proj):
    heading("section 1: three tables, byte by byte")
    sh("head -n 1 data/meta/samples.tsv | cat -A\n"
       "head -n 1 data/meta/samplesheet_upstream.csv | cat -A\n"
       "head -n 1 practice/share/meta/samples_from_excel.csv | cat -A", proj)
    heading("section 2: quoted.csv")
    sh(r"""printf '\xef\xbb\xbfsample,description,reads\r\nWT_REP1,"wild type, rep 1",12\r\nWT_REP2 ,wild type rep 2,9\r\n' > ch14/quoted.csv
cat -A ch14/quoted.csv
cut -d, -f3 ch14/quoted.csv | cat -A
cut -d, -f1 ch14/quoted.csv | head -n 1 | cat -A
printf 'x\t\t7\n' | awk -F '\t' '{print NF, "[" $2 "]"}'
printf 'x\t\t7\n' | awk '{print NF, "[" $2 "]"}'
printf 'x\t\t7\n' | (IFS=$'\t' read -r a b c; echo "[$a][$b][$c]")
printf 'x\t\t7\n' | cut -f2 | cat -A
od -c ch14/quoted.csv | head -3""", proj)
    heading("section 4: ids.csv, counts_lt5.csv, the conflicting copy")
    sh(r"""printf '%s\n' 'id,WT-REP1' '00123,10' '00456,' '00789,30' '00456 ,n/a' 'NA,12' ',7' > ch14/ids.csv
printf '%s\n' 'id,WT-REP1' '00123,10' '00456,<5' '00789,30' > ch14/counts_lt5.csv
sed '6s/30$/31/' practice/share/meta/samples.tsv > ch14/samples_conflict.tsv
cat -A ch14/ids.csv
diff practice/share/meta/samples.tsv ch14/samples_conflict.tsv""", proj)
    heading("section 6: the toy tables")
    sh(r"""printf '%s\t%s\n' run sample run1 WT_REP1 run2 WT_rep2 run3 KO_REP1 run4 KO_REP2 > ch14/runs.tsv
printf '%s\t%s\n' sample condition WT_REP1 wild_type WT_REP1 wild_type WT_REP2 wild_type \
  KO_REP1 knockout KO_REP2 knockout > ch14/conditions.tsv
sed 's/^run1\tWT_REP1$/run1\tWT_REP1 /' ch14/runs.tsv > ch14/runs_space.tsv
cat -A ch14/runs_space.tsv""", proj)
    heading("exercise 4: samples_messy.csv")
    sh(r"""printf '%s\r\n' 'sample,run,condition,reads' 'S1,SRR01,control,120' 'S2 ,SRR02,control,98' \
  's3,SRR03,treated,<5' 'S4,SRR04,treated,77' 'S4,SRR04,treated,77' 'S5,SRR05,treated,64' \
  'S5,SRR05,control,64' > ch14/samples_messy.csv
cat -A ch14/samples_messy.csv""", proj)


def py_values(proj):
    import pandas as pd

    os.chdir(proj)

    def err(f):
        try:
            print(f())
        except Exception as e:
            print(f"{type(e).__name__}: {e}")

    heading("python section 1")
    samples = pd.read_csv("data/meta/samples.tsv", sep="\t")
    print(samples.shape)
    print(samples.dtypes)

    heading("python section 2")
    quoted = pd.read_csv("ch14/quoted.csv")
    print(quoted)
    print(quoted.dtypes)
    print(list(quoted.columns), quoted["sample"].tolist())
    excel = pd.read_csv("practice/share/meta/samples_from_excel.csv")
    print(excel["reads"].sum(), excel["reads"].dtype)

    heading("python section 4: defaults")
    ids = pd.read_csv("ch14/ids.csv")
    print(ids)
    print(ids.dtypes)
    heading("python section 4: a schema")
    ids = pd.read_csv("ch14/ids.csv", dtype={"id": "str", "WT-REP1": "Int64"},
                      keep_default_na=False, na_values=["", "n/a"])
    print(ids)
    print(ids.dtypes)
    print(ids["id"].tolist())
    heading("python section 4: <5")
    err(lambda: pd.read_csv("ch14/counts_lt5.csv", dtype={"id": "str", "WT-REP1": "Int64"}))
    lt5 = pd.read_csv("ch14/counts_lt5.csv", dtype=str, keep_default_na=False, na_values=[""])
    col = lt5["WT-REP1"]
    coerced = pd.to_numeric(col, errors="coerce")
    print(lt5.loc[coerced.isna() & col.notna()])
    print((coerced.isna() & col.notna()).sum())
    # the same check on ids.csv: the blank is already missing, n/a is new
    t = pd.read_csv("ch14/ids.csv", dtype=str, keep_default_na=False, na_values=[""])
    c2 = pd.to_numeric(t["WT-REP1"], errors="coerce")
    print("ids.csv new missing:", (c2.isna() & t["WT-REP1"].notna()).sum(), "all missing:", c2.isna().sum())
    heading("python section 4: key checks")
    s = ids["id"]
    print(s.duplicated().sum())
    print(s.isna().sum())
    print(s[s.notna() & (s != s.str.strip())].tolist())
    print(s.str.strip().duplicated().sum())
    heading("python section 4: practice/share")
    share = pd.read_csv("practice/share/meta/samples.tsv", sep="\t")
    print(share.duplicated().sum(), len(share.drop_duplicates()))
    conflict = pd.read_csv("ch14/samples_conflict.tsv", sep="\t")
    print(conflict.duplicated().sum())
    print(conflict[conflict["sample"].duplicated(keep=False)])
    print([f for f in share["run_folder"] if not Path("practice/share", f).exists()])

    heading("python section 5: wide and long")
    counts = pd.read_csv("data/counts/gene_counts.tsv", sep="\t")
    print(counts.shape)
    long = counts.melt(id_vars="gene_id", var_name="sample", value_name="count")
    print(long.shape)
    print(long.head(3))
    wide = long.pivot(index="gene_id", columns="sample", values="count")
    back = counts.set_index("gene_id")
    print(wide.loc[back.index, back.columns].equals(back))
    heading("python section 5: count_samples")
    cs = pd.read_csv("data/meta/count_samples.tsv", sep="\t")
    pairs = (cs.assign(runs=cs["runs"].str.split(","), geo_samples=cs["geo_samples"].str.split(","))
               .explode(["runs", "geo_samples"]))
    print(len(cs), len(pairs))
    print(pairs[["sample", "runs", "geo_samples"]])
    heading("python section 5: read counts per run")
    rc = pd.read_csv("results/read_counts.tsv", sep="\t")
    rc[["run", "mate"]] = rc["file"].str.extract(r"(SRR\d+)_([12])\.fastq\.gz$")
    per_run = rc.pivot(index="run", columns="mate", values="num_seqs").add_prefix("reads_").reset_index()
    print(per_run)
    per_run.columns.name = None
    print(per_run)
    err(lambda: pd.concat([rc, rc.iloc[[0]]]).pivot(index="run", columns="mate", values="num_seqs"))

    heading("python section 6a")
    runs = pd.read_csv("ch14/runs.tsv", sep="\t")
    conditions = pd.read_csv("ch14/conditions.tsv", sep="\t")
    print(runs.merge(conditions, on="sample", how="inner"))
    print(runs.merge(conditions, on="sample", how="left"))
    heading("python section 6b")
    check = runs.merge(conditions, on="sample", how="outer", indicator=True)
    print(check["_merge"].value_counts())
    print(check.loc[check["_merge"] != "both"])
    print(runs.merge(conditions, on="sample", how="left_anti"))
    print(conditions.merge(runs, on="sample", how="left_anti"))
    err(lambda: pd.DataFrame({"k": ["a", "z", "z"]}).merge(pd.DataFrame({"k": ["a"]}), on="k", validate="one_to_one"))
    print(pd.to_numeric(pd.Series(["2.7"])).tolist())
    s_f = pd.Series([10, None, 12.5])
    print(s_f.isna().sum(), (s_f.dropna() % 1 != 0).sum())
    runs_space = pd.read_csv("ch14/runs_space.tsv", sep="\t")
    check = runs_space.merge(conditions, on="sample", how="outer", indicator=True)
    print(check.loc[check["_merge"] == "left_only"])
    samples = pd.read_csv("data/meta/samples.tsv", sep="\t")
    cover = samples.merge(per_run, on="run", how="outer", indicator=True)
    print(cover["_merge"].value_counts())
    heading("python section 6c")
    reads = pd.read_csv("data/meta/reads.tsv", sep="\t")
    print(len(reads), len(samples))
    print(len(reads.merge(samples, on="sample")))
    by_run = reads.merge(samples, on="run")
    print(by_run.shape, list(by_run.columns))
    heading("python section 6d")
    err(lambda: reads.merge(samples, on="sample", validate="one_to_one"))
    one_count = per_run[per_run["run"] == "SRR6357070"]
    cover = samples.merge(one_count, on="run", how="left", validate="one_to_one", indicator=True)
    print(cover["_merge"].value_counts())
    check = reads.merge(samples, on=["run", "sample"], how="outer", validate="one_to_one", indicator=True)
    print(check["_merge"].value_counts()["both"], len(reads), len(samples))
    x = pd.DataFrame({"id": ["a", None], "v": [1, 2]})
    y = pd.DataFrame({"id": ["b", None], "w": [3, 4]})
    print(x.merge(y, on="id", validate="one_to_one"))
    heading("python section 6e")
    shuffled = cs.sample(frac=1, random_state=14)
    print(shuffled["sample"].tolist())
    labels = counts.columns.drop("gene_id")
    print(list(labels))
    print(set(labels) == set(shuffled["sample"]), labels.is_unique, shuffled["sample"].is_unique)
    aligned = shuffled.set_index("sample").loc[labels].reset_index()
    print(list(aligned["sample"]) == list(labels))
    err(lambda: shuffled.set_index("sample").loc[counts.columns])

    heading("python section 7")
    one_count = per_run[per_run["run"] == "SRR6357070"]
    joined = samples.merge(one_count, on="run", how="left")
    print(joined[["run", "sample", "reads_1", "reads_2"]])
    print(joined["reads_1"].dtype)
    res = pd.read_csv("data/counts/deseq2_results.tsv", sep="\t")
    na_genes = res.loc[res["padj"].isna(), "gene_id"]
    zero = counts.loc[counts.drop(columns="gene_id").sum(axis=1) == 0, "gene_id"]
    print(res["padj"].isna().sum(), na_genes.isin(zero).sum(), len(zero))
    s3 = pd.Series([10, None, 20])
    print(s3.mean(), s3.mean(skipna=False), s3.fillna(0).mean())
    print(joined[["run", "reads_1"]].to_csv(sep="\t", index=False))
    print(joined[["run", "reads_1"]].to_csv(sep="\t", index=False, na_rep="NA"))

    heading("python section 8")
    types = {"sample": "str", "run": "str", "geo_sample": "str", "condition": "str", "replicate": "int64"}
    samples = pd.read_csv("data/meta/samples.tsv", sep="\t", dtype=types,
                          keep_default_na=False, na_values=["NA"])
    samples.to_csv("ch14/samples.tsv.gz", sep="\t", index=False, na_rep="NA")
    print(sh("zcat < ch14/samples.tsv.gz | head -3; file ch14/samples.tsv.gz", proj, show=False).stdout, end="")
    back = pd.read_csv("ch14/samples.tsv.gz", sep="\t", dtype=types,
                       keep_default_na=False, na_values=["NA"])
    print(back.equals(samples))
    print(back.dtypes)

    heading("python exercises 2 and 3")
    sheet = pd.read_csv("data/meta/samplesheet_upstream.csv")
    sheet["run"] = sheet["fastq_1"].str.extract(r"(SRR\d+)_1\.fastq\.gz$", expand=False)
    ex2 = pairs.merge(sheet[["run"]], left_on="runs", right_on="run", validate="one_to_one")
    print(len(pairs), len(sheet), len(ex2))
    both = res.merge(counts, on="gene_id", validate="one_to_one")
    print(both.shape)
    print(runs.merge(conditions, on="sample")["run"].tolist())
    os.chdir(BOOK)


def scripts(proj):
    os.chdir(proj)
    R = "Rscript --vanilla src/06_run_table.R"
    P = "python src/06_run_table.py"
    heading("scripts: four-run state")
    for cmd in (R, P):
        sh(f"{cmd}; md5sum results/run_table.tsv", proj)
    sh("cat -A results/run_table.tsv", proj)
    heading("scripts: adapt it (one line at the end), on copies")
    sh("cp src/06_run_table.R ch14/adapt.R; echo 'print(count(out, condition))' >> ch14/adapt.R; "
       "Rscript --vanilla ch14/adapt.R", proj)
    sh("cp src/06_run_table.py ch14/adapt.py; echo 'print(out[\"condition\"].value_counts().to_string())' >> ch14/adapt.py; "
       "python ch14/adapt.py; command rm ch14/adapt.R ch14/adapt.py", proj)

    heading("scripts: mixed state (four-run metadata, two-row read_counts.tsv)")
    shutil.copy("results/read_counts.tsv", "results/read_counts_8.tsv")
    sh("head -3 results/read_counts_8.tsv > results/read_counts.tsv", proj, show=False)
    for cmd in (R, P):
        sh(cmd, proj)
    heading("recovery with Chapter 8's src/01_count_reads.sh")
    shutil.copy(SNAP / "ch08/src/01_count_reads.sh", "src/01_count_reads.sh")
    sh("bash src/01_count_reads.sh > /dev/null 2> err.txt; echo \"exit $?\"; tail -1 err.txt; "
       "wc -l < results/read_counts.tsv", proj)
    heading("recovery with Chapter 10's src/01_count_reads.sh")
    shutil.copy(SNAP / "ch10/src/01_count_reads.sh", "src/01_count_reads.sh")
    sh("bash src/01_count_reads.sh > /dev/null 2>&1; echo \"exit $?\"; wc -l < results/read_counts.tsv", proj)
    for cmd in (R, P):
        sh(f"{cmd}; md5sum results/run_table.tsv", proj)
    os.remove("results/read_counts_8.tsv")

    heading("scripts: one-run state")
    one = proj.parent / "one-run"
    for d in ("data/meta", "results", "src"):
        (one / d).mkdir(parents=True, exist_ok=True)
    os.symlink(proj / "data/raw", one / "data/raw")
    for f in ("reads.tsv", "samples.tsv"):
        shutil.copy(SNAP / "ch03/data/meta" / f, one / "data/meta" / f)
    sh(f"head -3 {proj}/results/read_counts.tsv > results/read_counts.tsv", one, show=False)
    for ext in ("R", "py"):
        shutil.copy(proj / f"src/06_run_table.{ext}", one / f"src/06_run_table.{ext}")
    for cmd in (R, P):
        sh(f"{cmd}; md5sum results/run_table.tsv", one)

    heading("breakages: the sets readers make (chapter block)")
    sh(r"""mkdir -p ch14/breaks/good && cd ch14/breaks
printf '%s\t%s\t%s\t%s\n' sample run fastq_1 fastq_2 \
  WT_REP1 SRR6357070 data/raw/SRR6357070_1.fastq.gz data/raw/SRR6357070_2.fastq.gz > good/reads.tsv
printf '%s\t%s\t%s\t%s\t%s\n' sample run geo_sample condition replicate \
  WT_REP1 SRR6357070 GSM2879618 wild_type 1 > good/samples.tsv
printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' file format type num_seqs sum_len min_len avg_len max_len \
  data/raw/SRR6357070_1.fastq.gz FASTQ DNA 50000 5050000 101 101.0 101 \
  data/raw/SRR6357070_2.fastq.gz FASTQ DNA 50000 5050000 101 101.0 101 > good/read_counts.tsv
for set in a_typo b_space c_dup; do mkdir -p "$set" && cp good/*.tsv "$set"/; done
sed -i 's/SRR6357070/SRR6357007/' a_typo/samples.tsv
sed -i 's/^WT_REP1\tSRR6357070\t/WT_REP1\tSRR6357070 \t/' b_space/reads.tsv
tail -n 1 c_dup/samples.tsv >> c_dup/samples.tsv
cd ../..
ls ch14/breaks
wc -l ch14/breaks/c_dup/samples.tsv""", proj)
    heading("breakages: the chapter block run a second time resets the sets")
    sh(r"""cd ch14/breaks
for set in a_typo b_space c_dup; do mkdir -p "$set" && cp good/*.tsv "$set"/; done
sed -i 's/SRR6357070/SRR6357007/' a_typo/samples.tsv
sed -i 's/^WT_REP1\tSRR6357070\t/WT_REP1\tSRR6357070 \t/' b_space/reads.tsv
tail -n 1 c_dup/samples.tsv >> c_dup/samples.tsv
cd ../..
ls ch14/breaks ch14/breaks/a_typo
wc -l ch14/breaks/c_dup/samples.tsv""", proj)
    heading("breakages: the catch-up test's extra sets")
    sh(r"""cd ch14/breaks
for set in d_mate e_count f_path g_ragged h_header i_empty j_quote k_big; do mkdir -p "$set" && cp good/*.tsv "$set"/; done
sed -i '/_2\.fastq\.gz/d' d_mate/read_counts.tsv
sed -i 's/\t50000\t5050000\t/\t-1\t5050000\t/' e_count/read_counts.tsv
sed -i 's#\tdata/raw/SRR6357070_2\.fastq\.gz$#\tdata/raw/SRR6357071_2.fastq.gz#' f_path/reads.tsv
sed -i '2s/\t101$//' g_ragged/read_counts.tsv
sed -i '1s/$/\treplicate/; 2s/$/\t2/' h_header/samples.tsv
sed -i '2,$d' i_empty/samples.tsv
sed -i '2s/^WT_REP1/"WT_REP1"/' j_quote/reads.tsv
sed -i '2s/\t1$/\t2147483648/' k_big/samples.tsv""", proj)
    for ext, cmd in (("R", "Rscript --vanilla"), ("py", "python")):
        for s in ("good", "a_typo", "b_space", "c_dup", "d_mate", "e_count", "f_path",
                  "g_ragged", "h_header", "i_empty", "j_quote", "k_big"):
            heading(f"break {s} ({ext})")
            sh(f"sed -e 's#\"data/meta/#\"ch14/breaks/{s}/#' "
               f"-e 's#\"results/read_counts.tsv\"#\"ch14/breaks/{s}/read_counts.tsv\"#' "
               f"-e 's#\"results/run_table.tsv\"#\"ch14/run_table_test.tsv\"#' "
               f"src/06_run_table.{ext} > ch14/run_table_break.{ext}", proj, show=False)
            before = md5("ch14/run_table_test.tsv") if Path("ch14/run_table_test.tsv").exists() else "none"
            sh(f"{cmd} ch14/run_table_break.{ext}", proj)
            print("output unchanged:", before == md5("ch14/run_table_test.tsv"), md5("ch14/run_table_test.tsv"))
        heading(f"break: output cannot be replaced ({ext})")
        os.makedirs("ch14/out_dir", exist_ok=True)
        sh(f"sed -e 's#\"data/meta/#\"ch14/breaks/good/#' "
           f"-e 's#\"results/read_counts.tsv\"#\"ch14/breaks/good/read_counts.tsv\"#' "
           f"-e 's#\"results/run_table.tsv\"#\"ch14/out_dir\"#' "
           f"src/06_run_table.{ext} > ch14/run_table_break.{ext}; "
           f"{cmd} ch14/run_table_break.{ext}; ls ch14 | grep -c '[.]tmp$'", proj)
        os.rmdir("ch14/out_dir")
    os.chdir(BOOK)


def main():
    work = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else Path(tempfile.mkdtemp(prefix="ch14_"))
    work.mkdir(parents=True, exist_ok=True)
    print("work folder:", work)
    proj = build(work)
    shell_blocks(proj)
    py_values(proj)
    scripts(proj)
    heading("R values (scripts/ch14_values.R)")
    sys.stdout.flush()
    subprocess.run(["Rscript", "--vanilla", str(BOOK / "scripts/ch14_values.R"), str(proj)], check=True)


if __name__ == "__main__":
    main()
