# Optional metagenome binning plots

This material is starter work for the Data Visualisation and Binning Parameters
projects. Lisa Crossman's source script and infographic are retained.

The local R script is
[plot_metabat_statistics.R](plot_metabat_statistics.R).

## Prerequisites

- R or RStudio;
- R packages `ggplot2` and `RColorBrewer`;
- `depth.txt` from the MetaBAT2 depth stage;
- `binning.tsv` containing contig and bin identifiers;
- a working directory containing both input tables.

No outputs or example result tables are generated in this repository.

## Run locally

Copy the depth and binning tables into this directory, then run locally:

```bash
cd 07_Metagenomics_i/Optional_Plotting
Rscript plot_metabat_statistics.R
```

The script looks for `depth.txt` and `binning.tsv` in the current working
directory and creates PDF files there. Run it only after the MetaBAT2/HPC
workflow has produced these real outputs.

The [infographic](metagenome_binning.png) summarises assembly, read coverage,
binning and bin refinement.

