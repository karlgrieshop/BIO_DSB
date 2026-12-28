# Group project ideas

[Group projects](README.md) | [Module home](../README.md)

These ideas are taken from a previous BIO-7051B group-project assessment brief.
They are starting points, not a current assessment specification: confirm the
requirements, available datasets and feasibility with the teaching team.
The brief emphasises **reproducibility**.

## BED overlap

- **Unique indels:** Find indels unique to each population rather than
  overlapping between populations.
- **Characterisation:** Describe unique or overlapping indels beyond their
  counts, for example by size or chromosomal location.
- **Chromosomal distribution:** Are chromosomes X, 2 or 3 enriched for
  proportionally more indels, unique indels or overlapping indels than
  expected by chance?

## Read mapping

- **Automation:** Solve the read-mapping exercise across all 22 divergent
  datasets mentioned in the brief, using loops or scripts to make the process
  more automated and reproducible than running each dataset manually.
- **Denisovan sex:** Investigate the biological sex of the Denisovan individual
  sequenced from a small bone fragment. The brief points to
  [ENA project ERP001519](https://www.ebi.ac.uk/ena/browser/view/ERP001519)
  and suggests using a few of the available FASTQ files.
- **Contamination:** Determine the source of non-human contamination in the
  exercise datasets.

Check that the exercise datasets and the historical file counts are still
available before planning these projects.

## RNA-seq

- **Pipeline development:** Convert the FASTQ-to-read-count pipeline
  into a [Nextflow](https://www.nextflow.io/rna-seq-pipeline.html) or
  [Snakemake](https://snakemake.github.io/snakemake-workflow-catalog/docs/workflows/snakemake-workflows/rna-seq-star-deseq2.html)
  workflow. As extensions, compare read counts and differential-expression
  results with the original pipeline.
- **Outliers:** Inspect sample PCA, investigate any potential outliers, then
  compare results with and without the selected samples. Document the reasons
  for any exclusion.
- **Data visualisation:** Develop plots representing the results, using the
  earlier tutorial's plotting material and published figures as inspiration.
- **Chromosomal distribution:** Investigate whether differentially expressed
  genes occur more often on X, 2 or 3 than expected by chance. The brief notes
  that chromosome 2 was manipulated in the original experiment. Define an
  appropriate tested-gene background before interpreting enrichment.

## Phylogenetics

- **Mitochondrial phylogeny:** Choose a clade with roughly 5–10 species, such
  as great apes, bears, big cats or horses. Download complete mitochondrial
  genomes and use them to infer a phylogeny of the chosen species.

## Metagenomics

- **Compare binning methods:** Compare MetaBAT2, SemiBin2 and refined bins;
  investigate alternative parameters and how bin quality is assessed. The
  [optional plotting material](../07_Metagenomics_i/Optional_Plotting/)
  provides a starting point for visualisation.
- **Long reads:** Investigate whether integrating long-read Oxford Nanopore
  data improves binning. The brief suggests combining reads and assembly
  contigs and provides a [data link](https://shorturl.at/BjCHo).
- **Environmental samples:** Compare bins across three garden samples from a
  research dataset provided in the brief: [data link](https://shorturl.at/VZtAJ).

Confirm access to the linked datasets, and agree the analysis and quality
criteria with the teaching team before starting.
