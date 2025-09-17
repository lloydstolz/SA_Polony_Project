#!/bin/bash

ASSEMBLY_DIR="assembly"
OUTPUT_DIR="blast_results"
DB="ref_db"  # your local BLAST database

mkdir -p $OUTPUT_DIR

for file in $ASSEMBLY_DIR/*/contigs.fasta; do
    if [ -f "$file" ]; then
        SAMPLE=$(basename $(dirname $file))
        echo "Running local BLAST for $SAMPLE ..."

        blastn -query $file \
               -db $DB \
               -out $OUTPUT_DIR/${SAMPLE}_blast.txt \
               -outfmt "6 qseqid sseqid pident length mismatch gapopen qstart qend sstart send evalue bitscore stitle" \
               -max_target_seqs 5
    fi
done

echo "✅ Local BLAST finished for all assemblies!"
