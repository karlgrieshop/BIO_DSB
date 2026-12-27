# Biostatistics basics: an optional R reference

[Module home](../README.md)

> **Not assessed:** None of the content in `00_Biostats_basics/` will be on
> the module's final test. This is not a workshop or required pre-work.
> It is a resource to return to in future when you need to explore basic
> biostatistics and data visualisation in R.

The examples are adapted from the
[lab's R resources](https://github.com/karlgrieshop/Lab_resources/tree/e35c4f431ff13fcd1a045ab52096b57258d2edf1/R).
Use the topics you need rather than working through everything in order.
The scripts use simulated data; their methods and assumptions are examples,
not universal recipes for real biological studies.

## Find an example

| Topic | Script | What it covers |
|---|---|---|
| Data handling | [Data wrangling](Data_wrangling.R) | Filter, join, reshape and summarise tables; optional FlyBase ID mapping |
| Visualisation | [Bar, box and violin plots](tierA_bar_boxviolin.R) | Compare counts and distributions |
| Visualisation | [Scatter plot](tierA_scatter_ellipse.R) | Compare two measurements with a 1:1 line and data ellipses |
| Visualisation | [Volcano plot](tierA_volcano.R) | Display simulated effect sizes and unadjusted p-values |
| Statistical tests | [Fisher's exact test](Fisher's_exact_test.R) | Contingency tables and gene-set enrichment |
| Statistical tests | [Permutation and bootstrap](Permutation_and_bootstrapping.R) | Independent and paired permutation tests; independent-group bootstrap intervals |
| Modelling | [Linear and mixed models](simple_intro_to_lm_glm_and_lme4.R) | Simulated counts, `lm`, Poisson `glm`, and an observation-level random-effect model |

## Getting started

Install [R](https://cran.r-project.org/) and, optionally,
[RStudio Desktop](https://posit.co/download/rstudio-desktop/). Install packages
once, in an R console, if they are not already available:

```r
install.packages(c("tidyverse", "car", "lme4"))
```

The modelling example needs `car` and `lme4`; the others use `tidyverse`.
Open an `.R` file in RStudio and run it in sections using Ctrl+Enter
(Windows/Linux) or Cmd+Enter (macOS). Inspect the code and output as you go.
The scripts use base R's `|>` pipe, requiring R 4.1 or later. Some plotting
features may require a recent ggplot2.

The examples generate their own toy data. The optional FlyBase mapping section
of `Data_wrangling.R` additionally needs a local, matching *Drosophila* GTF
file; it is skipped if the configured file is absent. Commented-out
save commands write files only if you choose to enable them: check your working
directory and avoid overwriting existing results.

## Choosing and interpreting an analysis

Begin with the biological question, the independent biological replicate,
the measurement units, and the study design. Explore missing values, sample
sizes, distributions, pairing, confounding and batch effects before testing.
Report an effect size and uncertainty alongside any p-value; a p-value is not
the probability that the null hypothesis is true or a measure of biological
importance. A 95% confidence procedure has 95% long-run coverage under its
assumptions, not a 95% probability that a fixed parameter lies in a particular
computed interval.

For enrichment, define the universe of features that could actually have been
tested and report the relevant counts and denominators. For many tests, state
the tested set, filters and multiple-testing adjustment. Resampling must
respect the experimental design, including pairing and exchangeability.
Preserve inputs, metadata, code, software versions and random seeds.

### Important limitations of these examples

- **Data wrangling:** normally distributed toy expression can be negative, so
  the illustrative log ratio may produce `NaN`. Check positivity and the
  measurement scale before calculating ratios in real data.
- **Fisher's test:** the example uses a two-sided test despite a historical
  comment about `greater`. Its multiple-category example rounds p-values
  *before* Benjamini–Hochberg adjustment; for real work, adjust unrounded
  p-values. `TestEnrichment` assumes unique candidate IDs are a subset of a
  unique, appropriate background.
- **Resampling:** the reported group difference follows the order in which
  groups appear in the data, which may not match the comparison label. These
  Monte Carlo p-values can be reported as zero when no simulated statistic is
  as extreme; they are estimates with finite simulation precision. The
  independent-group bootstrap example should not be used with singleton groups.
- **Models:** the mixed-model example can produce a singular fit; its original
  mixed-model overdispersion calculation was invalid and has been disabled.
  Model choice and diagnostics require care; an AIC difference is not a
  significance test.
- **Plots:** the scatter ellipses describe the distribution of observations,
  not confidence intervals for group means. The volcano plot uses raw,
  unadjusted p-values, and its simulated class labels are not tied to the
  simulated effect sizes.

Ask for statistical advice when adapting an example to your own data.
