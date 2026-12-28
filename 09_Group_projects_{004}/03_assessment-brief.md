# Group-project assessment brief (draft)

[Group projects](README.md) | [BIO teamwork policy summary](04_BIO-groupwork-policy.md)

> **Draft document:** The text below is transcribed from
> *Group projects - Assessment Brief - BIO-7051B.docx*. Its dates, weighting,
> project details and instructions have **not** been confirmed for the current
> year. Do not treat it as the final assessment specification; check current
> details with the teaching team. The project ideas below, including the
> polar-bear idea, are reproduced for completeness and are not necessarily
> part of this year's module; see the [current ideas page](00-group_project_ideas.md).

---

# Assessment Brief

BIO-7051B Group projects {004}

| | |
|---|---|
| Module code | BIO-7051B |
| Formative/Summative | Summative |
| Item number | 004 |
| Item title | Group projects |
| Weighting | 50% of total mark for the module |

## Submission format

The final commit/push to a GitHub repository containing your group's project
must occur before the end of day, Friday 12 March 2027 (at 11:59 PM). You must
add GitHub user karlgrieshop to the repo as a Collaborator. Your module
organiser, Karl Grieshop, will not consider any of the work committed to your
repo after Friday 12 March 2027 (at 11:59 PM).

| | |
|---|---|
| Submission date | Friday 12 March 2027 (at 11:59 PM) |
| Format | Private GitHub repo (Collaborator = karlgrieshop). |
| README | Organised, logical, stated purpose matches repo. |
| (Sub-)directories | Logically organised, match README. |
| Scripts | Apparently functional (with minor adjustments ok). |
| Annotations | In-line and other notes required for understanding. |
| Are figures expected? | Likely, yes, as hard-copy outputs in repo. |
| Are tables expected? | Possibly, again, hard-copy outputs in repo |

## Assessment description

Take one of the Group Project ideas from one of the workshops (appended below)
or an original idea of your own (pre-approved by MO Karl Grieshop) and do it.
Team leaders should allocate different tasks (e.g. repo organization, README
content, data download, bash scripting, R scripting, code annotation, figures,
tables, etc.) to different group members to work efficiently.
Discuss with instructors to make sure your Aims are feasible within the time
constraints. Commit/push your group's project to a single GitHub repository and
add karlgrieshop as a collaborator on the repo.

### Tracking Group Engagement:

You are expected to demonstrate active, balanced participation.

Use one or more of these approaches to document participation:

- A Shared Log or Journal (e.g. Google Docs)
- GitHub Issues
- Blackboard groups (set up once groups finalised)

**This record represents evidence of your participation. Individual marks will
be prorated based on participation under the BIO Groupwork Policy.**

## Marking criteria

See Marking sheet.

## Feedback

Feedback will be provided via the Marking sheet.

## Group Project ideas

**Remember: chief marking criteria for group project is the reproducibility.**

### BED_overlap ideas:

- Unique indels: Do the opposite of "overlap." Find the unique indels between
  populations. OR
- Characterse: the unique or overlapping indels further (beyond counts, maybe
  size, or chromosomal locations). OR
- Statistical: Are some chromosomes (X, 2, 3) enriched for proportionally more
  indels, unique indels and/or overlapping indels, than expected by chance?

### Read Mapping

- Solve the read mapping exercise for all of the 22 divergent datasets
  provided for this exercise (datasetA, datasetB, datasetC, etc…). Ideally,
  do this in a more automated and reproducible way than simply running the
  exercise manually 22 times, once for each dataset. Look into the use of
  loops or bash scripts to automatically perform the same set of commands for
  every dataset in turn. OR
- Determine the biological sex of the mysterious Denisovan individual, part of
  an extinct human population, sequenced from just a tiny bone fragment found
  in a cave in Siberia. Download FASTQs from this individual from this page in
  the European Nucleotide Archive (ENA):
  <https://www.ebi.ac.uk/ena/browser/view/ERP001519>. There are 26 files
  available, but using just a few should be sugicient. Tip: use the ‘wget’
  command to download FASTQs from the ENA. OR
- Determine the source of the non-human contamination in the datasets used
  for this exercise.

### RNA-Seq

- Pipeline work: Convert the FastQProcessing/Pipeline to a
  [Nextflow pipeline](https://www.nextflow.io/rna-seq-pipeline.html) or a
  [Snakemake pipeline](https://snakemake.github.io/snakemake-workflow-catalog/docs/workflows/snakemake-workflows/rna-seq-star-deseq2.html).
- Take it further, compare outputs (e.g. are read-count TSV files correlated
  to those of FastQProcessing/Pipeline?).
- Take it further, compare analysis (e.g. do different pipelines result in
  different expression results?). OR
- Outliers: Remove outlier sample. Look at PCA among samples in R. Do any
  samples stand out? If so, try to exclude that/those sample(s) from the
  analysis and re-run. Compare results. Did they change? OR
- Data Visualisation: Plotting/ contains incomplete starting material to get
  you started with some data visualisation ideas for how to represent the
  results. See plots from Grieshop et al. 2025 for inspiration, or to see
  what they haven't done. OR
- Statistical: Analyse the chromosomal distribution of differentially
  expressed genes. Are there more on X, 2 or 3 than expected by chance? Does
  this make sense? Recall the focal manipulated chromsome of the experiment
  was Chromosome 2. OR
- Polar Bears: Try analysing real RNAseq data from polar bears using the raw
  count files and R notebooks available
  [here](https://github.com/alicegodden/polarbear). Link to paper
  [here](https://link.springer.com/article/10.1186/s13100-025-00387-4).
  You can run basic models, compare groups, and explore how gene and TE
  expression change across different environments. Try generating your own
  visualisations.

### Phylogenetics

- Infer a species phylogeny using mitochondrial DNA. Pick some clade of animals
  that have ~5-10 species in it. For example: great apes (Hominidae), bears
  (Ursidae), big cats (Panthera), horses (Equidae). Find and download complete
  mitochondrial genomes from each of the species in the clade that you have
  picked, and use these to infer a species phylogeny.

### Metagenomics

Whilst MetaBat2 is highly performant, there are newer binning programs
available, mainly using machine learning/deep learning AI, including SemiBin2

- You can compare the results from the two metagenomic binning programs (and
  also the refined bins) to see which performs the best and investigate some
  alternative parameters. You can find more about alternative parameters for
  metabat2 in the software manual documentation. You can also investigate the
  R script in Optional plotting of Metagenomics_shotgun_tutorial. The files
  depth.txt and binning.txt are generated by metabat2 during the run. OR
- Here is a link to access some long-read Oxford Nanopore data to integrate and
  see how that improves binning performance. You can use the reads directly
  in the binning process as if they are contigs from a metagenome assembly.
  You can join them together with the assembly contigs using cat.
  <https://shorturl.at/BjCHo> OR
- Here is a link to some ‘real world’ data from a professor's garden: There
  are three samples – can you find any diEerences in the bins across the
  samples? This is a research project. <https://shorturl.at/VZtAJ>
