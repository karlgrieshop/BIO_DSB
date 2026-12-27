# ============================================================
# Data Wrangling in R
# ============================================================
# Type     : Example script
# Purpose  : Teach common data-manipulation tasks using the
#            tidyverse (dplyr + tidyr).  All data are created
#            in-script so no external files are needed.
#
# Packages : tidyverse  (install with: install.packages("tidyverse"))
#
# Usage    : Source this file or run it line-by-line in RStudio.
#            From the module root, source("00_Biostats_basics/Data_wrangling.R").
# ============================================================

library(tidyverse)   # loads dplyr, tidyr, ggplot2, readr, etc.

#____ Create toy dataset ----

# We build a small data frame that mimics a gene-expression
# or phenotype table you might encounter in the lab.
# Each row is one individual (or gene); columns are metadata
# and measured values.

set.seed(42)   # make random numbers reproducible

gene_data <- tibble(
  gene_id   = paste0("gene_", 1:20),
  sex_bias  = sample(c("male", "female", "unbiased"), 20, replace = TRUE),
  tissue    = sample(c("gonad", "soma"), 20, replace = TRUE),
  expr_A    = round(rnorm(20, mean = 10, sd = 3), 2),   # expression in condition A
  expr_B    = round(rnorm(20, mean = 12, sd = 4), 2),   # expression in condition B
  is_candidate = sample(c(TRUE, FALSE), 20, replace = TRUE)
)

# Always inspect a new data frame first
print(gene_data)
glimpse(gene_data)   # compact summary of column types


#____ Filtering rows ----

# Keep only male-biased genes in gonad tissue
male_gonad <- gene_data |>
  filter(sex_bias == "male", tissue == "gonad")

cat("\nMale-biased gonad genes:\n")
print(male_gonad)

# Keep candidate genes with expression in condition A > 10
high_cand <- gene_data |>
  filter(is_candidate == TRUE, expr_A > 10)

cat("\nHigh-expression candidates (expr_A > 10):\n")
print(high_cand)


#____ Selecting and renaming columns ----

# Reduce to a tidy, analysis-ready table
tidy_data <- gene_data |>
  select(gene_id, sex_bias, expr_A, expr_B) |>   # keep only needed columns
  rename(condition_A = expr_A,                    # clearer names
         condition_B = expr_B)

print(tidy_data)


#____ Mutating – creating new columns ----

# Create a difference and a mean for each row
gene_data <- gene_data |>
  mutate(
    change      = expr_B - expr_A,              # condition B minus A
    mean_expr   = (expr_A + expr_B) / 2         # average expression
  )

cat("\nData with new columns:\n")
glimpse(gene_data)


#____ Summarising – group statistics ----

# Mean expression per sex-bias category
summary_by_bias <- gene_data |>
  group_by(sex_bias) |>
  summarise(
    n          = n(),
    mean_A     = mean(expr_A),
    mean_B     = mean(expr_B),
    mean_change = mean(change),
    .groups    = "drop"         # ungroup after summarise
  )

cat("\nSummary by sex-bias:\n")
print(summary_by_bias)

# Two-level grouping: sex_bias x tissue
summary_2way <- gene_data |>
  group_by(sex_bias, tissue) |>
  summarise(n = n(), mean_change = mean(change), .groups = "drop")

cat("\nTwo-way summary:\n")
print(summary_2way)


#____ Reshaping – pivot_longer / pivot_wider ----

# Wide to long: useful for plotting both conditions together
gene_long <- gene_data |>
  select(gene_id, sex_bias, expr_A, expr_B) |>
  pivot_longer(
    cols      = c(expr_A, expr_B),   # columns to collapse
    names_to  = "condition",          # new factor column
    values_to = "expression"          # new value column
  )

cat("\nLong-format data (first 10 rows):\n")
print(head(gene_long, 10))

# Long back to wide
gene_wide <- gene_long |>
  pivot_wider(names_from = "condition", values_from = "expression")

cat("\nBack to wide format:\n")
print(head(gene_wide, 5))


#____ Joining data frames ----

# Create a small annotation table
annotation <- tibble(
  gene_id     = paste0("gene_", c(1, 3, 5, 7, 9)),
  description = c("ribosomal protein",
                  "heat-shock factor",
                  "cytochrome oxidase",
                  "vitellogenin",
                  "odorant receptor")
)

# Left join: keep all rows from gene_data, add annotation where available
annotated <- gene_data |>
  left_join(annotation, by = "gene_id")

cat("\nAnnotated data (showing gene_id + description):\n")
annotated |> select(gene_id, sex_bias, description) |> print()


#____ Sorting and slicing ----

# Top 5 genes by absolute difference between conditions
top5 <- gene_data |>
  arrange(desc(abs(change))) |>   # sort descending
  slice_head(n = 5) |>
  select(gene_id, sex_bias, change)

cat("\nTop 5 genes by absolute difference:\n")
print(top5)


#____ String operations with dplyr + stringr ----

# Create a label combining gene_id and sex_bias, then search with str_detect
gene_data <- gene_data |>
  mutate(label = paste0(gene_id, "_", sex_bias))

# Filter genes whose ID contains "1" (e.g., gene_1, gene_10 ...)
genes_with_1 <- gene_data |>
  filter(str_detect(gene_id, "1")) |>
  select(gene_id, label)

cat("\nGenes whose ID contains '1':\n")
print(genes_with_1)


#____ Saving results ----

# Use relative or project-relative paths – never hard-code /Users/...
# Uncomment the line below to actually write the file:
# write_csv(gene_data, "data/gene_data_processed.csv")


cat("\n--- Data_wrangling.R completed successfully ---\n")
