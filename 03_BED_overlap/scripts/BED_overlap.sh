#!/bin/bash
#SBATCH -p bio-ds
#SBATCH --qos=bio-ds
#SBATCH -N 1
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=2
#SBATCH --time=0-1
#SBATCH --mem=4G
#SBATCH --job-name=BED_overlap
#SBATCH -o 03_BED_overlap/logs/%x-%j.out
#SBATCH -e 03_BED_overlap/logs/%x-%j.err
#SBATCH --open-mode=append
# #SBATCH --mail-type=END,FAIL
# #SBATCH --mail-user=<abc12xyz>@uea.ac.uk

set -euo pipefail

# --- Repository-relative configuration ---
if [[ -n "${SLURM_SUBMIT_DIR:-}" ]]; then
  REPO_ROOT="$SLURM_SUBMIT_DIR"
else
  SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
fi
WORKSHOP_DIR="$REPO_ROOT/03_BED_overlap"

DATA_DIR="$WORKSHOP_DIR/data"
if [[ -n "${SLURM_JOB_ID:-}" ]]; then
  OUTPUT_DIR="$WORKSHOP_DIR/output/slurm-$SLURM_JOB_ID"
else
  OUTPUT_DIR="$WORKSHOP_DIR/output/local"
fi

FILE1="$DATA_DIR/DPure_indels_mask.bed"
FILE2="$DATA_DIR/LPure_indels_mask.bed"

# --- Software setup ---
if ! command -v bedtools >/dev/null 2>&1; then
  if command -v module >/dev/null 2>&1; then
    module load bedtools
  fi
fi

if ! command -v bedtools >/dev/null 2>&1; then
  echo "ERROR: bedtools is not available. Load it with 'module load bedtools'." >&2
  exit 1
fi

for input_file in "$FILE1" "$FILE2"; do
  if [[ ! -s "$input_file" ]]; then
    echo "ERROR: required BED input is missing or empty: $input_file" >&2
    exit 1
  fi
done

mkdir -p "$WORKSHOP_DIR/output"
if ! mkdir "$OUTPUT_DIR"; then
  echo "ERROR: cannot create $OUTPUT_DIR; it may already exist. Existing results were not overwritten." >&2
  exit 1
fi

# --- Sort inputs for a deterministic, auditable workflow ---
SORTED_FILE1="$OUTPUT_DIR/sorted_D.bed"
SORTED_FILE2="$OUTPUT_DIR/sorted_L.bed"

LC_ALL=C sort -k1,1 -k2,2n -k3,3n "$FILE1" > "$SORTED_FILE1"
LC_ALL=C sort -k1,1 -k2,2n -k3,3n "$FILE2" > "$SORTED_FILE2"

# --- Unix method: exact match on chromosome, start, and end ---
UNIX_OUT="$OUTPUT_DIR/overlap_unix.bed"
awk 'BEGIN { FS=OFS="\t" }
     NR==FNR { key=$1 FS $2 FS $3; seen[key]=1; next }
     seen[$1 FS $2 FS $3]' \
  "$SORTED_FILE2" "$SORTED_FILE1" > "$UNIX_OUT"

# --- bedtools method: default interval overlap ---
BEDTOOLS_OUT="$OUTPUT_DIR/overlap_bedtools.bed"
bedtools intersect -a "$SORTED_FILE1" -b "$SORTED_FILE2" > "$BEDTOOLS_OUT"

# Optional strict method (leave commented for the main reproducible result):
# BEDTOOLS_STRICT_OUT="$OUTPUT_DIR/overlap_bedtools_strict.bed"
# bedtools intersect -a "$SORTED_FILE1" -b "$SORTED_FILE2" -f 0.5 -r \
#   > "$BEDTOOLS_STRICT_OUT"

# --- Summary and provenance ---
SUMMARY="$OUTPUT_DIR/comparison_summary.txt"
UNIX_COUNT="$(wc -l < "$UNIX_OUT" | tr -d '[:space:]')"
BEDTOOLS_COUNT="$(wc -l < "$BEDTOOLS_OUT" | tr -d '[:space:]')"
BEDTOOLS_UNIQUE_COUNT="$(bedtools intersect -a "$SORTED_FILE1" -b "$SORTED_FILE2" -u | wc -l | tr -d '[:space:]')"
BEDTOOLS_NO_OVERLAP_COUNT="$(bedtools intersect -a "$SORTED_FILE1" -b "$SORTED_FILE2" -v | wc -l | tr -d '[:space:]')"

FILE1_COUNT="$(wc -l < "$SORTED_FILE1" | tr -d '[:space:]')"
FILE2_COUNT="$(wc -l < "$SORTED_FILE2" | tr -d '[:space:]')"
if command -v sha256sum >/dev/null 2>&1; then
  FILE1_SHA="$(sha256sum "$FILE1" | awk '{print $1}')"
  FILE2_SHA="$(sha256sum "$FILE2" | awk '{print $1}')"
elif command -v shasum >/dev/null 2>&1; then
  FILE1_SHA="$(shasum -a 256 "$FILE1" | awk '{print $1}')"
  FILE2_SHA="$(shasum -a 256 "$FILE2" | awk '{print $1}')"
else
  FILE1_SHA="unavailable"
  FILE2_SHA="unavailable"
fi
BEDTOOLS_VERSION="$(bedtools --version 2>&1 | head -n 1)"

{
  echo "BED_overlap summary"
  echo "Unix method: exact chromosome/start/end match on columns 1-3"
  echo "BEDtools method: default interval overlap, -a=D, -b=L"
  echo "Repository root: $REPO_ROOT"
  echo "D population input: $FILE1"
  echo "D population line count: $FILE1_COUNT"
  echo "D population SHA-256: $FILE1_SHA"
  echo "L population input: $FILE2"
  echo "L population line count: $FILE2_COUNT"
  echo "L population SHA-256: $FILE2_SHA"
  echo "Unix exact-coordinate overlap line count: $UNIX_COUNT"
  echo "BEDtools default overlap line count: $BEDTOOLS_COUNT"
  echo "BEDtools unique D features with >=1 overlap: $BEDTOOLS_UNIQUE_COUNT"
  echo "BEDtools D features with no overlap: $BEDTOOLS_NO_OVERLAP_COUNT"
  echo "bedtools version: $BEDTOOLS_VERSION"
  echo "SLURM job ID: ${SLURM_JOB_ID:-not submitted by SLURM}"
} > "$SUMMARY"

echo "Completed BED overlap workflow."
echo "Outputs: $OUTPUT_DIR"
echo "Summary: $SUMMARY"
