# Biostatistics basics: an optional reference

[Module home](../README.md)

This short reference complements the introductory lecture. It is not a
workshop or required pre-work; use the sections you need, and ask for help if
the notation or code is unfamiliar. It connects the
[Grieshop Lab R resources](https://github.com/karlgrieshop/Lab_resources/tree/e35c4f431ff13fcd1a045ab52096b57258d2edf1/R)
to the module's emphasis on biological questions, computational thinking,
reproducibility and critical interpretation. The lab material is research
oriented and includes advanced examples; it is not a prerequisite.

## From a question to data

Start with a biological question and a study design. What is measured, in
which units, and what is the independent biological replicate? An individual,
a sample from that individual, and repeated measurements from the same sample
are not automatically independent replicates. Record how samples were
collected, assigned, processed, excluded and labelled. A data table often has
one row per observation and one column per variable; check that each row
really represents the unit you intend to analyse.

Before testing a hypothesis, inspect missing values and sample sizes, plot the
observations, and think about possible batch effects, pairing and confounding.
Use a figure and a summary that reflect the data and the biological question.
Association alone does not establish causation.

## Estimation and uncertainty

An estimate, such as a difference between two group means, describes the
observed data. A confidence interval expresses uncertainty under the
assumptions of its method; a 95% confidence procedure has 95% long-run
coverage under repeated sampling, not a 95% probability that a fixed
parameter lies in a particular computed interval. A small p-value is evidence
against a specified null model, **not** the probability that the null
hypothesis is true or a measure of biological importance. Consider effect
size, uncertainty, assumptions, sample size and experimental design together.

Genomics often tests thousands of features. Multiple-testing adjustment, such
as Benjamini–Hochberg, addresses a different question from an unadjusted
p-value: state the tested set, filtering and adjustment method. An enrichment
analysis also needs an appropriate background universe (for example, genes
that could actually have been detected and tested), not simply every gene in
a genome. Report the relevant counts and denominators.

## Trying a small example in R

The optional [basic R example](biostats_example.R) uses **simulated** biological
replicate measurements and base R, with no extra packages or data files. It
illustrates inspecting, plotting and summarising data, estimating a difference
and using a simple statistical test. It is not evidence about real organisms.

Install [R](https://cran.r-project.org/) and, if you wish,
[RStudio Desktop](https://posit.co/download/rstudio-desktop/). Open the script
in RStudio and run selected lines with Ctrl+Enter (Windows/Linux) or
Cmd+Enter (macOS); inspect each result before continuing. Alternatively,
run `Rscript 00_Biostats_basics/biostats_example.R` from the repository root.
The example opens a plot on an interactive device; in non-interactive R, a
plot file may be created in the working directory.

## Further examples from the lab

These are optional, more detailed resources; follow their own dependency
instructions. They include simulated and research-specific examples, not
validated recipes for every experimental design.

- [Data wrangling](https://github.com/karlgrieshop/Lab_resources/blob/e35c4f431ff13fcd1a045ab52096b57258d2edf1/R/Data_wrangling.R)
  and [plotting](https://github.com/karlgrieshop/Lab_resources/blob/e35c4f431ff13fcd1a045ab52096b57258d2edf1/R/Plotting_figures.R).
- [Fisher's exact test and enrichment](https://github.com/karlgrieshop/Lab_resources/blob/e35c4f431ff13fcd1a045ab52096b57258d2edf1/R/Fisher%27s_exact_test.R):
  check the background and the test's alternative hypothesis. The example
  uses a two-sided test despite a comment mentioning `greater`.
- [Permutation and bootstrap examples](https://github.com/karlgrieshop/Lab_resources/blob/e35c4f431ff13fcd1a045ab52096b57258d2edf1/R/Permutation_and_bootstrapping.R):
  the resampling scheme must match the independent or paired design.
- [Linear and mixed-model references](https://github.com/karlgrieshop/Lab_resources/tree/e35c4f431ff13fcd1a045ab52096b57258d2edf1/R/stats)
  for those who want to go further.

For reproducible work, keep the input data and metadata traceable, save code
and package versions, use a seed for random simulations, and document the
choices needed to rerun an analysis. Do not upload sensitive data or secrets.
