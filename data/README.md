# Data used in this book

Every third-party dataset used in the book, with its source, accession,
license, and citation (series rule: `../CLAUDE.md`, "Data"). No human data.
Third-party data keeps its own license; it is not covered by the book's
CC BY-NC-SA or MIT licenses.

## Yeast RNA-seq test set (running dataset)

| Field | Value |
|:------|:------|
| What | *Saccharomyces cerevisiae* RNA-seq test data of nf-core/rnaseq: 5 sample labels (`WT_REP1`, `WT_REP2`, `RAP1_UNINDUCED_REP1`, `RAP1_UNINDUCED_REP2`, `RAP1_IAA_30M_REP1`) over 7 runs in `samplesheet/v3.10/samplesheet_test.csv`, each run sub-sampled to 50,000 reads (pairs, for paired runs; 4 runs used paired-end, 3 single-end). The labels group runs for pipeline testing: ENA lists the 7 runs as 7 biological samples (GSM2879618–24), all paired-end. The book's own files so far: run SRR6357070 (GSM2879618, wild type, biological replicate 1), paired; from Chapter 10, also runs SRR6357071, SRR6357072, and SRR6357076, paired (below). Counts and ENA records checked 2026-11-17 |
| Source | [nf-core/test-datasets](https://github.com/nf-core/test-datasets), branch `rnaseq`, folder `testdata/GSE110004/` |
| Version | Last commit touching `SRR6357070_1.fastq.gz`: `58ec9dc30549f0f28a01fae5971bdb2f1386f185` (2021-04-12); checked 2026-11-13 |
| Accession | GEO [GSE107813](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE107813), a SubSeries of the paper's [GSE110004](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE110004) (reads in SRA, e.g. SRR6357070) |
| License | Sub-sampled files: MIT (license of nf-core/test-datasets). Original reads: public GEO/SRA data under NCBI's data-use policy, which places no restrictions on use; credit the study below |
| Citation | Wu, A. C. K., Patel, H., Chia, M., Moretto, F., Frith, D., Snijders, A. P., & van Werven, F. J. (2018). Repression of divergent noncoding transcription by a sequence-specific transcription factor. *Molecular Cell*, 72(6), 942–954.e7. <https://doi.org/10.1016/j.molcel.2018.10.018> (verified with scite 2026-11-13; no editorial notices) |

Checksums of the files the book downloads. SHA-256 is the book's record;
MD5 is what Chapter 3 teaches readers to check with `md5sum -c`
(MD5 values computed 2026-11-17):

| File | Size (bytes) | Reads | MD5 | SHA-256 |
|:-----|-------------:|------:|:----|:--------|
| `SRR6357070_1.fastq.gz` | 2,239,317 | 50,000 | `d19f3c7a8b4016fa641458257b99a1a1` | `3f50541fa9cf2bedc87e7b682ada0fccfdfcd6d27b9bb81f17be230ff140ebe7` |
| `SRR6357070_2.fastq.gz` | 2,232,117 | 50,000 | `d126cc66ed169f69af2c07da0dd73e02` | `8590e1e01e568fba256aa7dced40519604cbb111ee44ab106a3dcb869660aaf4` |

`SRR6357070_2.fastq.gz`: same last commit as R1 (`58ec9dc`, 2021-04-12);
used in Chapter 1, exercise 1. Checked 2026-11-13.

**Pinned source (from Chapter 3, 2026-11-17).** Readers download every
file from one commit of nf-core/test-datasets,
`9dd6d014f560e182047992834a8d267214fbccd1` (`rnaseq` branch head on
2026-11-09), through `testdata-url` in `_variables.yml`. The two FASTQ
files above and the three files below are byte-identical at that commit
to the versions recorded here (checked 2026-11-17). The size-measuring
files further down are fetched by `scripts/ch01_file_sizes.R` from the
branch, not from this commit.

Files added in Chapter 3 (same source and license):

| File | Path at the commit | Last changed | Size (bytes) | MD5 | SHA-256 |
|:-----|:-------------------|:-------------|-------------:|:----|:--------|
| `samplesheet_test.csv` | `samplesheet/v3.10/` | `0a8d404` (2023-03-24) | 1,335 | `fb28ab0a8cda268b2befd974804b2925` | `beeb7811b14bfa973233616625a9648ba649736d97b2e84af51d619ac89691c4` |
| `genome.fa.gz` | `reference/` | `bae247f` (2020-08-24) | 71,440 | `4222a07bf01b12782245e0ff774459fe` | `dbfd9767961571e91a42022a728d7bcf5022c1078ee361cf475986520e2bc999` |
| `genes.gtf.gz` | `reference/` | `cfc925e` (2023-11-16) | 10,452 | `504334f6741ee771c665ae845429087f` | `72dadd0ce0b719fa71f849f35e6b3c4475f3edc63cf9d3f60eb7911c2a787aaa` |

`genome.fa.gz` holds one sequence, `>I` (yeast chromosome I). Readers save
the sample sheet as `data/meta/samplesheet_upstream.csv` and keep the
reference in a stand-in shared folder linked into the project.

Derived in Chapter 15 (not downloaded; made from `genome.fa.gz` above,
same source and license). Readers install both into the shared
reference folder and add their MD5s to its `checksums.md5`; the
catch-up script builds and checks them the same way. Assembly: Ensembl
R64-1-1 (`GCA_000146045.2`), UCSC `sacCer3`; chromosome I is `I` here,
`chrI` at UCSC, `BK006935.2` in GenBank, `NC_001133.9` in RefSeq (UCSC's
`sacCer3.chromAlias.txt`, checked 2026-12-10).

| File | Made by | Size (bytes) | MD5 |
|:-----|:--------|-------------:|:----|
| `genome.fa` | `gzip -dc genome.fa.gz` | 234,058 | `e050100d0a9a7d06a8accf8424ad0d98` |
| `genome.fa.fai` | `seqkit faidx genome.fa` (seqkit 2.14.0; Samtools 1.24 writes the same file) | 17 | `2cd76d936cbfa386b14154506c2041b2` |
| `star_index/` | STAR 2.7.11b `--runMode genomeGenerate --genomeSAindexNbases 7` from `genome.fa` and `genes.gtf.gz` (Chapter 16); its `BUILD.txt` lists the STAR version and the two inputs' MD5s | 2.3 MB | not fixed: STAR records the build folder in `genomeParameters.txt` |

Files added in Chapter 17 (same source, commit, and license; practice
files that readers download into `ch17/`, from `testdata-url` +
`/reference/`; checked 2026-12-14). The GFF3's first line records a
gffread command on a `genes.gtf`; which version of the GTF that was is
not recorded. The GFF3 last changed in 2019 and the GTF in 2023, and the
two differ in some CDS lines (Chapter 17, §3).

| File | Path at the commit | Last changed | Size (bytes) | MD5 | SHA-256 |
|:-----|:-------------------|:-------------|-------------:|:----|:--------|
| `genes.gff.gz` | `reference/` | `bb09894` (2019-09-03) | 8,572 | `d673b6276a02a6c425def5555e5f271a` | `7e5598ea60f6f610733072407116a4a8307f5a56da112026a8ff10ad64d4c0e7` |
| `ngscheckmate.bed` | `reference/` | `25f7e7b` (2023-03-31) | 100 | `36446763bb683a429771a297cf0c1a59` | `3b1223cc7c1f9c1c94ce0ca319e56241f2b190b4a40c3dee36ff5728b94182ab` |

Derived in Chapter 17 (practice, not third-party files): `calls.vcf.gz`
(239 records called with bcftools 1.24 from the reader's
`results/align/SRR6357070.sorted.bam`), the toy files, and
`results/annotation/transcripts.bed.gz` from `src/09_check_annotation.sh`.

ENA records for the seven runs (Chapter 3, §7 and exercise 3), checked
2026-11-17 with ENA's file-report API: SRR6357070–75 are GSM2879618–23,
wild type biological replicates 1–3 and "Rap1-AID degron no induction"
replicates 1–3; SRR6357076 is GSM2879624, "Rap1-AID degron induction 30
minutes" replicate 1. All `PAIRED`.

### Files used only to measure sizes (Chapter 1)

Downloaded by `scripts/ch01_file_sizes.R`, not by readers. The BAMs are
nf-core/rnaseq (STAR) output stored with the test data, added in commit
`4963d6b` (2025-09-09); `genes.gtf` is the test annotation (yeast
chromosome I only), last changed in commit `3792314` (2023-11-16). Same
source and license as above. Checked 2026-11-13.

| File | Size (bytes) | SHA-256 |
|:-----|-------------:|:--------|
| `WT_REP1.sorted.bam` | 6,582,836 | `9d17fefdd5e1b4e3af57636941cfe198037d6b26db7756efa285522e8810e25f` |
| `WT_REP2.sorted.bam` | 3,277,856 | `2ca4e9a00b47bc50e3d05f5993457094b8bc1a6f69fa88c6ade9cb0f4b246343` |
| `RAP1_IAA_30M_REP1.sorted.bam` | 3,507,259 | `09ac49a9a5e8c3e1c6d87e1700241e4b0ba026f9bc9374e3e9b081c590c4f359` |
| `RAP1_UNINDUCED_REP1.sorted.bam` | 1,576,089 | `449c373ddcd9d3f538952d6e6e7596be364439e1c64a91a27407d48b8512ff3b` |
| `RAP1_UNINDUCED_REP2.sorted.bam` | 3,017,901 | `ae5ac34d142ed93563b92e800c95538d2a9f33f703dc9f053f5b31c8b49784ec` |
| `genes.gtf` | 204,286 | `8d9e66311d90f14517cdb8683066d4b376547ea7c2153b05b510fb9ba7988835` |

Chapter 16 (§9) also uses `WT_REP1.sorted.bam`: its header is printed in
the chapter, and readers may download it into `ch16/` (MD5
`f92344d444d7395c1a6544100b41ac44`, checked 2026-12-10).

The script also reads `SRR6357072_1.fastq.gz` and `SRR6357072_2.fastq.gz`
(sample WT_REP2) for their sizes: 2,148,269 and 2,167,239 bytes.

Files added in Chapter 10 (same source, commit, and license; the job
array's inputs, `data/raw/` in the reader's project). Paired-end runs of
the fixture's samplesheet besides SRR6357070; SRR6357073–75 are
single-end there. Each file has 50,000 reads, and read 1 and read 2
names match. Downloaded from `testdata-url` + `/testdata/GSE110004/`
and checked 2026-11-23:

| File | Run's GEO sample (fixture label) | Size (bytes) | MD5 | SHA-256 |
|:-----|:---------------------------------|-------------:|:----|:--------|
| `SRR6357071_1.fastq.gz` | GSM2879619 (`WT_REP1`) | 2,189,243 | `fd11dc240712f88f1f800656fc59b6ab` | `06951c97884df8975d5419a2f0d03d435b9da722564000536524b01926970c93` |
| `SRR6357071_2.fastq.gz` | GSM2879619 (`WT_REP1`) | 2,183,711 | `3325feca06747fa80e34daed0dc57de4` | `00bbbf100ee90c5f681c3b4814637283732cd06e620171bd48718aa02de3a91d` |
| `SRR6357072_1.fastq.gz` | GSM2879620 (`WT_REP2`) | 2,148,269 | `63534a634de5efa0273fa812932b0ed1` | `6c92efe43dc8145951c4131cd30e3e169f9877f041fcf20c2577eeeb7ec2b6ed` |
| `SRR6357072_2.fastq.gz` | GSM2879620 (`WT_REP2`) | 2,167,239 | `4c7fb08dc831bc372bb6e827182f6ff7` | `4501eb0062d4005cc1a4c836a86c036c15d3c38d685138d02675c5ecef84c0a3` |
| `SRR6357076_1.fastq.gz` | GSM2879624 (`RAP1_IAA_30M_REP1`) | 2,268,588 | `e026fe5743035e52b7b40606b4c05fba` | `1ba6b60cd24c8abf1db57dec5a13b23eeb35beece6193af8ce6f9bac4fd4546f` |
| `SRR6357076_2.fastq.gz` | GSM2879624 (`RAP1_IAA_30M_REP1`) | 2,250,281 | `00377e768cfd005fb8556d17fd2ee239` | `4a04e6de648091eb42d703f67489d87e929544af478ce5e28b0c790f79a82a5d` |

Files added for Appendix B (Salmon card; same source, commit, and
license; checked 2026-11-30). `transcriptome_match_gtf.fa` holds exactly
the 124 transcripts of `genes.gtf` (ids compared); the folder's
`transcriptome.fasta` has one more, `Gfp_transgene_gene`, so the book
does not use it.

| File | Path at the commit | Last changed | Size (bytes) | MD5 | SHA-256 |
|:-----|:-------------------|:-------------|-------------:|:----|:--------|
| `transcriptome_match_gtf.fa` | `reference/` | `d1f5936` (2025-01-21) | 154,846 | `ddc1ca6e1207f2cecc7fd87b8cb861b7` | `1990f17eec8e7d7fd750b6de03426fafcfe9188c529c23f16971482e3910599f` |

Add a row for each further file when a chapter starts using it.

### Chapter 12: count tables and count metadata

Two tables the book makes from the files above, and one test table of
nf-core's. The book-made tables are derived from MIT-licensed nf-core
test files of public GEO/SRA data (GSE110004), so the same source and
terms apply to them; the script that makes them is the book's code
(MIT). Readers download them from `bookdata-url` (`data/derived/` in
this repository); the catch-up script copies the identical files from
`setup/snapshots/ch12/`.

| File | Source | Size (bytes) | MD5 | SHA-256 |
|:-----|:-------|-------------:|:----|:--------|
| `gene_counts.tsv` | `scripts/ch12_count_tables.R` (2026-12-09): featureCounts (Rsubread 2.20.0, reverse-stranded) on the five `testdata/GSE110004/*.sorted.bam` files at the pinned commit, with `reference/genes.gtf`; 124 genes × 5 labels; read pairs for `WT_REP1`, `WT_REP2`, `RAP1_IAA_30M_REP1`, single reads for `RAP1_UNINDUCED_REP1`, `RAP1_UNINDUCED_REP2` | 2,834 | `6cb4651cbbab507321abddb0b03afeb7` | `8db49a83280860f9283dca05462b2ee437aecc41c1d41f50eec6fa1ee8c2f2db` |
| `deseq2_results.tsv` | the same script: DESeq2 1.46.0 (R 4.4.3), RAP1_UNINDUCED relative to WT (reference level WT; `log2FoldChange` = log2 RAP1_UNINDUCED over WT; 2 samples each); 124 rows, 18 with `padj` `NA`; a table to filter, not an analysis | 12,655 | `c97b33d453310cdc7374970f1ec422b6` | `81893e68ba9a1389e987a706e109f44e517a7f053ecb84ba8e3c7a4531c0e2d4` |
| `count_samples.tsv` | written by the book from `samplesheet/v3.10/samplesheet_test.csv` (run-to-label mapping) and the ENA records above (GSM IDs); one row per count column, labeled as fixture metadata | 406 | `990d7d9b1713976737678b4f2e839db6` | `94af59b535e55a894954fd24b40ff065c6404dd969306698cc6eab0690abf65f` |
| `countFile.tsv` | nf-core/test-datasets, `testdata/deseq2qc/countFile.tsv` at the pinned commit; 17 genes, estimated (decimal) counts; MIT | 1,697 | `b851537f1c41fb6a67219cecaad2d75d` | `7d785e5b298b5582faaf2959ef2068521d05e0c178d70c6e394937154e8e4052` |

## Arabidopsis chloroplast HiFi reads (Appendix B, minimap2 card)

| Field | Value |
|:------|:------|
| What | 138 PacBio HiFi reads (FASTA, no qualities; mean 13.3 kb) from the chloroplast of *Arabidopsis thaliana* specimen ddAraThal4 (Darwin Tree of Life), downsampled by nf-core for module tests, plus the *A. thaliana* chloroplast reference genome |
| Source (reads) | [nf-core/test-datasets](https://github.com/nf-core/test-datasets), branch `modules`, `data/genomics/eukaryotes/arabidopsis_thaliana/plastid/ddAraThal4.HiFi.reads.fasta`; read from commit `b0a0c57889483a816d42483b412bb919bc3d546d` (`modules` head on 2026-11-30); file last changed in `155793f` (2023-12-21, "Downsample for ddAraThal4 chloroplast dataset") |
| Source (reference) | NCBI RefSeq [NC_000932.1](https://www.ncbi.nlm.nih.gov/nuccore/NC_000932.1), *Arabidopsis thaliana* chloroplast, complete genome, fetched as FASTA with NCBI E-utilities (`efetch`, `db=nuccore`, `rettype=fasta`) on 2026-11-30 |
| License | Sub-sampled reads: MIT (license of nf-core/test-datasets); the original reads are public in ENA under the Darwin Tree of Life project (PacBio HiFi run [ERR8705874](https://www.ebi.ac.uk/ena/browser/view/ERR8705874), study [PRJEB50917](https://www.ebi.ac.uk/ena/browser/view/PRJEB50917), sample SAMEA7522149; assembly project PRJEB51511), under the [Darwin Tree of Life Open Data Release Policy](https://www.darwintreeoflife.org/project-resources/). nf-core does not name the run; ERR8705874 is the only PacBio run for ddAraThal4. NCBI RefSeq record: NCBI's data-use policy, which places no restrictions on use |
| Citation | Darwin Tree of Life project for the reads (ENA PRJEB50917, run ERR8705874; checked 2026-12-06); NCBI RefSeq NC_000932.1 |

| File | Size (bytes) | Records | MD5 | SHA-256 |
|:-----|-------------:|--------:|:----|:--------|
| `ddAraThal4.HiFi.reads.fasta` (saved as `chloroplast_hifi_reads.fa`) | 1,834,296 | 138 | `d6fb71572bd9ccaee51cf331679e9a79` | `9d7d5778b2d0171d0f608f3ba5bbceccd4fbd6f6f1dff02d0e4ff223c227130e` |
| `NC_000932.1` FASTA (saved as `chloroplast.fa`) | 156,749 | 1 | `685ece807fb4701156b88034afb7aecb` | `9439e8fd98eb7a98892e6bf3d13ceedc15d2b233b57176f01ca4274f6b692dc5` |

The NCBI FASTA is fetched, not pinned to a commit: if NCBI changes the
record's formatting, the checksum changes. The sequence version (`.1`)
fixes the sequence itself.

## Yeast reference files from Ensembl, UCSC, and NCBI (Chapter 20)

| Field | Value |
|:------|:------|
| What | *Saccharomyces cerevisiae* S288C, assembly R64-1-1 (`GCA_000146045.2`): chromosome I from each provider, and the whole genome with its genes from Ensembl release 116, which readers install as a second shared reference, `yeast_R64-1-1_ensembl116/` |
| Source (Ensembl) | `ensembl-url` in `_variables.yml` (`https://ftp.ensembl.org/pub/release-116`), folders `fasta/saccharomyces_cerevisiae/dna/` and `gtf/saccharomyces_cerevisiae/`; GTFs of releases 93 and 94 for exercise 2 |
| Source (UCSC) | `https://hgdownload.soe.ucsc.edu/goldenPath/sacCer3/chromosomes/` |
| Source (NCBI) | RefSeq [NC_001133.9](https://www.ncbi.nlm.nih.gov/nuccore/NC_001133.9) with E-utilities (`efetch`); GCF_000146045.2 with NCBI Datasets 18.43.0 (annotation SGD R64-5-1, 2026-07-10) |
| License | Ensembl "imposes no restrictions on access to, or use of, the data provided"; NCBI places none; UCSC's sacCer3 tables are "freely available for public use"; the annotation is SGD's, CC BY 4.0 (all read 2026-12-15) |
| Citation | Dyer et al. 2024 (Ensembl), O'Leary et al. 2024 (NCBI Datasets), Engel et al. 2024 (SGD): `references.bib` |

Downloaded and checked 2026-12-15. The first four are in the catch-up
script's manifest. Ensembl publishes `sum` values, which all match.

| File | Source | Size (bytes) | MD5 | SHA-256 |
|:-----|:-------|-------------:|:----|:--------|
| `Saccharomyces_cerevisiae.R64-1-1.dna.toplevel.fa.gz` | Ensembl 116 | 3,784,201 | `5ae49d2d22cd977abdd6b054b94c544d` | `a9953096d6a041a01a4cb5352b0232ee9373bf4c050fb23cb7ae673b2e1bb528` |
| `Saccharomyces_cerevisiae.R64-1-1.63.gtf.gz` | Ensembl 116 (Ensembl Genomes 63) | 595,453 | `7e8392ec227f81b9c0dfb3be0015c085` | `253bd4013785b3c85a6a488bd541c12d8264aa4989046c3530d0d9ea2ecc931e` |
| `CHECKSUMS` (saved as `CHECKSUMS.fasta`) | Ensembl 116, `fasta/…/dna/` | 3,741 | `86ae8dafb623042cfc3b2fb03f12f8a6` | `a27723e9100f0be27325a16efd543173d54b20e85d499205c9ea96a84c1a88a9` |
| `CHECKSUMS` (saved as `CHECKSUMS.gtf`) | Ensembl 116, `gtf/…/` | 69 | `df8926c220ce9b82c057ac51505b0547` | `b0761d1791a7b166ec763699df7df2c5c01802fd5c3489a585650ba2b13293b6` |
| `Saccharomyces_cerevisiae.R64-1-1.dna.chromosome.I.fa.gz` | Ensembl 116 | 71,530 | `a48ac5b4cde93f4ffcbabb7ac98671f2` | `d69319964b0c3c5da2ee29a061640b88d421555dfcf278055b30b1130633540a` |
| `Saccharomyces_cerevisiae.R64-1-1.dna_sm.chromosome.I.fa.gz` | Ensembl 116 | 73,528 | `60538926ca4986e9e29e6427912e74e0` | `87e1287e0141fcebdb8e964064669d5f73f96d0bb91ef6ed4eebfe220d4f3fb1` |
| `Saccharomyces_cerevisiae.R64-1-1.dna_rm.chromosome.I.fa.gz` | Ensembl 116 | 68,130 | `3fbf3d408a7ba5bdac4ab84550165b15` | `8b6c3ceeff839f526decf105a41778bb485d8c2a18b7b57e059323bb8c48c1c3` |
| `Saccharomyces_cerevisiae.R64-1-1.93.gtf.gz` | Ensembl 93 | 532,376 | `53febeeffba68fd1bce84b2c1c7a3dcd` | `759e4de04df5223927039300ae983dafbd4c1779f871cafecafa5bced74adf6b` |
| `Saccharomyces_cerevisiae.R64-1-1.94.gtf.gz` | Ensembl 94 | 442,240 | `5af377afb8c41d5be84e7f17b905cb06` | `74ed3b80cab3479e5cace513e974617e4633e9f32dd2fcd2d961c767e7539fbd` |
| `chrI.fa.gz` | UCSC sacCer3 | 72,227 | `a203f2c750a38eb78f8a9496179bf5f2` | `8447febbc0a304c9a79cee0c91cb9c430b914ac97509ffb20d7a6afd4de6ecf2` |
| `NC_001133.9.fa` | NCBI `efetch` | 233,584 | `e42e8b1bfcd49f9bc54ac8302767e957` | `da6c79984b9dc7110e49cbb57065eca8284d28c08473333fa3242ab2d35aafea` |

NCBI's zip is not listed: its annotation can change under the same
accession, and the package carries its own `md5sum.txt`. Sequence digest
of chromosome I in all uppercase files (`seqkit fx2tab -s -I`):
`6681ac2f62509cfc220d78751b8dc524`.

Chapter 20 also reads GEO's file list for GSE110004 (names and sizes
only) and downloads runs of BioProject PRJNA307609 (below): SRR3198407,
SRR3198421, SRR3198504, and SRR3198511, plus SRR3198256 and SRR3198257
in exercise 4, from ENA or NCBI. ENA's MD5s are in the reader's sample
sheet (`fastq_md5`), so they are not repeated here.

## Yeast genome-sequencing run SRR3198504 (Chapter 15, §10)

| Field | Value |
|:------|:------|
| What | A small *Saccharomyces cerevisiae* whole-genome sequencing run (Illumina NextSeq 500, paired-end, 11,664 pairs of 76-base reads), chosen because its files are small enough to download in seconds. Readers download ENA's two FASTQ files into `ch15/ena/`; the chapter also shows the same run fetched as `.sra` and `.sralite` with the SRA Toolkit (sra-tools 3.4.1) |
| Source | ENA, run [SRR3198504](https://www.ebi.ac.uk/ena/browser/view/SRR3198504) (experiment SRX1608684, sample SAMN04431779, BioProject PRJNA307609 / SRP071023, "Saccharomyces cerevisiae Genome sequencing", first public 2016-03-08); file list and MD5s from ENA's `filereport` API; NCBI SRA for the `.sra` files |
| License | Public SRA/ENA data under NCBI's data-use policy, which places no restrictions on use; credit the run and BioProject |
| Citation | NCBI SRA / ENA run SRR3198504, BioProject PRJNA307609 (no publication linked; checked 2026-12-10) |

| File | Size (bytes) | Reads | MD5 | SHA-256 |
|:-----|-------------:|------:|:----|:--------|
| `SRR3198504_1.fastq.gz` (ENA) | 657,567 | 11,664 | `a41ca0892d2240c2899d555a75715c80` | `dd0c2260eabdccb366ef608a91024a53f2259d57acd704ffbb40eeabc6effeb0` |
| `SRR3198504_2.fastq.gz` (ENA) | 656,846 | 11,664 | `1d61fe3aa542cec5a150cf2b97bd2adf` | `a291988b4e10cf1cef9f70fc709073f374648743353cff51e7a00e932395c512` |
| `SRR3198504.sra` (NCBI, SRA Normalized) | 995,589 | 11,664 spots | — | — |
| `SRR3198504.sralite` (NCBI, SRA Lite) | 534,571 | 11,664 spots | — | — |

ENA's FASTQ files are generated by ENA and can be regenerated; the
chapter checks them against the MD5s ENA reports at download time, so
a change would show in the chapter's output, not break the check.
