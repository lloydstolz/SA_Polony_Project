#!/bin/bash
# Trim Listeria Polony outbreak raw reads

mkdir -p qc_reads

# Loop through all R1 reads
for R1 in raw_reads/*_1.fastq.gz; do
    SAMPLE=$(basename "$R1" "_1.fastq.gz")
    R2="raw_reads/${SAMPLE}_2.fastq.gz"
    
    echo "Processing $SAMPLE..."
    
    fastp \
        -i "$R1" \
        -I "$R2" \
        -o qc_reads/${SAMPLE}_R1.fastq.gz \
        -O qc_reads/${SAMPLE}_R2.fastq.gz \
        -h qc_reads/${SAMPLE}_report.html \
        -j qc_reads/${SAMPLE}_report.json \
        -w 4
    
    echo "$SAMPLE done!"
done

echo "All samples processed. Clean reads are in qc_reads/"

