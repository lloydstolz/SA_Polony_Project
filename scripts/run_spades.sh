#!/bin/bash
mkdir -p assembly

for R1 in qc_reads/*_R1.fastq.gz
do
    SAMPLE=$(basename $R1 _R1.fastq.gz)
    R2=qc_reads/${SAMPLE}_R2.fastq.gz

    echo "Running SPAdes for $SAMPLE..."
    spades.py -1 $R1 -2 $R2 -o assembly/${SAMPLE}_spades
done
