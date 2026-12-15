# ch18_values.py: the Python tabs of Chapter 18 (pandas, pyarrow,
# anndata), as the reader's ch18/explore.py, then the read times of
# tbl-ch18-sizes. Run by scripts/ch18_values.sh from the stand-in project
# folder. Code: MIT (LICENSE-CODE).
import time

import anndata as ad
import numpy as np
import pandas as pd
import pyarrow.parquet as pq

# %% Section 2: one integer, then the round trip through text
np.array([230218], dtype=np.int32).tofile("ch18/n_py.bin")
print(open("ch18/n.bin", "rb").read() == open("ch18/n_py.bin", "rb").read())
x = pd.DataFrame({"id": ["007", "010"], "p": [0.1 + 0.2, 1 / 3]})
x.to_csv("ch18/digits_pd.tsv", sep="\t", index=False)
print(open("ch18/digits_pd.tsv").read())
back = pd.read_csv("ch18/digits_pd.tsv", sep="\t")
print((back["p"] == x["p"]).tolist())
print(back["id"].tolist())
typed = pd.read_csv("ch18/digits_pd.tsv", sep="\t", dtype={"id": str})
print(typed["id"].tolist())

# %% Section 4: the saved copy
reads = pd.read_csv("ch18/read_stats.tsv", sep="\t",
                    dtype={"mate": "int32", "length": "int32"})
back = pd.read_pickle("ch18/read_stats.pkl")
print(reads.equals(back))
print("missing gc:", reads["gc"].isna().sum())

# %% Section 5: Parquet
print(pq.read_schema("ch18/read_stats_r.parquet").remove_metadata())
print("nulls in gc:", [pq.read_table(f"ch18/{f}")["gc"].null_count
                       for f in ("read_stats.parquet", "read_stats_r.parquet",
                                 "read_stats_guess.parquet")])
guess = pd.read_parquet("ch18/read_stats_guess.parquet", columns=["mate"])
print(guess["mate"].head(3).tolist())
two = pd.read_parquet("ch18/read_stats.parquet", columns=["mate", "avg_qual"])
print(two.groupby("mate")["avg_qual"].agg(
    mean_qual="mean", low=lambda q: (q < 20).sum()).round(2))
for f in ("read_stats.parquet", "read_stats_zstd.parquet"):
    meta = pq.read_metadata(f"ch18/{f}")
    print(f, "row groups:", meta.num_row_groups)
    rg = meta.row_group(0)
    for i in range(rg.num_columns):
        col = rg.column(i)
        print(col.path_in_schema, col.total_compressed_size, col.encodings)
arrow_backed = pd.read_csv("ch18/read_stats.tsv", sep="\t", dtype_backend="pyarrow")
print(arrow_backed.dtypes)

# %% Section 6: one mate from a folder of Parquet files
mate2 = pd.read_parquet("ch18/by_mate", filters=[("mate", "==", 2)])
print(len(mate2), mate2["avg_qual"].mean().round(2))
reads.to_feather("ch18/uncompressed.feather", compression="uncompressed")

# %% Section 7: HDF5
adata = ad.read_h5ad("ch18/counts.h5ad")
print(adata.shape)
print(adata.obs_names[:2].tolist())
print(adata.var_names[:3].tolist())
print(adata[:, "YAL068C"].X.ravel().tolist())
print("zeros:", int((adata.X == 0).sum()), "of", adata.X.size)

# %% Exercise 2: three IDs through text and Parquet
ids = pd.DataFrame({"id": ["007", "010", "100"]})
ids.to_csv("ch18/ids_pd.tsv", sep="\t", index=False)
ids.to_parquet("ch18/ids_pd.parquet")
print(pd.read_csv("ch18/ids_pd.tsv", sep="\t")["id"].tolist())
print(pd.read_parquet("ch18/ids_pd.parquet")["id"].tolist())


# %% tbl-ch18-sizes: read times, mean of 5 after one warm-up read. Types
# are given to the text reader (dtype=), as in section 4; the others take
# them from the file. Every call returns a DataFrame in memory.
def ms(read):
    read()
    start = time.perf_counter()
    for _ in range(5):
        read()
    return round((time.perf_counter() - start) / 5 * 1000)


types = {"mate": "int32", "length": "int32"}
for name, read in {
    "tsv": lambda: pd.read_csv("ch18/read_stats.tsv", sep="\t", dtype=types),
    "tsv.gz": lambda: pd.read_csv("ch18/read_stats.tsv.gz", sep="\t", dtype=types),
    "pickle": lambda: pd.read_pickle("ch18/read_stats.pkl"),
    "parquet": lambda: pd.read_parquet("ch18/read_stats.parquet"),
    "zstd": lambda: pd.read_parquet("ch18/read_stats_zstd.parquet"),
    "feather": lambda: pd.read_feather("ch18/read_stats.feather"),
}.items():
    print(name, ms(read), "ms")
