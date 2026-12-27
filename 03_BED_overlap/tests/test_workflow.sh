#!/bin/bash
set -euo pipefail

workshop="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
fixture="$workshop/output/workflow-test-fixture"
mkdir -p "$workshop/output"
if ! mkdir "$fixture"; then
  echo "Test fixture already exists; refusing to overwrite: $fixture" >&2
  exit 1
fi
trap 'rm -rf "$fixture"' EXIT

repo="$fixture/repo"
stage="$repo/03_BED_overlap"
mkdir -p "$stage/data" "$stage/scripts" "$stage/output/interactive" "$fixture/spool"
cp "$workshop/scripts/BED_overlap.sh" "$stage/scripts/BED_overlap.sh"
cp "$workshop/scripts/BED_overlap.sh" "$fixture/spool/slurm_script"
printf '2L\t10\t20\td1\n2L\t30\t40\td2\n2L\t50\t60\td3\n2L\t70\t80\td4\n' > "$stage/data/DPure_indels_mask.bed"
printf '2L\t10\t20\tl1\n2L\t12\t15\tl2\n2L\t35\t45\tl3\n2L\t80\t90\tl4\n' > "$stage/data/LPure_indels_mask.bed"
printf 'keep interactive output\n' > "$stage/output/interactive/overlap_bedtools.bed"

SLURM_SUBMIT_DIR="$repo" SLURM_JOB_ID=12345 bash "$fixture/spool/slurm_script"
result="$stage/output/slurm-12345"
grep -Fx "Repository root: $repo" "$result/comparison_summary.txt"
grep -Fx 'Unix exact-coordinate overlap line count: 1' "$result/comparison_summary.txt"
grep -Fx 'BEDtools default overlap line count: 3' "$result/comparison_summary.txt"
grep -Fx 'BEDtools unique D features with >=1 overlap: 2' "$result/comparison_summary.txt"
grep -Fx 'BEDtools D features with no overlap: 2' "$result/comparison_summary.txt"
printf '2L\t10\t20\td1\n2L\t12\t15\td1\n2L\t35\t40\td2\n' > "$fixture/expected.bed"
cmp "$fixture/expected.bed" "$result/overlap_bedtools.bed"
printf 'keep existing run\n' > "$result/sentinel"
if SLURM_SUBMIT_DIR="$repo" SLURM_JOB_ID=12345 bash "$fixture/spool/slurm_script"; then
  echo 'ERROR: existing SLURM output directory was reused' >&2
  exit 1
fi
grep -Fx 'keep existing run' "$result/sentinel"
grep -Fx 'keep interactive output' "$stage/output/interactive/overlap_bedtools.bed"
env -u SLURM_SUBMIT_DIR -u SLURM_JOB_ID bash "$stage/scripts/BED_overlap.sh"
grep -Fx 'Unix exact-coordinate overlap line count: 1' "$stage/output/local/comparison_summary.txt"
if env -u SLURM_SUBMIT_DIR -u SLURM_JOB_ID bash "$stage/scripts/BED_overlap.sh"; then
  echo 'ERROR: existing local output directory was reused' >&2
  exit 1
fi
echo 'PASS: spool path, local fallback, overlap semantics, and overwrite safeguards'
