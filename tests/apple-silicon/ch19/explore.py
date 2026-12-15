import duckdb
# connect(): open the file; read_only=True lets other programs read it
con = duckdb.connect("ch19/yeast.duckdb", read_only=True)
# .sql(): run SQL; .df(): the result as a pandas DataFrame
con.sql("""
    SELECT r.gene_id, g.gene_name, r.padj
    FROM results AS r JOIN genes AS g ON r.gene_id = g.gene_id
    WHERE r.padj < 0.05 ORDER BY r.padj""").df()
# execute() with a list: the value goes where the ? is
con.execute("SELECT gene_name FROM genes WHERE gene_id = ?",
            ["YAL038W"]).fetchall()
con.close()
import pandas as pd
counts_df = pd.read_csv("data/counts/gene_counts.tsv", sep="\t")
# duckdb.sql() finds the DataFrame by its name, counts_df
duckdb.sql("SELECT count(*) AS zero_genes FROM counts_df WHERE WT_REP1 = 0").df()
