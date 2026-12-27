# ============================================================
# Tier A example – Bar chart and box / violin plots
# ============================================================
# Type     : Tier A example  (explicit / legacy-friendly)
# Purpose  : Show bar charts and box/violin plots in the
#            explicit style common in older Grieshop Lab
#            figure scripts.
#
#            Key features
#            ─────────────
#            • theme_classic() + theme(...) fully written out
#              in every plot call.
#            • Explicit element_text sizes throughout.
#            • Bar chart with consistent fill colours and black
#              outlines — the standard "clean bar" pattern.
#            • Grouped box plot showing two factors at once.
#            • Violin + box overlay to show the full
#              distribution underneath the summary.
#            • All colour/size decisions live at the top of
#              the script for easy global swapping.
#
# Packages : tidyverse  (install.packages("tidyverse"))
#
# Usage    : Source this file or run line-by-line in RStudio.
#            No external data files are required.
# ============================================================

library(tidyverse)

# ---- Colour palette ----
bias_colours <- c(
  male     = "#4393c3",
  female   = "#d6604d",
  unbiased = "#878787"
)

# ---- Simulate data ----
set.seed(7)

n_per_cell <- 30  # genes per sex-bias × tissue cell

gene_data <- tibble(
  gene_id  = paste0("gene_", seq_len(n_per_cell * 6)),
  sex_bias = rep(c("male", "female", "unbiased"), each = n_per_cell * 2),
  tissue   = rep(rep(c("gonad", "soma"), each = n_per_cell), times = 3),
  expr     = c(
    rnorm(n_per_cell * 2, mean = 6.5, sd = 1.4),   # male-biased
    rnorm(n_per_cell * 2, mean = 4.2, sd = 1.3),   # female-biased
    rnorm(n_per_cell * 2, mean = 5.0, sd = 1.2)    # unbiased
  )
) |>
  mutate(sex_bias = factor(sex_bias, levels = c("male", "female", "unbiased")))


# ============================================================
# PLOT 1 – Bar chart of gene counts
# ============================================================

cat("Plotting bar chart of counts ...\n")

count_df <- gene_data |> count(sex_bias, tissue)

p_bar <- ggplot(count_df, aes(x = sex_bias, y = n, fill = sex_bias)) +
  geom_col(
    width     = 0.60,
    colour    = "black",   # black outline – classic lab style
    linewidth = 0.3
  ) +
  facet_wrap(~ tissue) +
  scale_fill_manual(values = bias_colours, guide = "none") +
  scale_y_continuous(expand = expansion(mult = c(0, 0.08))) +
  labs(
    title = "Number of genes per sex-bias class",
    x     = "Sex-bias class",
    y     = "Count"
  ) +
  # ── Explicit theme block ────────────────────────────────────────────────
  theme_classic(base_size = 14) +
  theme(
    axis.text    = element_text(size = 11, colour = "black"),
    axis.title   = element_text(size = 12, face = "bold"),
    axis.title.x = element_text(margin = margin(t = 6)),
    axis.title.y = element_text(margin = margin(r = 6)),

    # facet strip — no background box, bold label
    strip.background = element_blank(),
    strip.text       = element_text(size = 12, face = "bold"),

    plot.title  = element_text(size = 13, face = "bold", hjust = 0),
    plot.margin = margin(10, 12, 10, 8, unit = "pt")
  )

print(p_bar)


# ============================================================
# PLOT 2 – Grouped box plot (two factors)
# ============================================================

cat("Plotting grouped box plot ...\n")

p_grouped_box <- ggplot(
  gene_data,
  aes(x = tissue, y = expr, fill = sex_bias)
) +
  geom_boxplot(
    position     = position_dodge(width = 0.75),
    width        = 0.60,
    outlier.size = 1,
    colour       = "black",
    linewidth    = 0.3
  ) +
  scale_fill_manual(values = bias_colours, name = "Sex-bias") +
  labs(
    title = "Expression by tissue and sex-bias class",
    x     = "Tissue",
    y     = "Expression (log\u2082 CPM)"
  ) +
  # ── Explicit theme block ────────────────────────────────────────────────
  theme_classic(base_size = 14) +
  theme(
    axis.text    = element_text(size = 11, colour = "black"),
    axis.title   = element_text(size = 12, face = "bold"),
    axis.title.x = element_text(margin = margin(t = 6)),
    axis.title.y = element_text(margin = margin(r = 6)),

    legend.position = "right",
    legend.title    = element_text(size = 11, face = "bold"),
    legend.text     = element_text(size = 10),

    plot.title  = element_text(size = 13, face = "bold", hjust = 0),
    plot.margin = margin(10, 12, 10, 8, unit = "pt")
  )

print(p_grouped_box)


# ============================================================
# PLOT 3 – Violin + box overlay (single factor)
# ============================================================

cat("Plotting violin + box overlay ...\n")

p_violin_box <- ggplot(
  gene_data,
  aes(x = sex_bias, y = expr, fill = sex_bias)
) +
  # outer violin shows the full distribution shape
  geom_violin(
    trim  = TRUE,
    alpha = 0.55
  ) +
  # inner boxplot provides the median / IQR summary
  geom_boxplot(
    width         = 0.12,
    outlier.shape = NA,          # hide outliers — they show in the violin
    fill          = "white",
    colour        = "black",
    linewidth     = 0.4
  ) +
  scale_fill_manual(values = bias_colours, guide = "none") +
  labs(
    title = "Expression distribution by sex-bias class",
    x     = "Sex-bias class",
    y     = "Expression (log\u2082 CPM)"
  ) +
  # ── Explicit theme block ────────────────────────────────────────────────
  theme_classic(base_size = 14) +
  theme(
    axis.text    = element_text(size = 11, colour = "black"),
    axis.title   = element_text(size = 12, face = "bold"),
    axis.title.x = element_text(margin = margin(t = 6)),
    axis.title.y = element_text(margin = margin(r = 6)),

    plot.title  = element_text(size = 13, face = "bold", hjust = 0),
    plot.margin = margin(10, 12, 10, 8, unit = "pt")
  )

print(p_violin_box)

# ---- Save (uncomment to write to disk) ----
# ggsave("figures/bar_counts.pdf",      plot = p_bar,         width = 6,   height = 4.5, units = "in")
# ggsave("figures/grouped_box.pdf",     plot = p_grouped_box, width = 6.5, height = 4.5, units = "in")
# ggsave("figures/violin_box.pdf",      plot = p_violin_box,  width = 5.5, height = 4.5, units = "in")

cat("--- tierA_bar_boxviolin.R completed ---\n")
