# 07. Metagenomics (Shotgun)

[Module home](../README.md)

This notebook integrates Lisa Crossman's `Metagenomics_shotgun_tutorial`
material into the BIO-7051B repository. The original tutorial, scripts,
examples and data are retained for the staged workflow below.

**Attribution:** Lisa Crossman (LCrossman), 2025. See [LICENSE](LICENSE).
The source is distributed under the MIT License, including the copyright and
permission notice.

**Tutorial PDF:** [Metagenomics_tutorial.pdf](Metagenomics_tutorial.pdf)

## Learning objectives

- trace the workflow from paired-end Illumina reads and a supplied assembly to bins;
- calculate contig coverage and bin contigs into metagenome-assembled genomes;
- assess bin completeness and contamination;
- assign microbial taxa to bins;
- understand limitations of binning and taxonomic classification.

## Repository layout

```text
07_Metagenomics_i/
├── RawData/CommunityScaffolds.fasta
├── ReadAligns/readalign_bam_and_sort.sh
├── Binning/
│   ├── binning_workflow.sh
│   ├── ML_binning_workflow.sh
│   ├── CommunityScaffolds_assembly.gfa
│   ├── metabat_suite.yaml
│   ├── semibin_suite.yaml
│   └── scripts/
├── CheckQual/checkm_quality.sh
├── Classify/taxa_classify_bins.sh
├── Optional_Plotting/
└── LICENSE
```

## Prerequisites

This workflow is designed for the University of East Anglia HPC environment.
It requires:

- an HPC account, Bash, SLURM and access to the `bio-ds` partition/QoS;
- Bowtie2 and SAMtools for read alignment;
- MetaBAT2, binSPreader and Python dependencies for rule-based binning;
- SemiBin2 for machine-learning binning;
- CheckM, its reference database and sufficient local storage;
- Kraken2 and Bracken, plus a compatible Kraken2 database;
- R with `ggplot2` and `RColorBrewer`, for plotting.

The supplied assembly is [RawData/CommunityScaffolds.fasta](RawData/CommunityScaffolds.fasta).
The paired-end reads are **not included**:

- `EDME200007170-1a_HCYHVDSXY_L2_1.fq.gz`
- `EDME200007170-1a_HCYHVDSXY_L2_2.fq.gz`

The source README and scripts contain conflicting historical paths, including
`BIO-DBS` versus `BIO-DSB` and `MG_workflow_2026` versus
`MG_workshop_2026`. **Do not assume any is valid**: confirm the reads,
preinstalled environments, databases and paths with the course team and
update the working copies of the scripts. The assembly was produced with
MEGAHIT; assembly itself is not performed here.

The conda environment definitions are:

- [Binning/metabat_suite.yaml](Binning/metabat_suite.yaml)
- [Binning/semibin_suite.yaml](Binning/semibin_suite.yaml)
- [CheckQual/checkm_quality_env.yaml](CheckQual/checkm_quality_env.yaml)
- [Classify/classify_env.yaml](Classify/classify_env.yaml)

## Safety and preparation

The scripts are preserved as supplied, **not ready-to-submit templates**. Review
and edit working copies before use, particularly paths, resources, module
names, `#SBATCH` partition/QoS and the email placeholder. No HPC execution has
been verified.

- `Binning/binning_workflow.sh` removes the mamba environment named `unpackenv`;
  `Classify/taxa_classify_bins.sh` removes `unpack-env`. These names may refer
  to existing environments. Remove or replace those commands in working copies
  and configure a suitable environment without deleting anyone's work.
  Classification also installs `parallel` into the activated environment;
  verify it is writable and appropriate, or use a prepared environment.
- `CheckQual/checkm_quality.sh` runs `gunzip` on files in the original
  SemiBin output directory, removing the compressed originals on success.
  Point the script at an isolated copy of those files or change the working
  copy to decompress into a separate directory before running. Keep original
  outputs intact.
- Scripts copy, rename, delete, or write files without guarding against existing
  files; CheckM also merges bin files from different methods into one directory,
  where matching filenames can overwrite each other. Use fresh directories,
  check names for collisions and preserve previous results. Alignment removes
  `Community_aligned.bam` after sorting.

The hard-coded paths expect `$HOME/scratch/Metagenomics_shotgun_tutorial/`.
From the repository root **on the HPC**, create a new working copy only if the
destination does not already exist. `mkdir` fails if it exists, avoiding
nesting or overwriting; if copying fails, inspect the partial directory before
removing or reusing it:

```bash
mkdir -p "$HOME/scratch"
dest="$HOME/scratch/Metagenomics_shotgun_tutorial"
if mkdir "$dest"; then
    cp -R 07_Metagenomics_i/. "$dest/"
else
    echo "Destination exists or cannot be created; nothing copied: $dest" >&2
fi
```

SLURM opens log files **before** the job starts. If keeping the supplied
`#SBATCH -o` and `-e` paths, create all of these directories before any
submission (`%u` expands to the submitting user):

```bash
logroot="/gpfs/home/$(id -un)/scratch/Data/Metagenomics_tutorial"
for stage in ReadAligns Binning MLBinning CheckQual Classify; do
    mkdir -p "$logroot/$stage/Output_Messages" "$logroot/$stage/Error_Messages"
done
```

Confirm these are writable on your system. If changing the log paths in the
headers, create the new directories instead. The log root is separate from the
working directory. Check existing logs and outputs before re-running.

## Workflow

Commands below assume the preparation and corrections above have been made.
Each `cd` selects the exact submission working directory independently;
wait for each required stage to complete and check its outputs before the
next. Paths below are relative to the scratch working copy.

### 1. Align reads

```bash
cd "$HOME/scratch/Metagenomics_shotgun_tutorial/ReadAligns"
sbatch readalign_bam_and_sort.sh
```

The script loads Bowtie2 and SAMtools, copies and indexes the assembly and
copies matching reads into `ReadAligns/`, then aligns them. BAM outputs are
relative to the submission directory, not `OUTPUT_DIR`; use the directory
above. The intermediate unsorted BAM is removed.

Output:

```text
ReadAligns/Community_aligned.bam.sorted.bam
ReadAligns/Community_aligned.bam.sorted.bam.bai
```

### 2. Bin contigs

MetaBAT2 and BinSPreader:

```bash
cd "$HOME/scratch/Metagenomics_shotgun_tutorial/Binning"
sbatch binning_workflow.sh
```

This stage calculates contig depths from the sorted BAM, runs MetaBAT2, converts
bin FASTA files to a contig-to-bin table, and refines bins using
[Binning/CommunityScaffolds_assembly.gfa](Binning/CommunityScaffolds_assembly.gfa).
With this working directory, `depth.txt`, `binning.tsv`, the refinement log,
`result/dendrogram.png` and `refined_bins/` are under `Binning/`; MetaBAT
FASTA files and `binspreader-Rcorr/` are under `Binning/Bins/`.

`extract_fasta_bins.py` reads `ReadAligns/CommunityScaffolds.fasta`, which
exists only after the alignment script's copy step. Confirm this input, the
graph, helper dependencies (including Biopython, pandas, matplotlib and
SciPy), and the actual environment activation path before submission. The
commented environment filename `leanbinmetabat.yaml` does not match the
included `metabat_suite.yaml`; the script instead activates a historical
preinstalled environment. Pipelines in the alignment and binning scripts do
not enable `pipefail`, so check logs and expected outputs for upstream failures.

SemiBin2:

```bash
cd "$HOME/scratch/Metagenomics_shotgun_tutorial/Binning"
sbatch ML_binning_workflow.sh
```

This runs the single-sample global-environment SemiBin2 workflow against the
same assembly and sorted BAM. The result is under `Binning/semibinout/`.

Useful Python helpers are in [Binning/scripts](Binning/scripts). They convert
bin FASTA output to tabular binning, extract FASTA bins, inspect bin
distributions and calculate plotting summaries. Inspect `--help` before
running a helper locally.

### 3. Assess bin quality

```bash
cd "$HOME/scratch/Metagenomics_shotgun_tutorial/CheckQual"
sbatch checkm_quality.sh
```

The script copies bins into `CheckQual/Bins/` (it does not concatenate them),
then runs CheckM. It expects MetaBAT, refined, and SemiBin bins in the paths
shown in the script and assumes SemiBin produces `.gz` files that decompress
to `.fa`. Check these assumptions and the collision and decompression hazards
above. It requires a configured CheckM reference database and writes
`CheckQual/checkm_output/` plus `CheckQual/checkm_result.tsv` when submitted
from `CheckQual/`. Its unused `GENOME_FASTA` has a `Metgenomics` typo; its
unused FASTQ path is another historical variant.

### 4. Assign taxa

```bash
cd "$HOME/scratch/Metagenomics_shotgun_tutorial/Classify"
sbatch taxa_classify_bins.sh
```

The script classifies **all** FASTA files in `CheckQual/Bins/`; it does not
select the best-quality bins. Review CheckM results and explicitly select bins
in a separate input directory if desired, without changing the original
results. It uses a Kraken2 database and runs Bracken in genus mode. Confirm
that the database includes compatible Bracken read-length data for `-r 150`.
The classification input is bin FASTA, not the original reads; do not treat
Bracken values as direct sample read-abundance estimates.
Four parallel Kraken2 jobs each request four threads while SLURM requests eight
CPUs: adjust resources or parallelism in the working copy before submission.
`basenames.txt` is written in `Classify/`. The commented
`classifykraken.yaml` filename differs from the included `classify_env.yaml`.

Outputs are created under `Classify/output/`:

```text
Classify/output/<bin>.krak
Classify/output/<bin>.out
Classify/output/<bin>.bracken
```

### 5. Optional plotting

See [Optional_Plotting/README.md](Optional_Plotting/README.md).
The starter R script is
[Optional_Plotting/plot_metabat_statistics.R](Optional_Plotting/plot_metabat_statistics.R).
It expects `depth.txt` and `binning.tsv` in the R working directory and writes
PDF figures. The plotting code hard-codes coverage-column names derived from
`Community_aligned.bam.sorted.bam`; check these against the actual depth
table if the BAM name changes. The workflow script does not add or replace
scientific plots automatically.

## Scientific interpretation

The assembly is a scaffolded metagenome rather than a collection of
preassembled isolate genomes. A bin is therefore a computationally inferred
genome, not direct proof of a single organism. Completeness, contamination,
bin size and taxonomy should be interpreted together. Taxonomic assignments
also depend on the selected Kraken2 database and its release.

Running the scripts generates results; no derived results are supplied here.
Preserve provenance for all derived BAM, depth, bin, CheckM and Kraken/Bracken
outputs.
