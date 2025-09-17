#!/bin/bash

# Directory containing assemblies
ASSEMBLY_DIR="assembly"
OUTPUT_DIR="amr_results"

# Make output directory if not exists
mkdir -p $OUTPUT_DIR

# Loop through all contigs.fasta files
for file in $ASSEMBLY_DIR/*/contigs.fasta; do
    SAMPLE=$(basename $(dirname $file))
    echo "Running ABRICATE for $SAMPLE ..."
    
    abricate --db resfinder "$file" > $OUTPUT_DIR/${SAMPLE}_amr.txt
done

# Summarize results
abricate --summary $OUTPUT_DIR/*_amr.txt > $OUTPUT_DIR/summary_amr.tsv

echo "✅ AMR detection finished for all assemblies!"
