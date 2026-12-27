# ============================================================
# Permutation Tests and Bootstrapping
# ============================================================
# Type     : Example script
# Purpose  : Teach non-parametric resampling methods:
#              1. Permutation tests (two-sample, paired)
#              2. Bootstrapping (two-sample confidence intervals)
#
#            The functions defined here are also available as
#            standalone, reusable definitions in the linked lab resources.
#
#            Functions are adapted from the lab's
#            Final_Year_Project scripts.
#
# Packages : tidyverse  (install with: install.packages("tidyverse"))
#
# Usage    : Source this file or run it line-by-line in RStudio.
#            From the module root, source("00_Biostats_basics/Permutation_and_bootstrapping.R").
# ============================================================

library(tidyverse)


# ============================================================
# SECTION 1  –  PERMUTATION TESTS
# ============================================================
# A permutation test answers: "Could this difference between
# two groups have arisen by chance if group labels were random?"
# We shuffle labels many times and compare our real statistic to
# the null distribution of shuffled statistics.


#____ TwoPerm – two-sample permutation test ----

# Tests whether the means of two independent groups differ.
#
# Arguments:
#   data      : data frame with columns 'group' and 'value'
#   n_perm    : number of permutations (default 10,000)
#   stat_func : function to compute the test statistic from two
#               numeric vectors; defaults to difference of means
#
# Returns: a named list with the observed statistic,
#          null distribution, and two-sided p-value.

TwoPerm <- function(data,
                    n_perm    = 10000,
                    stat_func = function(x, y) mean(x) - mean(y)) {

  stopifnot(all(c("group", "value") %in% names(data)))

  groups <- unique(data$group)
  if (length(groups) != 2L)
    stop("TwoPerm requires exactly 2 groups in column 'group'.")

  g1 <- data$value[data$group == groups[1]]
  g2 <- data$value[data$group == groups[2]]

  # Observed statistic
  obs_stat <- stat_func(g1, g2)

  # Permutation null distribution
  all_values <- c(g1, g2)
  n1         <- length(g1)

  null_dist <- replicate(n_perm, {
    shuffled <- sample(all_values)       # shuffle all values
    stat_func(shuffled[seq_len(n1)],     # reassign to groups
              shuffled[-seq_len(n1)])
  })

  # Monte Carlo estimate: zero means no sampled statistic was as extreme,
  # not that the exact p-value is zero.
  p_value <- mean(abs(null_dist) >= abs(obs_stat))

  list(
    observed  = obs_stat,
    null_dist = null_dist,
    p_value   = p_value,
    groups    = groups
  )
}


#____ PairedTwoPerm – paired permutation test ----

# For paired data (e.g., before/after measurements on the same
# individual or matched pairs).  We flip signs within each pair
# rather than shuffling across pairs.
#
# Arguments:
#   x, y   : numeric vectors of equal length (paired observations)
#   n_perm : number of permutations

PairedTwoPerm <- function(x, y, n_perm = 10000) {

  stopifnot(length(x) == length(y))

  diffs    <- x - y                         # within-pair differences
  obs_stat <- mean(diffs)                   # observed mean difference

  null_dist <- replicate(n_perm, {
    # Randomly flip the sign of each difference (equivalent to
    # swapping which observation is labelled x vs y in each pair)
    signs     <- sample(c(-1L, 1L), length(diffs), replace = TRUE)
    mean(diffs * signs)
  })

  p_value <- mean(abs(null_dist) >= abs(obs_stat))

  list(
    observed  = obs_stat,
    null_dist = null_dist,
    p_value   = p_value
  )
}


#____ TwoPerm_SBGE – sex-biased gene expression version ----

# A specialised wrapper for comparing a numeric trait between
# sex-biased gene classes (male-biased, female-biased, unbiased).
# Compares each biased class against the unbiased reference.
#
# Arguments:
#   data      : data frame with 'sex_bias' and 'value' columns
#   n_perm    : number of permutations per comparison
#
# Returns: a list with one TwoPerm result per pairwise comparison

TwoPerm_SBGE <- function(data, n_perm = 10000) {

  stopifnot(all(c("sex_bias", "value") %in% names(data)))

  classes <- c("male", "female", "unbiased")
  pairs   <- list(c("male", "unbiased"), c("female", "unbiased"))

  lapply(pairs, function(pair) {
    sub_data <- data |>
      filter(sex_bias %in% pair) |>
      rename(group = sex_bias)
    TwoPerm(sub_data, n_perm = n_perm)
  }) |>
    setNames(c("male_vs_unbiased", "female_vs_unbiased"))
}


# ============================================================
# SECTION 2  –  BOOTSTRAPPING
# ============================================================
# Bootstrapping estimates uncertainty (confidence intervals)
# by repeatedly resampling with replacement from the data.


#____ TwoBoot – bootstrap CI for difference of means ----

# Arguments:
#   data      : data frame with 'group' and 'value' columns
#   n_boot    : number of bootstrap replicates (default 10,000)
#   conf      : confidence level (default 0.95)
#   stat_func : statistic computed on each group; default = mean

TwoBoot <- function(data,
                    n_boot    = 10000,
                    conf      = 0.95,
                    stat_func = mean) {

  stopifnot(all(c("group", "value") %in% names(data)))

  groups <- unique(data$group)
  if (length(groups) != 2L)
    stop("TwoBoot requires exactly 2 groups in column 'group'.")

  g1 <- data$value[data$group == groups[1]]
  g2 <- data$value[data$group == groups[2]]

  # Observed statistic
  obs_stat <- stat_func(g1) - stat_func(g2)

  # Bootstrap distribution
  boot_dist <- replicate(n_boot, {
    b1 <- sample(g1, length(g1), replace = TRUE)   # resample group 1
    b2 <- sample(g2, length(g2), replace = TRUE)   # resample group 2
    stat_func(b1) - stat_func(b2)
  })

  alpha <- 1 - conf
  ci    <- quantile(boot_dist, probs = c(alpha / 2, 1 - alpha / 2))

  list(
    observed  = obs_stat,
    boot_dist = boot_dist,
    CI_lower  = ci[[1]],
    CI_upper  = ci[[2]],
    conf      = conf,
    groups    = groups
  )
}


#____ TwoBoot_SBGE – bootstrap CI for SBGE comparisons ----

# Applies TwoBoot to each sex-bias class vs the unbiased class.
# Arguments: same as TwoPerm_SBGE.

TwoBoot_SBGE <- function(data, n_boot = 10000, conf = 0.95) {

  stopifnot(all(c("sex_bias", "value") %in% names(data)))

  pairs <- list(c("male", "unbiased"), c("female", "unbiased"))

  lapply(pairs, function(pair) {
    sub_data <- data |>
      filter(sex_bias %in% pair) |>
      rename(group = sex_bias)
    TwoBoot(sub_data, n_boot = n_boot, conf = conf)
  }) |>
    setNames(c("male_vs_unbiased", "female_vs_unbiased"))
}


# ============================================================
# SECTION 3  –  WORKED EXAMPLES
# ============================================================

set.seed(123)

#____ Example 1: TwoPerm on gene expression data ----

cat("===== Example 1: TwoPerm =====\n\n")

expr_data <- tibble(
  group = rep(c("treatment", "control"), each = 30),
  value = c(rnorm(30, mean = 5.5, sd = 1.2),   # treatment group
            rnorm(30, mean = 4.8, sd = 1.2))    # control group
)

perm_result <- TwoPerm(expr_data, n_perm = 5000)

cat(sprintf("Observed difference of means : %.4f\n", perm_result$observed))
cat(sprintf("Permutation p-value          : %.4f\n", perm_result$p_value))

# Visualise the null distribution
null_df <- tibble(stat = perm_result$null_dist)

ggplot(null_df, aes(x = stat)) +
  geom_histogram(bins = 60, fill = "steelblue", colour = "white") +
  geom_vline(xintercept =  perm_result$observed, colour = "red", linewidth = 1) +
  geom_vline(xintercept = -perm_result$observed, colour = "red", linewidth = 1,
             linetype = "dashed") +
  labs(
    title    = "TwoPerm: null distribution of mean differences",
    subtitle = sprintf("Red line = observed statistic (%.3f);  p = %.4f",
                       perm_result$observed, perm_result$p_value),
    x = "Permuted mean difference",
    y = "Count"
  ) +
  theme_classic(base_size = 13)


#____ Example 2: PairedTwoPerm ----

cat("\n===== Example 2: PairedTwoPerm =====\n\n")

# Simulate matched pairs (e.g., same individual measured twice)
n_pairs     <- 25
before_vals <- rnorm(n_pairs, mean = 8, sd = 2)
after_vals  <- before_vals + rnorm(n_pairs, mean = 1.2, sd = 1)   # treatment adds ~1.2

paired_result <- PairedTwoPerm(before_vals, after_vals, n_perm = 5000)

cat(sprintf("Observed mean difference (before - after) : %.4f\n",
            paired_result$observed))
cat(sprintf("Paired permutation p-value                : %.4f\n",
            paired_result$p_value))


#____ Example 3: TwoPerm_SBGE ----

cat("\n===== Example 3: TwoPerm_SBGE =====\n\n")

sbge_data <- tibble(
  sex_bias = rep(c("male", "female", "unbiased"), times = c(40, 40, 80)),
  value    = c(
    rnorm(40, mean = 6.0, sd = 1.5),   # male-biased: slightly higher
    rnorm(40, mean = 4.5, sd = 1.5),   # female-biased: slightly lower
    rnorm(80, mean = 5.0, sd = 1.5)    # unbiased: middle
  )
)

sbge_perm <- TwoPerm_SBGE(sbge_data, n_perm = 5000)

for (comparison in names(sbge_perm)) {
  res <- sbge_perm[[comparison]]
  cat(sprintf("%s  |  observed = %.3f  |  p = %.4f\n",
              comparison, res$observed, res$p_value))
}


#____ Example 4: TwoBoot ----

cat("\n===== Example 4: TwoBoot =====\n\n")

boot_result <- TwoBoot(expr_data, n_boot = 5000)

cat(sprintf("Observed difference of means  : %.4f\n", boot_result$observed))
cat(sprintf("95%% bootstrap CI              : [%.4f, %.4f]\n",
            boot_result$CI_lower, boot_result$CI_upper))

# Does the interval exclude zero? Interpret alongside assumptions and design.
if (boot_result$CI_lower > 0 | boot_result$CI_upper < 0) {
  cat("=> 95% CI does not include 0 under this bootstrap method\n")
} else {
  cat("=> 95% CI includes 0  – difference is not clearly different from 0\n")
}


#____ Example 5: TwoBoot_SBGE ----

cat("\n===== Example 5: TwoBoot_SBGE =====\n\n")

sbge_boot <- TwoBoot_SBGE(sbge_data, n_boot = 5000)

for (comparison in names(sbge_boot)) {
  res <- sbge_boot[[comparison]]
  cat(sprintf("%s  |  observed = %.3f  |  95%% CI [%.3f, %.3f]\n",
              comparison, res$observed, res$CI_lower, res$CI_upper))
}

cat("\n--- Permutation_and_bootstrapping.R completed successfully ---\n")
