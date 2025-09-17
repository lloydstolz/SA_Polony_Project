#!/bin/bash
# ============================================================
# Polony Project Pipeline: QC reads -> Assembly -> BLAST -> AMR -> Toxins
# ============================================================

# --- Set directories ---
QC_DIR="qc_reads"
ASSEMBLY_DIR="assembly"
BLAST_DIR="blast_results"
AMR_DIR="amr_results"
TOXIN_DIR="toxins_results"
REPORT_FILE="reports/resistance_summary.md"

mkdir -p "$ASSEMBLY_DIR" "$BLAST_DIR" "$AMR_DIR" "$TOXIN_DIR" "$(dirname $REPORT_FILE)"

echo "# South African Polony Project - AMR, Organism & Toxin Summary" > "$REPORT_FILE"
echo "Generated on: $(date)" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

# --- Assemble each sample ---
echo "Starting genome assemblies..."
for R1 in $QC_DIR/*_R1.fastq.gz; do
    SAMPLE=$(basename "$R1" "_R1.fastq.gz")
    R2="$QC_DIR/${SAMPLE}_R2.fastq.gz"
    SAMPLE_OUT="$ASSEMBLY_DIR/$SAMPLE"

    echo "Assembling $SAMPLE..."
    spades.py -1 "$R1" -2 "$R2" -o "$SAMPLE_OUT" -t 4 -m 16

    if [ ! -f "$SAMPLE_OUT/contigs.fasta" ]; then
        echo "Assembly failed for $SAMPLE" >> "$REPORT_FILE"
        continue
    fi

    # --- BLAST for species identification ---
    echo "Running BLAST for $SAMPLE..."
    blastn -query "$SAMPLE_OUT/contigs.fasta" -db nt -max_target_seqs 1 -outfmt "6 qseqid sseqid pident length stitle" \
        > "$BLAST_DIR/${SAMPLE}_blast.txt"

    TOP_HIT=$(head -n 1 "$BLAST_DIR/${SAMPLE}_blast.txt")
    echo "## $SAMPLE - Organism Identification" >> "$REPORT_FILE"
    echo "$TOP_HIT" >> "$REPORT_FILE"
    echo "" >> "$REPORT_FILE"

    # --- AMR detection ---
    echo "Detecting AMR genes for $SAMPLE..."
    abricate "$SAMPLE_OUT/contigs.fasta" > "$AMR_DIR/${SAMPLE}_AMR.txt"

    echo "## $SAMPLE - AMR Genes" >> "$REPORT_FILE"
    abricate --summary "$SAMPLE_OUT/contigs.fasta" >> "$REPORT_FILE"
    echo "" >> "$REPORT_FILE"

    # --- Toxin gene detection ---
    echo "Detecting toxin genes for $SAMPLE..."
    # Create a small fasta with known toxin sequences or use a local toxigenic gene database
    abricate --db vfdb "$SAMPLE_OUT/contigs.fasta" > "$TOXIN_DIR/${SAMPLE}_toxins.txt"

    echo "## $SAMPLE - Toxin Genes (hly, plcA, plcB)" >> "$REPORT_FILE"
    grep -E 'hly|plcA|plcB' "$TOXIN_DIR/${SAMPLE}_toxins.txt" >> "$REPORT_FILE"
    echo "" >> "$REPORT_FILE"
done

echo "Pipeline complete! Assemblies: '$ASSEMBLY_DIR', BLAST results: '$BLAST_DIR', AMR results: '$AMR_DIR', Toxin results: '$TOXIN_DIR'."
echo "Summary report: $REPORT_FILE"
\
