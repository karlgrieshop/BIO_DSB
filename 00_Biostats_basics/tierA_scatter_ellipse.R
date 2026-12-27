# ============================================================
# Tier A example – Scatter plot with 1:1 diagonal line
#                  and confidence ellipse
# ============================================================
# Type     : Tier A example  (explicit / legacy-friendly)
# Purpose  : Demonstrate how to build a scatter plot in the
#            style common in older Grieshop Lab figure scripts
#            (e.g., "Plotting for Grieshop et al. 2021.R").
#
#            Key features
#            ─────────────
#            • theme_classic() + theme(...) written in full
#              inside the plot call (no external theme_set).
#            • All element_text() sizes are explicit.
#            • A 1:1 reference line (geom_abline) is added —
#              a pattern used in male-limited-evolution
#              comparisons (control vs selected line means).
#            • A 95 % data ellipse per group via
#              stat_ellipse().
#            • Colours defined as a named vector near the top
#              of the script.
#
# Packages : tidyverse  (install.packages("tidyverse"))
#
# Usage    : Source this file or run line-by-line in RStudio.
#            No external data files are required.
# ============================================================

library(tidyverse)

# ---- Colour palette (swap hex codes here to restyle everything) ----
bias_colours <- c(
  male     = "#4393c3",
  female   = "#d6604d",
  unbiased = "#878787"
)

# ---- Simulate data ----
# Represent mean expression in a control line (x) vs a selected line (y),
# split by sex-bias category.  In a real script you would read in a data frame
# produced by a DE/SBGE workflow and subset/rename as needed.

set.seed(42)

n_per_group <- 40

scatter_data <- tibble(
  sex_bias  = rep(c("male", "female", "unbiased"), each = n_per_group),
  control   = c(
    rnorm(n_per_group, mean = 6.5, sd = 1.2),   # male-biased
    rnorm(n_per_group, mean = 4.2, sd = 1.0),   # female-biased
    rnorm(n_per_group, mean = 5.0, sd = 1.1)    # unbiased
  )
) |>
  mutate(
    # selected line: slightly shifted, mimicking an evolutionary response
    selected  = control + rnorm(n(), mean = 0.3, sd = 0.5),
    sex_bias  = factor(sex_bias, levels = c("male", "female", "unbiased"))
  )

# ---- Plot ----

cat("Plotting scatter with 1:1 line + confidence ellipse ...\n")

p_scatter_ellipse <- ggplot(
  scatter_data,
  aes(x = control, y = selected, colour = sex_bias, fill = sex_bias)
) +
  # 95 % data ellipse per group, not a confidence interval for the mean
  stat_ellipse(
    geom  = "polygon",
    alpha = 0.08,
    level = 0.95
  ) +
  # 1:1 diagonal reference line (y = x) — drawn first so points sit on top
  geom_abline(
    slope     = 1,
    intercept = 0,
    linetype  = "dashed",
    colour    = "grey40",
    linewidth = 0.5
  ) +
  # individual gene points
  geom_point(
    alpha = 0.70,
    size  = 1.8,
    shape = 16
  ) +
  scale_colour_manual(values = bias_colours, name = "Sex-bias class") +
  scale_fill_manual(  values = bias_colours, name = "Sex-bias class") +
  labs(
    title    = "Control vs selected-line expression",
    subtitle = "Dashed line = 1:1 reference; ellipses = 95% data ellipses",
    x        = "Control line mean expression (log\u2082 CPM)",
    y        = "Selected line mean expression (log\u2082 CPM)"
  ) +
  # ── Full explicit theme block ───────────────────────────────────────────
  # All sizes, positions and margins are spelled out here so the plot is
  # completely self-contained — no reliance on a global theme_set().
  # The lab resources include alternative, more compact approaches.
  theme_classic(base_size = 14) +
  theme(
    # axis text and titles
    axis.text    = element_text(size = 12, colour = "black"),
    axis.title   = element_text(size = 13, face = "bold"),
    axis.title.x = element_text(margin = margin(t = 6)),
    axis.title.y = element_text(margin = margin(r = 6)),

    # legend
    legend.position  = "right",
    legend.title     = element_text(size = 11, face = "bold"),
    legend.text      = element_text(size = 10),
    legend.key.size  = unit(0.9, "lines"),

    # plot title / subtitle
    plot.title    = element_text(size = 14, face = "bold", hjust = 0),
    plot.subtitle = element_text(size = 10, colour = "grey40", hjust = 0),

    # outer margins (top, right, bottom, left)
    plot.margin = margin(10, 12, 10, 8, unit = "pt")
  )

print(p_scatter_ellipse)

# ---- Save (uncomment to write to disk) ----
# ggsave(
#   "figures/scatter_ellipse.pdf",
#   plot   = p_scatter_ellipse,
#   width  = 6.5,
#   height = 5,
#   units  = "in"
# )

cat("--- tierA_scatter_ellipse.R completed ---\n")
