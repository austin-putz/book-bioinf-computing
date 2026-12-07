mkdir -p ~/bioinf-computing/practice
mkdir ~/bioinf-computing/practice/share && cd ~/bioinf-computing/practice/share && {
mkdir run1 run2 "Run 3 final" analysis meta
printf '@A.%s\nACGTACGTAC\n+\nIIIIIIIIII\n' 1 2 | gzip > run1/sample_A_R1.fastq.gz
printf '@A.%s\nGTACGTACGT\n+\nIIIIIIIIII\n' 1 2 | gzip > run1/sample_A_R2.fastq.gz
printf '@B.%s\nACGTACGTAC\n+\nIIIIIIIIII\n' 1 2 3 | gzip > run2/sample_B_R1.fastq.gz
printf '@B.%s\nGTACGTACGT\n+\nIIIIIIIIII\n' 1 2 3 | gzip > run2/sample_B_R2.fastq.gz
cp run2/sample_B_R1.fastq.gz run2/sample_B_R1.fastq.gz.tmp
printf '@C.%s\nACGTACGTAC\n+\nIIIIIIIIII\n' 1 2 3 4 | gzip > "Run 3 final/sample_C_R1.fq.gz"
printf '@C.%s\nGTACGTACGT\n+\nIIIIIIIIII\n' 1 2 3 4 | gzip > "Run 3 final/sample_C_R2.fq.gz"
touch "analysis/plot 1.png" "analysis/plot 2.png"
seq 1 1000 > "analysis/counts FINAL.txt"
rows=(sample run_folder condition reads
  sample_C "Run 3 final" treated 12
  sample_A run1 control 9
  sample_B run2 control 30
  sample_E run5 treated 105
  sample_B run2 control 30
  sample_D run4 control 8)
printf '%s\t%s\t%s\t%s\n' "${rows[@]}" > meta/samples.tsv
printf '%s,%s,%s,%s\r\n' "${rows[@]}" > meta/samples_from_excel.csv
printf 'Reads from runs 1-3. Ask Sam about run 3.\n' > notes.txt
printf 'color=on\n' > .old_settings
touch -d 2025-03-01 notes.txt .old_settings
ln -s /no/such/genome ref
printf 'pwd\nls data/raw\n' > ../where.sh
cd ~/bioinf-computing/practice && ls -A share
}
