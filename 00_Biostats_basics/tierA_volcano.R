# ============================================================
# Tier A example – Volcano plot
# ============================================================
# Type     : Tier A example  (explicit / legacy-friendly)
# Purpose  : Build a publication-ready volcano plot in the
#            explicit style common in older Grieshop Lab
#            figure scripts.
#
#            Key features
#            ─────────────
#            • theme_classic() + theme(...) fully written out
#              in the plot call — no global theme_set().
#            • All element_text sizes are explicit.
#            • Threshold lines drawn with geom_vline /
#              geom_hline and annotated with geom_label.
#            • Points coloured by sex-bias class for DE genes
#              and greyed-out for non-DE genes.
#            • Mathematical axis labels using expression().
#
# Packages : tidyverse  (install.packages("tidyverse"))
#
# Usage    : Source this file or run line-by-line in RStudio.
#            No external data files are required.
# ============================================================

library(tidyverse)

# ---- Colour palette ----
# DE genes are coloured by sex-bias class; non-DE genes are grey.
bias_colours <- c(
  male     = "#4393c3",
  female   = "#d6604d",
  unbiased = "#878787"
)

de_colour    <- "#e31a1c"   # single colour for all DE genes (alternative style)
non_de_colour <- "grey75"

# ---- Thresholds (change here to propagate everywhere in the plot) ----
fc_threshold <- 0.5          # |log2FC| cut-off
p_threshold  <- 0.05         # raw p-value cut-off

# ---- Simulate data ----
set.seed(21)

n <- 200

volcano_data <- tibble(
  gene_id  = paste0("gene_", seq_len(n)),
  sex_bias = sample(c("male", "female", "unbiased"), n, replace = TRUE,
                    prob = c(0.35, 0.35, 0.30)),
  log2FC   = c(
    rnorm(round(n * 0.35), mean =  1.1, sd = 1.0),  # male-biased
    rnorm(round(n * 0.35), mean = -1.0, sd = 1.0),  # female-biased
    rnorm(n - round(n * 0.35) - round(n * 0.35), mean = 0, sd = 0.6)  # unbiased
  ),
  p_value  = c(
    runif(round(n * 0.35),  0.0001, 0.15),
    runif(round(n * 0.35),  0.0001, 0.15),
    runif(n - round(n * 0.35) - round(n * 0.35), 0.05, 1)
  )
) |>
  mutate(
    sex_bias   = factor(sex_bias, levels = c("male", "female", "unbiased")),
    neg_log10p = -log10(p_value),
    DE         = p_value < p_threshold & abs(log2FC) > fc_threshold,
    # point colour: sex-bias colour for DE genes, grey for the rest
    pt_colour  = if_else(DE, as.character(sex_bias), "non_DE")
  )

cat("Plotting volcano plot ...\n")
cat(sprintf("  DE genes: %d / %d\n", sum(volcano_data$DE), nrow(volcano_data)))

# ---- Plot ----

p_volcano <- ggplot(
  volcano_data,
  aes(
    x      = log2FC,
    y      = neg_log10p,
    colour = pt_colour,
    size   = DE,
    alpha  = DE
  )
) +
  # threshold lines (drawn behind points)
  geom_vline(
    xintercept = c(-fc_threshold, fc_threshold),
    linetype   = "dashed",
    colour     = "grey50",
    linewidth  = 0.4
  ) +
  geom_hline(
    yintercept = -log10(p_threshold),
    linetype   = "dashed",
    colour     = "grey50",
    linewidth  = 0.4
  ) +
  # all points
  geom_point(shape = 16) +
  # threshold annotations (small text labels, not geom_text to avoid overplotting)
  annotate(
    "text",
    x      = max(volcano_data$log2FC) * 0.92,
    y      = -log10(p_threshold) + 0.15,
    label  = paste0("p = ", p_threshold),
    size   = 3,
    colour = "grey40",
    hjust  = 1
  ) +
  annotate(
    "text",
    x      = fc_threshold + 0.05,
    y      = max(volcano_data$neg_log10p) * 0.97,
    label  = paste0("|log2FC| = ", fc_threshold),
    size   = 3,
    colour = "grey40",
    hjust  = 0
  ) +
  # colour scale: named vector that includes non_DE
  scale_colour_manual(
    values = c(bias_colours, non_DE = non_de_colour),
    breaks = c("male", "female", "unbiased"),   # only show DE classes in legend
    name   = "Sex-bias (DE genes)"
  ) +
  scale_size_manual( values = c("FALSE" = 1.4, "TRUE" = 2.2), guide = "none") +
  scale_alpha_manual(values = c("FALSE" = 0.5, "TRUE" = 0.85), guide = "none") +
  # mathematical axis labels — mirror the older script convention
  labs(
    title = "Volcano plot",
    x     = expression(log[2] ~ "fold-change"),
    y     = expression(-log[10] ~ italic(p))
  ) +
  # ── Explicit theme block ────────────────────────────────────────────────
  theme_classic(base_size = 14) +
  theme(
    axis.text    = element_text(size = 11, colour = "black"),
    axis.title   = element_text(size = 12, face = "bold"),
    axis.title.x = element_text(margin = margin(t = 6)),
    axis.title.y = element_text(margin = margin(r = 6)),

    legend.position  = "right",
    legend.title     = element_text(size = 11, face = "bold"),
    legend.text      = element_text(size = 10),
    legend.key.size  = unit(0.9, "lines"),

    plot.title  = element_text(size = 13, face = "bold", hjust = 0),
    plot.margin = margin(10, 12, 10, 8, unit = "pt")
  )

print(p_volcano)

# ---- Save (uncomment to write to disk) ----
# ggsave(
#   "figures/volcano.pdf",
#   plot   = p_volcano,
#   width  = 6,
#   height = 5,
#   units  = "in"
# )

cat("--- tierA_volcano.R completed ---\n")
