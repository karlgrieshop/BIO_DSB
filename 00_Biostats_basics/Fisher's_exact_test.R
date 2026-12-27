# ============================================================
# Fisher's Exact Test and Enrichment Analysis
# ============================================================
# Type     : Example script
# Purpose  : Demonstrate how to test whether a category of
#            interest (e.g., candidate genes, disease genes)
#            is statistically over- or under-represented in a
#            reference set, using Fisher's exact test.
#
#            The core function TestEnrichment() is also available
#            in the lab's linked R resources.
#
# Packages : tidyverse  (install with: install.packages("tidyverse"))
#
# Usage    : Source this file or run it line-by-line in RStudio.
#            From the module root, source("00_Biostats_basics/Fisher's_exact_test.R").
# ============================================================

library(tidyverse)


#____ Background: the 2x2 contingency table ----

# A Fisher's exact test asks:
#   Is the proportion of 'hits' in group A different from group B?
#
# The table looks like this:
#
#                  | In group A | Not in group A |
#   ---------------+------------+----------------+
#   Is a 'hit'     |     a      |       b        |
#   Not a 'hit'    |     c      |       d        |
#
# fisher.test() handles this directly.


#____ Core function: TestEnrichment ----

# TestEnrichment tests whether category_genes are enriched in
# the candidate set relative to the background set.
#
# Arguments:
#   candidate_genes : character vector – your genes of interest
#   background_genes: character vector – full reference set
#   category_genes  : character vector – genes in the category
#                     being tested (e.g., disease genes, orthologs)
#
# Returns: a named list with test results and odds ratio.

TestEnrichment <- function(candidate_genes,
                           background_genes,
                           category_genes) {

  # Count genes in each cell of the 2x2 table
  a <- sum(candidate_genes %in% category_genes)          # candidates that ARE in category
  b <- sum(background_genes %in% category_genes) - a     # background-only in category
  c <- length(candidate_genes) - a                       # candidates NOT in category
  d <- length(background_genes) - a - b - c              # background-only NOT in category

  # Build the matrix (rows = category membership, cols = group)
  cont_table <- matrix(c(a, c, b, d),
                       nrow = 2,
                       dimnames = list(
                         c("in_category", "not_in_category"),
                         c("candidate", "background_only")
                       ))

  # Run a two-sided test; "greater" would test over-representation only.
  result <- fisher.test(cont_table, alternative = "two.sided")

  # Observed proportions
  prop_cand <- a / length(candidate_genes)
  prop_back <- (a + b) / length(background_genes)

  list(
    contingency_table   = cont_table,
    p_value             = result$p.value,
    odds_ratio          = result$estimate,
    CI_lower            = result$conf.int[1],
    CI_upper            = result$conf.int[2],
    prop_in_candidate   = prop_cand,
    prop_in_background  = prop_back
  )
}


#____ Toy dataset ----

set.seed(7)

# Imagine 200 genes in our genome background
all_genes <- paste0("gene_", 1:200)

# 40 of those are 'candidate' genes (e.g., sex-biased genes)
candidate_genes <- sample(all_genes, 40)

# A curated set of 30 'category' genes (e.g., known disease genes)
# We deliberately seed them to have some overlap with candidates
category_genes <- sample(c(
  sample(candidate_genes, 12),          # 12 are shared with candidates
  sample(setdiff(all_genes, candidate_genes), 18)  # 18 are background-only
))


#____ Run TestEnrichment ----

enrichment_result <- TestEnrichment(
  candidate_genes  = candidate_genes,
  background_genes = all_genes,
  category_genes   = category_genes
)

cat("===== Enrichment test result =====\n\n")
cat("Contingency table:\n")
print(enrichment_result$contingency_table)

cat(sprintf("\nProportion in candidates : %.3f\n", enrichment_result$prop_in_candidate))
cat(sprintf("Proportion in background : %.3f\n", enrichment_result$prop_in_background))
cat(sprintf("Odds ratio               : %.3f\n", enrichment_result$odds_ratio))
cat(sprintf("95%% CI                   : [%.3f, %.3f]\n",
            enrichment_result$CI_lower, enrichment_result$CI_upper))
cat(sprintf("P-value                  : %.4f\n", enrichment_result$p_value))

if (enrichment_result$p_value < 0.05) {
  cat("\n=> Significant enrichment detected (p < 0.05)\n")
} else {
  cat("\n=> No significant enrichment (p >= 0.05)\n")
}


#____ Step-by-step using base R fisher.test ----

# Sometimes you just want to call fisher.test() directly.
# Here we repeat the same test cell by cell to show how it works.

cat("\n===== Direct fisher.test() call =====\n\n")

# Rebuild counts
a <- sum(candidate_genes %in% category_genes)
b <- sum(all_genes       %in% category_genes) - a
c <- length(candidate_genes) - a
d <- length(all_genes) - a - b - c

mat <- matrix(c(a, c, b, d), nrow = 2,
              dimnames = list(c("category", "not_category"),
                              c("candidate", "other")))

cat("Manual 2x2 table:\n")
print(mat)

ft <- fisher.test(mat)
print(ft)


#____ Multiple categories: loop over several gene sets ----

cat("\n===== Testing multiple categories =====\n\n")

# Define three hypothetical categories
categories <- list(
  disease_genes  = sample(all_genes, 25),
  immune_genes   = sample(all_genes, 20),
  metabolic_genes = sample(all_genes, 35)
)

# Run TestEnrichment for each and collect results in a data frame
results_df <- map_dfr(names(categories), function(cat_name) {
  res <- TestEnrichment(
    candidate_genes  = candidate_genes,
    background_genes = all_genes,
    category_genes   = categories[[cat_name]]
  )
  tibble(
    category    = cat_name,
    prop_cand   = round(res$prop_in_candidate,  3),
    prop_back   = round(res$prop_in_background, 3),
    odds_ratio  = round(res$odds_ratio,          3),
    p_value     = round(res$p_value,             4)
  )
})

print(results_df)

# This toy example adjusts rounded p-values. For real data, retain and adjust
# the unrounded p-values instead; rounding can change adjusted results.
results_df <- results_df |>
  mutate(p_adjusted = p.adjust(p_value, method = "BH"),
         significant = p_adjusted < 0.05)

cat("\nWith BH-corrected p-values:\n")
print(results_df)


#____ Visualise with a simple bar chart ----

# Show odds ratios with a dot + error bars (or simple bars)
# We don't have CIs stored in results_df; colour indicates adjusted significance.

ggplot(results_df, aes(x = category, y = odds_ratio, fill = significant)) +
  geom_col(width = 0.5) +
  geom_hline(yintercept = 1, linetype = "dashed", colour = "grey40") +
  scale_fill_manual(values = c("TRUE" = "#2c7bb6", "FALSE" = "#d7d7d7"),
                    name = "p.adj < 0.05") +
  labs(
    title = "Category enrichment in candidate genes",
    x     = "Gene category",
    y     = "Odds ratio"
  ) +
  theme_classic(base_size = 13) +
  theme(axis.text.x = element_text(angle = 20, hjust = 1))


cat("\n--- Fisher's_exact_test.R completed successfully ---\n")
