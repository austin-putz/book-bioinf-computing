# ch19_values.py: the Python tab of Chapter 19 (duckdb, pandas), as the
# reader's ch19/explore.py, then exercise 4 (sqlite3) and the one-writer
# pitfall. Run by scripts/ch19_values.sh from the project folder.
# Code: MIT (LICENSE-CODE).
import shutil
import sqlite3
import subprocess
import sys

import duckdb
import pandas as pd

# %% Section 5
con = duckdb.connect("ch19/yeast.duckdb", read_only=True)
print(con.sql("""
    SELECT r.gene_id, g.gene_name, r.padj
    FROM results AS r JOIN genes AS g ON r.gene_id = g.gene_id
    WHERE r.padj < 0.05 ORDER BY r.padj""").df())
print(con.execute("SELECT gene_name FROM genes WHERE gene_id = ?",
                  ["YAL038W"]).fetchall())
counts_df = pd.read_csv("data/counts/gene_counts.tsv", sep="\t")
print(duckdb.sql("""
    SELECT count(*) AS zero_genes
    FROM counts_df WHERE WT_REP1 = 0""").df())

# %% Exercise 4: exercise 1's query, then the TxDb's SQLite file
two = con.sql("""
    SELECT g.gene_name, c.sample, c.count
    FROM results AS r
    JOIN genes  AS g ON r.gene_id = g.gene_id
    JOIN counts AS c ON r.gene_id = c.gene_id
    WHERE r.padj < 0.05 AND c.sample IN ('WT_REP1', 'WT_REP2')
    ORDER BY r.padj, c.sample""").df()
print(two)
assert two["count"].tolist() == [17585, 8031, 39591, 18656, 11347, 6991, 1557, 968]
con.close()
tx = sqlite3.connect("file:ch19/yeast_txdb.sqlite?mode=ro",
                     uri=True)
strands = tx.execute("""
    SELECT tx_strand, count(*) AS n
    FROM transcript GROUP BY tx_strand ORDER BY tx_strand""").fetchall()
print(strands)
assert strands == [("+", 63), ("-", 60)]
tx.close()

# %% Section 5, the pitfall: what a second program can do while this one
# has the file open
cli = shutil.which("duckdb")


def other(*options):
    p = subprocess.run([cli, *options, "ch19/yeast.duckdb", "-c", "SELECT 1;"],
                       capture_output=True, text=True)
    if p.returncode:
        print(p.stderr.strip(), file=sys.stderr)   # the path and PID differ
    return "works" if p.returncode == 0 else "lock error" if "Could not set lock" in p.stderr else "?"


seen = {}
for read_only in (False, True):
    with duckdb.connect("ch19/yeast.duckdb", read_only=read_only):
        for options in ((), ("-readonly",)):
            seen[read_only, options] = other(*options)
            print("read_only =", read_only, "here; duckdb", *options, "elsewhere:",
                  seen[read_only, options])
assert seen == {(False, ()): "lock error", (False, ("-readonly",)): "lock error",
                (True, ()): "lock error", (True, ("-readonly",)): "works"}
