# ============================================================
# 00_Biostats_basics/simple_intro_to_lm_glm_and_lme4.R
# ============================================================
# Type     : Reference script
# Purpose  : Introduce lm(), glm(), lmer(), and glmer(), including
#            approximate overdispersion checks for count models.
#
# Audience : Beginner – Intermediate
#
# Inputs   : None — synthetic count data are generated below.
#            Replace the simulation block with your own data frame
#            (columns: larvae, strain) to apply to a real dataset.
#
# Outputs  : Printed model summaries, residual diagnostics, AIC table.
#            An optional boxplot of the raw data is produced at the end.
#            Uncomment the ggsave() line to save it.
#
# Usage    : source("00_Biostats_basics/simple_intro_to_lm_glm_and_lme4.R")
#            Or step through interactively in RStudio.
#
# Packages : car, lme4
# ============================================================


# -- 0. Packages -----------------------------------------------
library(car)   # Anova() for hypothesis testing
library(lme4)  # lmer() and glmer() for mixed models


# ============================================================
# 1. Simulate count data
# ============================================================
# Three strains; counts drawn from a Poisson distribution.
# Replace this block with your own data frame if needed.
# Column requirements: larvae (integer), strain (character/factor).

set.seed(42)

data.mut0  <- data.frame(larvae = rpois(20, 150), strain = "mut_A")
data.mut1  <- data.frame(larvae = rpois(20, 150), strain = "mut_B")
data.ctrl  <- data.frame(larvae = rpois(20, 250), strain = "control")

data <- rbind(data.mut0, data.mut1, data.ctrl)
data$larvae <- as.integer(data$larvae)
data$strain <- as.factor(data$strain)

str(data)

# Quick look at within-strain distributions
hist(data.mut0$larvae,  main = "mut_A",   xlab = "Count")
hist(data.mut1$larvae,  main = "mut_B",   xlab = "Count")
hist(data.ctrl$larvae,  main = "control", xlab = "Count")
hist(data$larvae, main = "All strains (pooled)", xlab = "Count")


# ============================================================
# 2. Linear model (lm) — one-way ANOVA on count data
# ============================================================
# lm() assumes Gaussian residuals.  For count data this is often a
# reasonable approximation when counts are large and balanced.

mod1 <- lm(larvae ~ strain, data = data)

# Check residual normality (assumption of lm)
hist(residuals(mod1), main = "lm residuals", xlab = "Residual")
plot(mod1)  # Q-Q plot is panel 2; look for approximate linearity

# Hypothesis test (Type II sums of squares via car::Anova)
Anova(mod1)


# ============================================================
# 3. Poisson GLM (glm) — count-specific error structure
# ============================================================
# Poisson GLM uses a log link and models the conditional mean directly.
# Residuals need not be Gaussian; inspect diagnostics appropriate to the model.

mod2 <- glm(larvae ~ strain, family = "poisson", data = data)

hist(residuals(mod2), main = "Poisson glm residuals", xlab = "Residual")
plot(mod2)

Anova(mod2) # it's not an ANOVA, but you still use Anova() to get results.

# -- Check for overdispersion --
# Ratio of residual deviance to residual df.
# Values near 1 suggest dispersion is roughly consistent with the model;
# substantially larger values can suggest overdispersion.
summary(mod2)
# From the summary output:
#   Null deviance / residual deviance are listed near the bottom.
#   Calculate: residual_deviance / residual_df
od_ratio <- summary(mod2)$deviance / summary(mod2)$df.residual
cat("Overdispersion ratio (mod2):", round(od_ratio, 2), "\n")
# If this is large, investigate the cause and consider suitable alternatives.


# ============================================================
# 4. Generalised linear mixed model (glmer) — one possible approach
# ============================================================
# One possible approach to overdispersion is a per-observation random effect.
# It is not a universal fix; check the model, design, fit and assumptions.
# See: Harrison (2015) PeerJ DOI: 10.7717/peerj.1114

# Add a unique observation-level factor
data$obs <- factor(seq_len(nrow(data)))

mixed.mod2 <- glmer(larvae ~ strain + (1 | obs),
                    family = "poisson", data = data)

summary(mixed.mod2)

# Approximate GLMM dispersion: Pearson residual sum of squares / residual df.
# This uses conditional residuals and an approximate degrees of freedom.
# It is a screening check, not a formal test; observation-level random effects
# can absorb variation, and singular fits need particular care.
pearson_chisq <- sum(residuals(mixed.mod2, type = "pearson")^2)
mixed_residual_df <- df.residual(mixed.mod2)
od_mixed <- pearson_chisq / mixed_residual_df
cat("Pearson chi-square:", round(pearson_chisq, 2),
    "; residual df:", mixed_residual_df, "\n")
cat("Approximate Pearson dispersion ratio (mixed.mod2):",
    round(od_mixed, 2), "\n")
cat("Singular mixed-model fit:", isSingular(mixed.mod2), "\n")

Anova(mixed.mod2) # it's not an ANOVA, but you still use Anova() to get results.


# ============================================================
# 5. Linear mixed model (lmer) — measurements grouped in blocks
# ============================================================
# This separate toy dataset represents independent blocks, each containing
# observations from all three strains. A random intercept allows measurements
# in the same block to share a block-specific shift.

set.seed(43)
measurements <- expand.grid(
  block = factor(seq_len(8)),
  strain = factor(c("control", "mut_A", "mut_B")),
  replicate = seq_len(3)
)
block_shift <- rnorm(nlevels(measurements$block), mean = 0, sd = 1.5)
strain_mean <- c(control = 10, mut_A = 11, mut_B = 12)
measurements$value <- strain_mean[as.character(measurements$strain)] +
  block_shift[as.integer(measurements$block)] +
  rnorm(nrow(measurements), mean = 0, sd = 1)

mixed.mod1 <- lmer(value ~ strain + (1 | block), data = measurements)
summary(mixed.mod1)
plot(mixed.mod1)  # residuals versus fitted values


# ============================================================
# 6. Model comparison via AIC
# ============================================================
# Lower AIC favours relative fit after a complexity penalty, but an AIC
# difference is not a significance test. Compare likelihoods only when
# they are appropriate and comparable for the same response and data;
# Gaussian and Poisson likelihoods require particular care.

aic_table <- data.frame(
  model = c("lm (mod1)", "Poisson glm (mod2)", "Poisson glmm (mixed.mod2)"),
  AIC   = c(AIC(mod1), AIC(mod2), AIC(mixed.mod2))
)
print(aic_table)

# Consider the response distribution, study design, diagnostics and
# purpose before choosing a model; this table alone does not choose one.


# ============================================================
# 7. Plot raw data
# ============================================================
boxplot(larvae ~ strain, data = data,
        ylab = "Larval count", xlab = "Strain",
        main = "Count data by strain")

# Optional: save with ggplot2
# library(ggplot2)
# p <- ggplot(data, aes(x = strain, y = larvae)) +
#        geom_boxplot() +
#        labs(y = "Larval count", x = "Strain") +
#        theme_classic()
# ggsave("outputs/count_by_strain.pdf", p, width = 4, height = 4)


# ============================================================
# 8. Notes on power / sample size
# ============================================================
# To estimate the sample size needed to detect an effect of a given
# magnitude, wrap the simulation block (section 1) and the model fit
# (section 2 or 3) in a loop or function, run it many times, and
# record the proportion of runs that yield p < 0.05.
# 80% power is a common design target.
# See the linked lab R resources for more simulation examples.
