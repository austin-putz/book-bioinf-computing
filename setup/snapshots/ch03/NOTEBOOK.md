# Notebook

## 2026-11-17

- Organized the project (Chapter 3): moved the reads from ~/bioinf-computing/ch01
  into data/raw/, checked them with md5sum -c (both OK), made them read-only.
- Linked the test reference from ~/bioinf-computing-shared/ instead of copying it.
- The nf-core test sheet groups 7 runs under 5 labels, but ENA lists
  7 biological samples, all paired-end: the labels are a test grouping.
  Used the ENA record for samples.tsv.
- Ran src/01_count_reads.sh: 50,000 reads in each file.
- Next: ...
