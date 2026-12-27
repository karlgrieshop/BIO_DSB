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
| Data handling | [Data wrangling](Data_wrangling.R) | Filter, join, reshape and summarise tables |
| Visualisation | [Bar, box and violin plots](tierA_bar_boxviolin.R) | Compare counts and distributions |
| Visualisation | [Scatter plot](tierA_scatter_ellipse.R) | Compare two measurements with a 1:1 line and data ellipses |
| Modelling | [Linear and mixed models](simple_intro_to_lm_glm_and_lme4.R) | Simulated data, `lm`, `glm`, `lmer`, `glmer` and approximate dispersion checks |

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

The examples generate their own toy data. Commented-out save commands write
files only if you choose to enable them: check your working directory and avoid
overwriting existing results.

## Choosing and interpreting an analysis

Begin with the biological question, the independent biological replicate,
the measurement units, and the study design. Explore missing values, sample
sizes, distributions, pairing, confounding and batch effects before testing.
Report an effect size and uncertainty alongside any p-value; a p-value is not
the probability that the null hypothesis is true or a measure of biological
importance. A 95% confidence procedure has 95% long-run coverage under its
assumptions, not a 95% probability that a fixed parameter lies in a particular
computed interval.

Preserve inputs, metadata, code, software versions and random seeds.

### Important limitations of these examples

- **Models:** the GLM example uses residual deviance divided by residual
  degrees of freedom. The GLMM example uses the Pearson residual sum of
  squares divided by residual degrees of freedom. Both are approximate
  screening checks, not formal tests; the GLMM check uses conditional residuals
  and is especially limited with observation-level random effects. A ratio
  substantially above 1 can suggest overdispersion, but does not identify its
  cause. The simulated GLMM can also produce a singular fit. An AIC difference
  is not a significance test.
- **Plots:** the scatter ellipses describe the distribution of observations,
  not confidence intervals for group means.

Ask for statistical advice when adapting an example to your own data.
