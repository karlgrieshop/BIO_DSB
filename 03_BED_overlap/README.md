# BED overlap: Unix and bedtools

This workshop compares indel features from two *Drosophila melanogaster*
populations using a Unix comparison and `bedtools intersect`.
It is adapted from
[BED_overlap](https://github.com/karlgrieshop/BED_overlap), originally written
by Karl Grieshop for University of East Anglia BIO-7051B, Session 2.
The source is distributed under the MIT License; the license notice is included
in [LICENSE](LICENSE).

## Learning objectives

- Explore the BED format and inspect genomic intervals in IGV.
- Compare an ad-hoc Unix overlap method with standardised genome arithmetic.
- Explain overlap definitions, interval coordinates, and result differences.
- Record a reproducible analysis and submit it through SLURM on the UEA HPC.

## Prerequisites

Before starting, complete the course onboarding and Session 1 materials,
including command-line basics, SSH keys, and HPC access:

- [Bioinformatics onboarding](../00_Bioinformatics_Onboarding/README.md)
- [BEDTools documentation](https://bedtools.readthedocs.io/en/latest/content/tools/intersect.html)
- [IGV desktop or web application](https://igv.org/)

You will need:

- Bash and standard Unix tools (`awk`, `sort`, `sha256sum`, `wc`)
- `bedtools` locally or loaded as a module on the HPC
- IGV desktop or the [IGV web application](https://igv.org/app/)
- A UEA HPC account and SSH access for the workshop HPC workflow
- A browser or Git client for this repository

## Inputs and overlap definition

The workshop uses these shared inputs:

| File | Meaning |
|---|---|
| `DPure_indels_mask.bed` | Indel features from the D population |
| `LPure_indels_mask.bed` | Indel features from the L population |

The four-column BED examples in this workshop contain chromosome, 0-based
start, 0-based end, and feature ID. BED coordinates use a half-open interval
`[start, end)`. Feature IDs are in the fourth column.

> **Coordinate interpretation:** The supplied Unix implementation deliberately
> means exact matches on chromosome, start, and end. `bedtools intersect`
> means any coordinate overlap by default. These are not necessarily the same
> definition, so a difference is scientifically informative rather than an
> assumption of one method's failure.

## Set up paths

Run repository commands from the repository root, for example:

```bash
cd /path/to/BIO_DSB
mkdir -p 03_BED_overlap/data 03_BED_overlap/output 03_BED_overlap/logs
```

The scripts expect the two input files at:

```text
03_BED_overlap/data/DPure_indels_mask.bed
03_BED_overlap/data/LPure_indels_mask.bed
```

BED inputs and generated outputs are intentionally not tracked. Keep source
files in `data/` and use `git status` to verify that they are ignored.

### Copy inputs on the UEA HPC

Log in and copy the workshop files into the repository copy:

```bash
ssh <abc12xyz>@hali.uea.ac.uk
interactive-bio-ds
cp /gpfs/data/BIO-DSB/Session2/*.bed ~/scratch/BIO_DSB/03_BED_overlap/data/
```

The repository location `~/scratch/BIO_DSB` is an assumption; if your clone is
elsewhere, replace it consistently in all commands.

### Transfer inputs to a local workspace

From a local terminal:

```bash
scp 'abc12xyz@hali.uea.ac.uk:~/scratch/BIO_DSB/03_BED_overlap/data/*.bed' \
  /path/to/BIO_DSB/03_BED_overlap/data/
```

You will be prompted interactively for the UEA password. Do not place a password
or access token in a script or Markdown file.

## 1. Inspect the BED files

```bash
cd /path/to/BIO_DSB
head -n 10 03_BED_overlap/data/DPure_indels_mask.bed
head -n 10 03_BED_overlap/data/LPure_indels_mask.bed
```

A typical BED line is:

```text
2L	9600	9623	2L:9611
2L	16903	17128	2L:17004
2L	18035	18058	2L:18046
```

For a one-line field summary:

```bash
awk 'BEGIN{FS="\t"} {print $1, $2, $3, $4}' \
  03_BED_overlap/data/DPure_indels_mask.bed | head
```

## 2. Inspect tracks in IGV

1. Start IGV desktop or open the IGV web application.
2. Set the reference genome to *D. melanogaster* assembly **dm6/BDGP6**.
3. Load `DPure_indels_mask.bed` and `LPure_indels_mask.bed` as separate tracks.
4. Zoom into several regions and compare interval boundaries.
5. If IGV reports coordinate or chromosome mismatches, verify that both BED
   files and the dm6 assembly use the same reference build.

## 3. Develop a Unix comparison

First try developing your own method with tools such as `awk`, `sort`, `grep`,
and `uniq`. Decide whether overlap means identical coordinates or any shared
bases. Test your method on a few hand-checked intervals, including a partial
overlap and an interval touching another only at its end. Document and count
what it returns, including how it handles multiple matches.

<details>
<summary>Example: exact-coordinate Unix comparison</summary>

This example sorts both BED files and prints each D-population feature whose
chromosome, start, and end match an L-population feature exactly. It is not a
general interval-overlap method. The example uses its own output directory;
`noclobber` prevents it from overwriting files on a rerun.

```bash
mkdir -p 03_BED_overlap/output/interactive
set -o noclobber
LC_ALL=C sort -k1,1 -k2,2n -k3,3n \
  03_BED_overlap/data/DPure_indels_mask.bed \
  > 03_BED_overlap/output/interactive/sorted_D.bed
LC_ALL=C sort -k1,1 -k2,2n -k3,3n \
  03_BED_overlap/data/LPure_indels_mask.bed \
  > 03_BED_overlap/output/interactive/sorted_L.bed

awk 'BEGIN{FS=OFS="\t"} \
  NR==FNR {key=$1 FS $2 FS $3; seen[key]=1; next} \
  seen[$1 FS $2 FS $3]' \
  03_BED_overlap/output/interactive/sorted_L.bed \
  03_BED_overlap/output/interactive/sorted_D.bed \
  > 03_BED_overlap/output/interactive/overlap_unix.bed

wc -l 03_BED_overlap/output/interactive/overlap_unix.bed
```

Document this pipeline because the overlap definition is part of the scientific
method. It is exact-coordinate matching, not partial or minimum-fraction
overlap. The supplied SLURM script uses this example; replace its Unix section
if you want to run your own tested method instead.

</details>

## 4. Run bedtools

Load bedtools on the HPC:

```bash
module load bedtools
bedtools --version
bedtools intersect --help
```

Run the default interval-overlap method:

```bash
set -o noclobber
bedtools intersect \
  -a 03_BED_overlap/output/interactive/sorted_D.bed \
  -b 03_BED_overlap/output/interactive/sorted_L.bed \
  > 03_BED_overlap/output/interactive/overlap_bedtools.bed

wc -l 03_BED_overlap/output/interactive/overlap_bedtools.bed
```

The commands above use the sorted inputs from the example. If you used your
own method, prepare those files or replace the paths. Keep `noclobber` enabled
when writing output; it prevents replacing existing files. Start a new named
output directory for another interactive run.

By default, bedtools reports the **intersection coordinates**, clipped to the
overlapping portion, once per overlapping A–B pair. One D feature overlapping
multiple L features can therefore produce multiple lines. The Unix example
instead reports each matching D input row once, with its original coordinates.
Neither default bedtools line counts nor its clipped intervals should be
interpreted as unique D features. The `-u` option counts D input rows, not
deduplicated coordinate identities if the input itself has duplicate rows.
Boundary-touching half-open intervals do not overlap.

Useful bedtools variants:

```bash
# D input rows with at least one overlap, each reported once
bedtools intersect -a 03_BED_overlap/output/interactive/sorted_D.bed \
  -b 03_BED_overlap/output/interactive/sorted_L.bed -u | wc -l

# D features with no overlap
bedtools intersect -a 03_BED_overlap/output/interactive/sorted_D.bed \
  -b 03_BED_overlap/output/interactive/sorted_L.bed -v | wc -l

# At least 50% reciprocal overlap
bedtools intersect -a 03_BED_overlap/output/interactive/sorted_D.bed \
  -b 03_BED_overlap/output/interactive/sorted_L.bed -f 0.5 -r | wc -l
```

Keep the default output for the main comparison. Only use `-f` and `-r` if that
stricter reciprocal-overlap definition is stated explicitly in your report.

## 5. Submit the SLURM workflow

The tracked entry script is
[`scripts/BED_overlap.sh`](scripts/BED_overlap.sh). It:

- derives repository-relative input and output paths
- loads `bedtools` when available as a module
- sorts both BED files
- runs the exact-coordinate Unix method
- runs default `bedtools intersect`
- writes a summary with input counts and software provenance

Review the script and its configuration section before submission. Create log
directories and submit from the repository root:

```bash
mkdir -p 03_BED_overlap/output 03_BED_overlap/logs
sbatch 03_BED_overlap/scripts/BED_overlap.sh
squeue -u <abc12xyz>
# Once the job finishes, replace <job-id> with the ID returned by sbatch:
tail -n 20 03_BED_overlap/output/slurm-<job-id>/comparison_summary.txt
```

Submission **must** be from the repository root: SLURM provides that location
as `SLURM_SUBMIT_DIR`; the batch script itself may be executed from a SLURM
spool copy. Each job writes to `output/slurm-<job-id>/`, separate from
`output/interactive/`. For a local test, `bash
03_BED_overlap/scripts/BED_overlap.sh` uses the script's location and writes
to `output/local/`. The script refuses to reuse an existing run directory,
including after a failed run. Preserve existing results and use a new job or
move a local run aside before rerunning. SLURM opens its log files before the
script starts, so create `logs/` before submission.

The script requests one node, one task, two CPUs, 4 GB memory, and one hour on
the `bio-ds` partition. It does not choose a compute node. The log settings
use `<repository>/03_BED_overlap/logs/%x-%j.out` and `.err`. The mail settings
are commented out so no email address is assumed. SLURM appends to existing
logs instead of truncating them.

Do not submit multiple times while diagnosing an earlier job. Preserve failed
logs and inspect the exact missing input, module, partition, or output error
before any replacement submission.

To verify locally without the course data or SLURM, run
`bash 03_BED_overlap/tests/test_workflow.sh` from the repository root with
bedtools installed. This creates and removes an isolated synthetic fixture in
`output/`, testing spool-copy path resolution, local fallback, overlap
semantics, and refusal to overwrite.

## 6. Record findings

Document at least:

1. **Methods:** exact Unix coordinate matching and bedtools interval overlap.
2. **Universe:** the two input file names and the D-as-`-a` / L-as-`-b`
   direction.
3. **Results:** line counts for Unix, default bedtools, unique D features,
   and no-overlap D features if calculated.
4. **Comparison:** whether the counts match and, if not, the coordinate
   definition that explains the difference.
5. **Reproducibility:** software versions, sorting rules, and the SLURM script
   used.

Counts and methods should be reported separately; no fixed expected answer is
imposed because overlap is defined by the chosen rule and because the source
BED files are not stored in this repository.

## 7. Optional version control

If this is a class exercise, review your changes before recording your report
in your own clone:

```bash
git add 03_BED_overlap/report.md
git diff --cached --stat
git commit -m "Complete BED overlap workshop"
```

Create `report.md` first. Push only to a remote and branch you own or have
permission to update, according to your course's GitHub instructions. Do not
commit the BED input or generated output files.

## Attribution and license

Adapted from Karl Grieshop's
[BED_overlap repository](https://github.com/karlgrieshop/BED_overlap).
The original README and SLURM workflow are retained in adapted form.
MIT License text is reproduced in [LICENSE](LICENSE). Copyright remains with
the original author.
