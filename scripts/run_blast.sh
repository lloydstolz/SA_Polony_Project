#!/bin/bash

ASSEMBLY_DIR="/home/richard/lloyd/SA_Polony/assembly"
BLAST_OUT="/home/richard/lloyd/SA_Polony/blast_results"

mkdir -p $BLAST_OUT

while read SAMPLE; do
    echo "=== Running BLAST for $SAMPLE ==="
    blastn -query ${ASSEMBLY_DIR}/${SAMPLE}/contigs.fasta \
           -db nt \
           -out ${BLAST_OUT}/${SAMPLE}_blast.txt \
           -outfmt "6 qseqid sseqid pident length evalue bitscore stitle" \
           -max_target_seqs 1
done < /home/richard/lloyd/SA_Polony/isolates_50.txt
