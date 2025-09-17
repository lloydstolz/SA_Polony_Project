#!/bin/bash

# Directory containing assemblies
ASSEMBLY_DIR="assembly"
OUTPUT_DIR="toxin_results"

# Make output directory if not exists
mkdir -p $OUTPUT_DIR

# Loop through all contigs.fasta files
for file in $ASSEMBLY_DIR/*/contigs.fasta; do
    SAMPLE=$(basename $(dirname $file))
    echo "Checking toxins in $SAMPLE ..."
    
    abricate --db vfdb "$file" > $OUTPUT_DIR/${SAMPLE}_toxins.txt
done

# Summarize results
abricate --summary $OUTPUT_DIR/*_toxins.txt > $OUTPUT_DIR/summary_toxins.tsv

echo "✅ Toxin detection finished for all assemblies!"
