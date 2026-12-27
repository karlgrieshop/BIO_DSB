# ============================================================
# Data Wrangling in R
# ============================================================
# Type     : Example script
# Purpose  : Teach common data-manipulation tasks using the
#            tidyverse (dplyr + tidyr).  All data are created
#            in-script. The optional GTF section needs a local file.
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

# Compute log2 fold-change (B vs A) and a pass/fail flag
gene_data <- gene_data |>
  mutate(
    log2FC      = log2(expr_B / expr_A),        # fold-change on log scale
    DE          = abs(log2FC) > 0.5,            # TRUE = differentially expressed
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
    prop_DE    = mean(DE),      # proportion differentially expressed
    .groups    = "drop"         # ungroup after summarise
  )

cat("\nSummary by sex-bias:\n")
print(summary_by_bias)

# Two-level grouping: sex_bias x tissue
summary_2way <- gene_data |>
  group_by(sex_bias, tissue) |>
  summarise(n = n(), mean_logFC = mean(log2FC), .groups = "drop")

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

# Top 5 genes by absolute log2 fold-change
top5 <- gene_data |>
  arrange(desc(abs(log2FC))) |>   # sort descending
  slice_head(n = 5) |>
  select(gene_id, sex_bias, log2FC)

cat("\nTop 5 DE genes by |log2FC|:\n")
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


# ============================================================
# Bonus: FlyBase ID -> Gene Symbol mapping (local GTF approach)
# ============================================================
# Purpose  : Show how to convert FlyBase gene IDs (e.g. FBgn0000317)
#            to readable gene symbols using a local GTF file.
#
# This pattern is common when working with Drosophila melanogaster
# data where analysis tools return FlyBase IDs but you need gene
# symbols for interpretation or plotting.
#
# Approach : Parse a local D. melanogaster GTF to build a gene_reference
#            table (FlyBaseID, Fly.Symbol, gene_biotype, chromosome, …),
#            then join analysis results against that table.  No internet
#            connection is required after the GTF is available locally.
#
# GTF path : Set DMEL_GTF to the path of a local GTF matching your data,
#            or edit GTF_PATH below. This optional section is skipped if absent.
#            A fuller snippet is available in the linked lab resources.
#
# Package  : dplyr (part of tidyverse – already loaded above)
# ============================================================

# --- 1. Set GTF path -------------------------------------------------------
# Option A: add to ~/.Renviron and restart R:
#   DMEL_GTF=/path/to/your/reference.gtf.gz
#
# Option B: edit the fallback path below.
GTF_PATH <- Sys.getenv("DMEL_GTF", unset = "")

gtf_available <- file.exists(GTF_PATH)
if (!gtf_available) {
  message(
    "GTF file not found – skipping FlyBase ID mapping section.\n",
    "  Set DMEL_GTF in ~/.Renviron or edit GTF_PATH above."
  )
}

if (gtf_available) {

  # --- 2. Helper: extract a named attribute from GTF attribute strings ----
  # Each attribute string looks like:
  #   gene_id "FBgn0000317"; gene_name "cn"; gene_biotype "protein_coding"; ...
  extract_gtf_attr <- function(attr_vec, attr_name) {
    pattern  <- paste0(attr_name, ' "([^"]*)"')
    m        <- regexpr(pattern, attr_vec, perl = TRUE)
    val      <- rep(NA_character_, length(attr_vec))
    hit      <- m > 0L
    if (any(hit)) {
      matched  <- regmatches(attr_vec[hit],
                             regexpr(pattern, attr_vec[hit], perl = TRUE))
      val[hit] <- sub(pattern, "\\1", matched, perl = TRUE)
    }
    val
  }

  # --- 3. Parse GTF and build gene_reference --------------------------------
  message("Reading GTF: ", basename(GTF_PATH), " ...")
  gtf_raw <- read.table(
    GTF_PATH,
    sep              = "\t",
    header           = FALSE,
    comment.char     = "#",
    quote            = "",
    stringsAsFactors = FALSE,
    col.names        = c("chromosome", "source", "feature",
                         "start", "end", "score", "strand",
                         "frame", "attributes")
  )
  gene_rows <- gtf_raw[gtf_raw$feature == "gene", ]

  gene_reference <- data.frame(
    FlyBaseID    = extract_gtf_attr(gene_rows$attributes, "gene_id"),
    Fly.Symbol   = extract_gtf_attr(gene_rows$attributes, "gene_name"),
    gene_biotype = extract_gtf_attr(gene_rows$attributes, "gene_biotype"),
    chromosome   = gene_rows$chromosome,
    start        = gene_rows$start,
    end          = gene_rows$end,
    strand       = gene_rows$strand,
    stringsAsFactors = FALSE
  )

  cat("\nGene reference (first 6 rows):\n")
  print(head(gene_reference))

  # --- 4. Toy FlyBase IDs (replace with your own) ---------------------------
  flybase_ids <- c(
    "FBgn0000317",   # cinnabar (cn)
    "FBgn0001112",   # Hsp70Aa
    "FBgn0003996",   # white (w)
    "FBgn0010909",   # Actin5C
    "FBgn9999999"    # deliberately invalid -> shows NA handling below
  )

  # Simulate a small results table (e.g. from a DE analysis)
  fly_results <- tibble(
    FlyBaseID = flybase_ids,
    log2FC    = c(1.2, -0.8, 2.5, 0.1, 0.9),
    p_value   = c(0.01, 0.04, 0.001, 0.8, 0.03)
  )

  # --- 5. Merge symbols back into the results table -------------------------
  # left_join keeps ALL rows from fly_results.
  # IDs absent from the reference (e.g. the invalid "FBgn9999999")
  # will get NA in the Fly.Symbol column – that is expected and fine.
  fly_annotated <- fly_results |>
    left_join(
      gene_reference |> select(FlyBaseID, Fly.Symbol, gene_biotype),
      by = "FlyBaseID"
    )

  cat("\nResults annotated with gene symbols (NA = unmapped ID):\n")
  print(fly_annotated)

  # Tip: check which IDs were not mapped
  unmapped <- fly_annotated |> filter(is.na(Fly.Symbol))
  if (nrow(unmapped) > 0) {
    cat("\nWarning:", nrow(unmapped), "ID(s) could not be mapped:\n")
    print(unmapped$FlyBaseID)
  }

}  # end GTF guard


cat("\n--- Data_wrangling.R completed successfully ---\n")
