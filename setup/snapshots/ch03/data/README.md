# Data in this project

## Raw reads: data/raw/

- Files: SRR6357070_1.fastq.gz, SRR6357070_2.fastq.gz (paired-end, read 1 and read 2)
- What: S. cerevisiae RNA-seq, run SRR6357070 (GEO sample GSM2879618,
  wild type, biological replicate 1), sub-sampled to 50,000 read pairs
  by nf-core for testing
- Source: https://raw.githubusercontent.com/nf-core/test-datasets/9dd6d014f560e182047992834a8d267214fbccd1/testdata/GSE110004/
- Accessions: GEO GSE110004; SRA run SRR6357070
- Downloaded: 2026-11-13 (Chapter 1; write your own date)
- Checksums: data/raw/checksums.md5 (MD5). SHA-256:
  3f50541fa9cf2bedc87e7b682ada0fccfdfcd6d27b9bb81f17be230ff140ebe7  SRR6357070_1.fastq.gz
  8590e1e01e568fba256aa7dced40519604cbb111ee44ab106a3dcb869660aaf4  SRR6357070_2.fastq.gz
- License: MIT (nf-core/test-datasets); original reads public in SRA
- Cite: Wu et al. (2018), Molecular Cell 72(6), 942-954.e7,
  doi:10.1016/j.molcel.2018.10.018

## Reference: data/ref (a link)

- Points to: ~/bioinf-computing-shared/references/yeast_R64-1-1_test (see its README.md)
- What: S. cerevisiae R64-1-1, chromosome I only, with gene annotation (test subset)
- Source: https://raw.githubusercontent.com/nf-core/test-datasets/9dd6d014f560e182047992834a8d267214fbccd1/reference/
- Checksums (MD5):
  4222a07bf01b12782245e0ff774459fe  genome.fa.gz
  504334f6741ee771c665ae845429087f  genes.gtf.gz
- On another machine: link data/ref to a copy with these checksums

## Metadata: data/meta/

- samplesheet_upstream.csv: nf-core's test sheet, unchanged.
  Source: https://raw.githubusercontent.com/nf-core/test-datasets/9dd6d014f560e182047992834a8d267214fbccd1/samplesheet/v3.10/samplesheet_test.csv
  MD5 fb28ab0a8cda268b2befd974804b2925
- reads.tsv: which local files belong to which run and sample (written by hand)
- samples.tsv: what each sample is, from its ENA record (checked 2026-11-17)
